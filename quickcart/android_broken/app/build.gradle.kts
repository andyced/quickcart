plugins {
    id("com.android.application")
    kotlin("android")
}

android {
    namespace = "com.quickcart.app" // <-- ajusta si usas otro
    compileSdk = 34

    defaultConfig {
        applicationId = "com.quickcart.app" // <-- ajusta si usas otro
        minSdk = 23
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    // *** Importante: NDK 27 instalado en el SDK Manager ***
    ndkVersion = "27.0.12077973"

    buildTypes {
        release {
            isMinifyEnabled = false
            // proguardFiles(...)
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}
