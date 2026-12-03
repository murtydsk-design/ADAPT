plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

configurations.all {
    exclude(group = "org.tensorflow", module = "tensorflow-lite-gpu")
    exclude(group = "org.tensorflow", module = "tensorflow-lite-api")
}

android {
    namespace = "com.adapt.adapt_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.adapt.adapt_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    applicationVariants.all {
        val mergeResourcesTask = mergeResourcesProvider.get()
        
        // 1. Sanitize input resource directories before merging
        mergeResourcesTask.doFirst {
            try {
                mergeResourcesTask.inputs.files.forEach { file ->
                    if (file.isDirectory) {
                        file.walkTopDown().forEach { resFile ->
                            if (resFile.isFile && (resFile.name.contains(" ") || resFile.name.contains(" 2") || resFile.name.contains(" 3"))) {
                                logger.warn("ADAPT Input Resource Sanitizer: Deleting invalid input resource '${resFile.name}' from ${resFile.parent}")
                                resFile.delete()
                            }
                        }
                    }
                }
            } catch (e: Exception) {
                logger.warn("ADAPT Input Resource Sanitizer warning: ${e.message}")
            }
        }

        // 2. Sanitize merged resource output directory right after merge resources finishes
        mergeResourcesTask.doLast {
            try {
                val outputDirFile = mergeResourcesTask.outputDir.get().asFile
                if (outputDirFile.exists()) {
                    outputDirFile.walkTopDown().forEach { resFile ->
                        if (resFile.isFile && (resFile.name.contains(" ") || resFile.name.contains(" 2") || resFile.name.contains(" 3"))) {
                            logger.warn("ADAPT Output Resource Sanitizer: Deleting invalid merged resource '${resFile.name}' from ${resFile.parent}")
                            resFile.delete()
                        }
                    }
                }
                val packagedResDir = file("${project.layout.buildDirectory.get().asFile}/intermediates/packaged_res")
                if (packagedResDir.exists()) {
                    packagedResDir.walkTopDown().forEach { file ->
                        if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                            logger.warn("ADAPT Packaged Resource Sanitizer: Deleting duplicate file ${file.absolutePath}")
                            file.delete()
                        }
                    }
                }
            } catch (e: Exception) {
                logger.warn("ADAPT Output Resource Sanitizer warning: ${e.message}")
            }
        }
    }
}

tasks.matching { it.name.contains("dex") || it.name.contains("Dex") }.configureEach {
    doFirst {
        try {
            val dexDir = file("${project.layout.buildDirectory.get().asFile}/intermediates/project_dex_archive")
            if (dexDir.exists()) {
                dexDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" 2.") || file.name.contains(" 3.") || file.name.contains(" 4.") || file.name.contains(" 2.dex") || file.name.contains(" 3.dex") || file.name.contains(" 2.jar") || file.name.contains(" 3.jar"))) {
                        logger.warn("ADAPT Dex Directory Sanitizer: Deleting invalid duplicate dex file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
        } catch (e: Exception) {
            logger.warn("ADAPT Dex Directory Sanitizer warning: ${e.message}")
        }
    }
}

tasks.matching { it.name.contains("Resources") }.configureEach {
    doLast {
        try {
            val buildDir = project.layout.buildDirectory.get().asFile
            val packagedResDir = file("$buildDir/intermediates/packaged_res")
            if (packagedResDir.exists()) {
                packagedResDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                        logger.warn("ADAPT Packaged Resource Sanitizer: Deleting duplicate file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
            val mergedResDir = file("$buildDir/intermediates/merged_res")
            if (mergedResDir.exists()) {
                mergedResDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                        logger.warn("ADAPT Merged Resource Sanitizer: Deleting duplicate file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
            val blameDir = file("$buildDir/intermediates/merged_res_blame_folder")
            if (blameDir.exists()) {
                blameDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                        logger.warn("ADAPT Blame Folder Sanitizer: Deleting duplicate file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
        } catch (e: Exception) {
            logger.warn("ADAPT Resource Sanitizer warning: ${e.message}")
        }
    }
}

tasks.matching { it.name.startsWith("compileFlutterBuild") }.configureEach {
    doFirst {
        try {
            val flutterBuildDir = file("${project.layout.buildDirectory.get().asFile}/intermediates/flutter")
            if (flutterBuildDir.exists()) {
                flutterBuildDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                        logger.warn("ADAPT Flutter Asset Pre-Sanitizer: Deleting duplicate file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
        } catch (e: Exception) {
            logger.warn("ADAPT Flutter Asset Pre-Sanitizer warning: ${e.message}")
        }
    }
    doLast {
        try {
            val flutterBuildDir = file("${project.layout.buildDirectory.get().asFile}/intermediates/flutter")
            if (flutterBuildDir.exists()) {
                flutterBuildDir.walkTopDown().forEach { file ->
                    if (file.isFile && (file.name.contains(" ") || file.name.contains(" 2") || file.name.contains(" 3"))) {
                        logger.warn("ADAPT Flutter Asset Sanitizer: Deleting duplicate file ${file.absolutePath}")
                        file.delete()
                    }
                }
            }
        } catch (e: Exception) {
            logger.warn("ADAPT Flutter Asset Sanitizer warning: ${e.message}")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
