package com.cuadrilla.steps

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import androidx.core.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.core.location.LocationCompat
import androidx.core.location.LocationManagerCompat
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import org.json.JSONObject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import java.time.LocalDate
import java.time.LocalDateTime

private const val REQUEST_CODE = 4711
private const val LOCATION_REQUEST_CODE = 4712

class StepsPlugin(godot: Godot) : GodotPlugin(godot) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val permissions = setOf(HealthPermission.getReadPermission(StepsRecord::class))

    override fun getPluginName() = "StepsHealth"

    override fun getPluginSignals() = mutableSetOf(
        SignalInfo("steps_read", String::class.java),
        SignalInfo("permission_needed"),
        SignalInfo("unavailable", String::class.java),
        SignalInfo("location_read", String::class.java),
        SignalInfo("location_permission_needed"),
        SignalInfo("location_failed", String::class.java),
    )

    /**
     * Lee los pasos de cada uno de los últimos [days] días (incluido hoy), sin contar los
     * escritos a mano, y responde con una de las tres señales.
     */
    @UsedByGodot
    fun readDailySteps(days: Int) {
        val context = activity ?: return
        scope.launch {
            try {
                when (HealthConnectClient.getSdkStatus(context)) {
                    HealthConnectClient.SDK_AVAILABLE -> {
                        val client = HealthConnectClient.getOrCreate(context)
                        if (!client.permissionController.getGrantedPermissions().containsAll(permissions)) {
                            emitSignal("permission_needed")
                            return@launch
                        }
                        val json = JSONObject()
                        val today = LocalDate.now()
                        for (back in 0 until days) {
                            val date = today.minusDays(back.toLong())
                            val end = if (back == 0) LocalDateTime.now() else date.plusDays(1).atStartOfDay()
                            json.put(date.toString(), stepsBetween(client, date.atStartOfDay(), end))
                        }
                        emitSignal("steps_read", json.toString())
                    }
                    HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED ->
                        emitSignal("unavailable", "Instala o actualiza Health Connect desde Play Store.")
                    else ->
                        emitSignal("unavailable", "Este teléfono no es compatible con Health Connect.")
                }
            } catch (e: Exception) {
                emitSignal("unavailable", "Error: ${e.message}")
            }
        }
    }

    /** Total sin duplicados entre apps, menos lo que se escribió a mano. */
    private suspend fun stepsBetween(client: HealthConnectClient, start: LocalDateTime, end: LocalDateTime): Long {
        if (!end.isAfter(start)) return 0L
        val range = TimeRangeFilter.between(start, end)
        val total = client.aggregate(
            AggregateRequest(metrics = setOf(StepsRecord.COUNT_TOTAL), timeRangeFilter = range)
        )[StepsRecord.COUNT_TOTAL] ?: 0L

        var manual = 0L
        var page: String? = null
        do {
            val response = client.readRecords(
                ReadRecordsRequest(StepsRecord::class, timeRangeFilter = range, pageToken = page)
            )
            manual += response.records
                .filter { it.metadata.recordingMethod == Metadata.RECORDING_METHOD_MANUAL_ENTRY }
                .sumOf { it.count }
            page = response.pageToken
        } while (!page.isNullOrEmpty())

        return maxOf(0L, total - manual)
    }

    @UsedByGodot
    fun requestStepsPermission() {
        val current = activity ?: return
        current.runOnUiThread {
            if (Build.VERSION.SDK_INT >= 34) {
                // Desde Android 14 es un permiso normal del sistema.
                current.requestPermissions(permissions.toTypedArray(), REQUEST_CODE)
            } else {
                val contract = PermissionController.createRequestPermissionResultContract()
                current.startActivityForResult(contract.createIntent(current, permissions), REQUEST_CODE)
            }
        }
    }

    /** Lee la ubicación una sola vez, con la app abierta. No hay seguimiento en segundo plano. */
    @UsedByGodot
    fun readLocation() {
        val current = activity ?: return
        current.runOnUiThread {
            if (current.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)
                != PackageManager.PERMISSION_GRANTED
            ) {
                emitSignal("location_permission_needed")
                return@runOnUiThread
            }
            val manager = current.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val provider = when {
                Build.VERSION.SDK_INT >= 31 && manager.isProviderEnabled(LocationManager.FUSED_PROVIDER) ->
                    LocationManager.FUSED_PROVIDER
                manager.isProviderEnabled(LocationManager.GPS_PROVIDER) -> LocationManager.GPS_PROVIDER
                else -> null
            }
            if (provider == null) {
                emitSignal("location_failed", "Activa la ubicación del teléfono.")
                return@runOnUiThread
            }
            val cancel = CancellationSignal()
            var answered = false
            fun answer(location: Location?) {
                if (answered) return
                answered = true
                if (location == null) {
                    emitSignal("location_failed", "No se pudo obtener la ubicación. Inténtalo de nuevo.")
                    return
                }
                val json = JSONObject()
                    .put("lat", location.latitude)
                    .put("lng", location.longitude)
                    .put("accuracy", location.accuracy.toDouble())
                    .put("mock", LocationCompat.isMock(location))
                emitSignal("location_read", json.toString())
            }
            Handler(Looper.getMainLooper()).postDelayed({ cancel.cancel(); answer(null) }, 20_000)
            try {
                LocationManagerCompat.getCurrentLocation(
                    manager, provider, cancel, current.mainExecutor
                ) { answer(it) }
            } catch (e: SecurityException) {
                answer(null)
            }
        }
    }

    @UsedByGodot
    fun requestLocationPermission() {
        val current = activity ?: return
        current.runOnUiThread {
            current.requestPermissions(
                arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION),
                LOCATION_REQUEST_CODE,
            )
        }
    }

    override fun onMainDestroy() {
        scope.cancel()
    }
}
