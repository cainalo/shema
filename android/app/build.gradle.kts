plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "br.com.cainalo.shema"
    // 37 (não flutter.compileSdkVersion=36): flutter_local_notifications
    // e androidx.core 1.19 exigem compileSdk >= 37 — sem isso o CI
    // falha em :app:checkReleaseAarMetadata (runs 9-12). compileSdk
    // não muda o comportamento em runtime; targetSdk segue o do Flutter.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Exigido pelo flutter_local_notifications (AAR metadata).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "br.com.cainalo.shema"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // APK leve: só arm64, como aprendido na Turmora.
        ndk {
            abiFilters += listOf("arm64-v8a")
        }
    }

    signingConfigs {
        // Assinatura FIXA do Shemá (bug 2026-12-19): assinar com a
        // keystore de debug padrão do AGP fez cada release sair com
        // uma assinatura nova — o build final regenerava a keystore
        // em vez de reusar a restaurada do cache, e instalar por
        // cima dava conflito de pacote. Agora a release assina com
        // este arquivo explícito, que o CI materializa a partir da
        // keystore guardada (cache shema-android-signing-v1 ou
        // segredo SHEMA_DEBUG_KEYSTORE_BASE64) e confere a
        // impressão digital do certificado antes de publicar:
        // se a assinatura mudar, o CI falha e nada é publicado.
        create("shema") {
            val keystore = file("signing/debug.keystore")
            if (keystore.exists()) {
                storeFile = keystore
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }
    }

    buildTypes {
        release {
            // Com a keystore fixa presente (CI), assina com ela.
            // Sem ela (build local de desenvolvimento), cai para a
            // debug padrão só para o build não travar — esse APK
            // local NÃO é release e o CI barra assinatura divergente.
            signingConfig = if (file("signing/debug.keystore").exists()) {
                signingConfigs.getByName("shema")
            } else {
                signingConfigs.getByName("debug")
            }
            // Primeira release: R8/shrink desligados. A compilação de release
            // falhava no CI (run 4) na etapa do APK; sem minificação o build
            // fica previsível com os plugins de câmera/áudio/vídeo. Religar
            // depois, com o log do R8 em mãos e regras conferidas.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}

// Ícone novo do Dabar em todos os mipmaps: os PNG viajam como
// texto base64 (icon-b64/) e são materializados antes dos
// recursos, para o launcher nunca mostrar o ícone antigo.
val materializarIconeDabar by tasks.registering {
    doLast {
        listOf("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi").forEach { densidade ->
            val origem = project.file("icon-b64/ic_launcher-$densidade.b64")
            if (origem.exists()) {
                val destino = project.file("src/main/res/mipmap-$densidade/ic_launcher.png")
                destino.parentFile.mkdirs()
                destino.writeBytes(
                    java.util.Base64.getDecoder().decode(origem.readText().trim())
                )
            }
        }
    }
}
tasks.configureEach {
    if (name == "preBuild") dependsOn(materializarIconeDabar)
}
