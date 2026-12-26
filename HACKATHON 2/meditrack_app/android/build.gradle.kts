buildscript {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://storage.googleapis.com") }
        maven { url = uri("https://download.flutter.io") }
        gradlePluginPortal()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:8.7.3")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:2.3.20")
        classpath("dev.flutter.flutter-gradle-plugin:2.0.0")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://storage.googleapis.com") }
        maven { url = uri("https://download.flutter.io") }
        maven { url = uri("https://dl.google.com/dl/android/maven2/") }
    }
}

tasks.register("clean", Delete::class) {
    delete(rootProject.buildDir)
}
