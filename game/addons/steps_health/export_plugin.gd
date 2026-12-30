@tool
extends EditorPlugin

var _export_plugin: AndroidExport


func _enter_tree() -> void:
	_export_plugin = AndroidExport.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(_export_plugin)
	_export_plugin = null


class AndroidExport extends EditorExportPlugin:
	# Sin "assetsPaths", Android cierra el juego si cambian los colores del teléfono.
	const MANIFEST := """<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools">
	<application>
		<activity android:name="com.godot.game.GodotApp" tools:replace="android:configChanges"
			android:configChanges="layoutDirection|locale|orientation|keyboardHidden|screenSize|smallestScreenSize|density|keyboard|navigation|screenLayout|uiMode|fontScale|fontWeightAdjustment|assetsPaths" />
	</application>
</manifest>
"""

	func _export_begin(features: PackedStringArray, is_debug: bool, _path: String, _flags: int) -> void:
		if "android" not in features:
			return
		var folder := "res://android/build/src/" + ("standardDebug" if is_debug else "standardRelease")
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		var file := FileAccess.open(folder + "/AndroidManifest.xml", FileAccess.WRITE)
		file.store_string(MANIFEST)
		file.close()

	func _get_name() -> String:
		return "StepsHealth"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["steps_health/steps_health.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray([
			"androidx.health.connect:connect-client:1.1.0",
			"org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0",
		])
