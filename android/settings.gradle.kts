pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.7.0" apply false
    id("org.jetbrains.kotlin.android") version "1.8.22" apply false
}

include(":app")

gradle.beforeProject {
    if (name.contains("camera_android")) {
        extensions.findByName("android")?.let { ext ->
            val method = ext::class.java.methods.find { m -> m.name == "setNamespace" && m.parameterCount == 1 }
            method?.invoke(ext, "io.flutter.plugins.camera")
            println("✅ Namespace set for camera_android: io.flutter.plugins.camera")
        }
    }
    if (name.contains("tflite_flutter")) {
        extensions.findByName("android")?.let { ext ->
            val method = ext::class.java.methods.find { m -> m.name == "setNamespace" && m.parameterCount == 1 }
            method?.invoke(ext, "org.tensorflow.lite.flutter")
            println("✅ Namespace set for tflite_flutter: org.tensorflow.lite.flutter")
        }
    }
}

