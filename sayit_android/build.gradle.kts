plugins {
    id("com.android.application") version "9.1.0" apply false
    // AGP 9.0+ has built-in Kotlin support — no kotlin.android plugin needed
    id("org.jetbrains.kotlin.plugin.compose") version "2.3.20" apply false
    id("org.jetbrains.kotlin.plugin.serialization") version "2.3.20" apply false
    // KSP not yet compatible with AGP 9 built-in Kotlin 2.3.20
}
