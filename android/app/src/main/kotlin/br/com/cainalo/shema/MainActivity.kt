package br.com.cainalo.shema

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Folha de partilha do sistema, sem plugin: citação em texto,
        // arte do roteiro como imagem e baixar a arte para a galeria.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "br.com.cainalo.shema/partilha")
            .setMethodCallHandler { chamada, resultado ->
                try {
                    when (chamada.method) {
                        "partilhar" -> {
                            val texto = chamada.argument<String>("texto").orEmpty()
                            val envio = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_TEXT, texto)
                            }
                            startActivity(Intent.createChooser(envio, "Partilhar"))
                            resultado.success(true)
                        }
                        "partilharImagem" -> {
                            val caminho = chamada.argument<String>("caminho").orEmpty()
                            val texto = chamada.argument<String>("texto").orEmpty()
                            val arquivo = File(caminho)
                            val uri: Uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                arquivo
                            )
                            val envio = Intent(Intent.ACTION_SEND).apply {
                                type = "image/png"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                if (texto.isNotEmpty()) putExtra(Intent.EXTRA_TEXT, texto)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(Intent.createChooser(envio, "Partilhar arte"))
                            resultado.success(true)
                        }
                        "salvarImagem" -> {
                            val bytes = chamada.argument<ByteArray>("bytes")
                            val nome = chamada.argument<String>("nome")
                                ?: "roteiro-shema.png"
                            if (bytes == null) {
                                resultado.success(false)
                                return@setMethodCallHandler
                            }
                            resultado.success(salvarNaGaleria(bytes, nome))
                        }
                        "instalarApk" -> {
                            val caminho = chamada.argument<String>("caminho").orEmpty()
                            resultado.success(instalarApk(caminho))
                        }
                        else -> resultado.notImplemented()
                    }
                } catch (e: Exception) {
                    // Nunca engolir em silêncio: foi assim que o botão
                    // "Permitir e instalar" virou toque sem resposta.
                    Log.e("Shema", "canal partilha: ${chamada.method}", e)
                    if (chamada.method == "instalarApk") {
                        resultado.success("erro")
                    } else {
                        resultado.success(false)
                    }
                }
            }
    }

    /**
     * Abre o instalador do Android com o APK da atualização já
     * baixado dentro do Shemá. Devolve o que aconteceu, para a tela
     * nunca ficar muda: "instalador" (abriu), "permissao" (abriu a
     * tela do sistema para conceder instalar pelo Shemá; ao voltar,
     * o app tenta de novo sozinho) ou "erro". Nunca abre navegador
     * nem página externa.
     */
    private fun instalarApk(caminho: String): String {
        val arquivo = File(caminho)
        if (!arquivo.exists()) {
            Log.e("Shema", "instalarApk: arquivo sumiu: $caminho")
            return "erro"
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            return if (abrirPermissaoInstalacao()) "permissao" else "erro"
        }
        val uri: Uri = FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            arquivo
        )
        val instalador = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            // Alguns instaladores só leem a URI pelo ClipData.
            clipData = ClipData.newUri(contentResolver, "Shema.apk", uri)
        }
        startActivity(instalador)
        return "instalador"
    }

    /** Tela do sistema "instalar apps desconhecidos" deste app. */
    private fun abrirPermissaoInstalacao(): Boolean {
        val tentativas = listOf(
            Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            ),
            Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES),
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            )
        )
        for (intencao in tentativas) {
            try {
                startActivity(intencao)
                return true
            } catch (e: ActivityNotFoundException) {
                Log.w("Shema", "sem tela para ${intencao.action}", e)
            }
        }
        return false
    }

    private fun salvarNaGaleria(bytes: ByteArray, nome: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val valores = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, nome)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Shemá")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            valores
        ) ?: return false
        contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
            ?: return false
        valores.clear()
        valores.put(MediaStore.Images.Media.IS_PENDING, 0)
        contentResolver.update(uri, valores, null, null)
        return true
    }
}
