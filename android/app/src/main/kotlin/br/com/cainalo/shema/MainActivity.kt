package br.com.cainalo.shema

import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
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
                    resultado.success(false)
                }
            }
    }

    /**
     * Abre o instalador do Android com o APK da atualização já
     * baixado dentro do Shemá. Sem a permissão de instalar por este
     * app (Android 8+), abre a tela do sistema para conceder e
     * devolve false: a pessoa volta e toca de novo, sem baixar
     * outra vez. Nunca abre navegador nem página externa.
     */
    private fun instalarApk(caminho: String): Boolean {
        val arquivo = File(caminho)
        if (!arquivo.exists()) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            val permissao = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            )
            startActivity(permissao)
            return false
        }
        val uri: Uri = FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            arquivo
        )
        val instalador = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(instalador)
        return true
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
