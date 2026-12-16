plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.ksp)
}

android {
    namespace = "com.andy.fielddogwater"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.andy.fielddogwater"
        minSdk = 24
        targetSdk = 36
        versionCode = 8
        versionName = "1.0.5"

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"

        // Default to Google Official Test AdMob IDs (Fail-safe protection)
        manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
        buildConfigField("String", "ADMOB_APP_ID", "\"ca-app-pub-3940256099942544~3347511713\"")
        buildConfigField("String", "ADMOB_REWARDED_UNIT_ID", "\"ca-app-pub-3940256099942544/5224354917\"")
        buildConfigField("Boolean", "IS_PRODUCTION_ADS", "false")
    }

    signingConfigs {
        create("release") {
            val storeFilePath = (findProperty("FIELDDOGWATER_UPLOAD_STORE_FILE") as? String)
                ?: providers.gradleProperty("FIELDDOGWATER_UPLOAD_STORE_FILE").orNull
            val storePasswordProp = (findProperty("FIELDDOGWATER_UPLOAD_STORE_PASSWORD") as? String)
                ?: providers.gradleProperty("FIELDDOGWATER_UPLOAD_STORE_PASSWORD").orNull
            val keyAliasProp = (findProperty("FIELDDOGWATER_UPLOAD_KEY_ALIAS") as? String)
                ?: providers.gradleProperty("FIELDDOGWATER_UPLOAD_KEY_ALIAS").orNull
            val keyPasswordProp = (findProperty("FIELDDOGWATER_UPLOAD_KEY_PASSWORD") as? String)
                ?: providers.gradleProperty("FIELDDOGWATER_UPLOAD_KEY_PASSWORD").orNull

            if (!storeFilePath.isNullOrBlank()) {
                val resolvedFile = file(storeFilePath)
                if (resolvedFile.exists()) {
                    storeFile = resolvedFile
                    storePassword = storePasswordProp
                    keyAlias = keyAliasProp
                    keyPassword = keyPasswordProp
                }
            }
        }
    }

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
            buildConfigField("String", "ADMOB_APP_ID", "\"ca-app-pub-3940256099942544~3347511713\"")
            buildConfigField("String", "ADMOB_REWARDED_UNIT_ID", "\"ca-app-pub-3940256099942544/5224354917\"")
            buildConfigField("Boolean", "IS_PRODUCTION_ADS", "false")
        }
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            manifestPlaceholders["admobAppId"] = "ca-app-pub-9011851536297498~6506657348"
            buildConfigField("String", "ADMOB_APP_ID", "\"ca-app-pub-9011851536297498~6506657348\"")
            buildConfigField("String", "ADMOB_REWARDED_UNIT_ID", "\"ca-app-pub-9011851536297498/9325051515\"")
            buildConfigField("Boolean", "IS_PRODUCTION_ADS", "true")
            ndk {
                debugSymbolLevel = "FULL"
            }
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    buildFeatures {
        compose = true
        buildConfig = true
    }
    testOptions {
        unitTests {
            isIncludeAndroidResources = true
        }
    }
}

configurations.all {
    resolutionStrategy {
        force(
            "org.ow2.asm:asm:9.9",
            "org.ow2.asm:asm-commons:9.9",
            "org.ow2.asm:asm-tree:9.9",
            "org.ow2.asm:asm-analysis:9.9",
            "org.ow2.asm:asm-util:9.9"
        )
    }
}

dependencies {
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.material.icons.extended)
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.ui.tooling.preview)
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.lifecycle.runtime.ktx)

    // Google Play Billing
    implementation(libs.android.billing.ktx)

    // Google Mobile Ads & UMP
    implementation(libs.play.services.ads)
    implementation(libs.user.messaging.platform)

    // Room Database
    implementation(libs.androidx.room.runtime)
    implementation(libs.androidx.room.ktx)
    ksp(libs.androidx.room.compiler)
    testImplementation(libs.androidx.room.testing)

    // Unit & Android Testing
    testImplementation(libs.junit)
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.9.0")
    testImplementation("org.robolectric:robolectric:4.16.1")
    testImplementation("androidx.test:core:1.6.1")
    testImplementation(libs.androidx.room.testing)
    testImplementation(libs.androidx.compose.ui.test.junit4)
    debugImplementation(libs.androidx.compose.ui.test.manifest)
    androidTestImplementation(platform(libs.androidx.compose.bom))
    androidTestImplementation(libs.androidx.compose.ui.test.junit4)
    androidTestImplementation(libs.androidx.espresso.core)
    androidTestImplementation(libs.androidx.junit)
    debugImplementation(libs.androidx.compose.ui.test.manifest)
    debugImplementation(libs.androidx.compose.ui.tooling)
}
