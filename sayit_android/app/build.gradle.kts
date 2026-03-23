plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
    id("org.jetbrains.kotlin.plugin.serialization")
    // No KSP — using raw SQLite instead of Room
}

android {
    namespace = "com.sayit.android"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.sayit.android"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
    }
}

dependencies {
    // Compose BOM (2026.03.00)
    val composeBom = platform("androidx.compose:compose-bom:2026.03.00")
    implementation(composeBom)
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.foundation:foundation")
    debugImplementation("androidx.compose.ui:ui-tooling")

    // AndroidX
    implementation("androidx.core:core-ktx:1.18.0")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.10.0")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.10.0")
    implementation("androidx.activity:activity-compose:1.13.0")

    // DataStore (replaces SharedPreferences — best practice 2026)
    implementation("androidx.datastore:datastore-preferences:1.2.1")

    // HTTP (Groq API)
    implementation("com.squareup.okhttp3:okhttp:5.3.2")

    // JSON (kotlinx.serialization — replaces org.json)
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.10.0")

    // Coroutines
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")

    // SQLite (direct, no Room — KSP not compatible with AGP 9 built-in Kotlin)

    // Navigation
    implementation("androidx.navigation:navigation-compose:2.9.0")

    // Material Icons Extended
    implementation("androidx.compose.material:material-icons-extended")
}
