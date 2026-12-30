plugins {
    id("com.android.library") version "8.13.2"
    id("org.jetbrains.kotlin.android") version "2.1.21"
}

android {
    namespace = "com.cuadrilla.steps"
    compileSdk = 36
    defaultConfig {
        minSdk = 26
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    // Librería de Godot (se copia desde las plantillas oficiales) y sus bases de Android.
    compileOnly(files("libs/godot-lib.aar"))
    compileOnly("androidx.fragment:fragment:1.8.6")
    compileOnly("androidx.core:core:1.12.0")  // Godot ya la incluye en la app.
    // Estas dos también se declaran en game/addons/steps_health/export_plugin.gd
    implementation("androidx.health.connect:connect-client:1.1.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.9.0")
}
