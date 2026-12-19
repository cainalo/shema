package br.com.cainalo.shema

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Folha de partilha do sistema para citações da Bíblia, sem plugin.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "br.com.cainalo.shema/partilha")
            .setMethodCallHandler { chamada, resultado ->
                if (chamada.method == "partilhar") {
                    val texto = chamada.argument<String>("texto").orEmpty()
                    val envio = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, texto)
                    }
                    startActivity(Intent.createChooser(envio, "Partilhar citação"))
                    resultado.success(true)
                } else {
                    resultado.notImplemented()
                }
            }
    }
}
