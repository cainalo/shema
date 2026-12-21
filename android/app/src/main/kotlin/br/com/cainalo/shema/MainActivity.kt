package br.com.cainalo.shema

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var voz: TextToSpeech? = null
    private var vozPronta = false
    private var vozFalhou = false
    private val pendentesVoz = mutableListOf<Pair<(TextToSpeech) -> Unit, () -> Unit>>()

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
        // Voz de leitura do próprio aparelho: nenhum texto sai do
        // celular. As vozes reais são as instaladas no Android; o
        // Dart escolhe perfil (tom/ritmo) e, se quiser, uma voz.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "br.com.cainalo.shema/voz")
            .setMethodCallHandler { chamada, resultado ->
                try {
                    when (chamada.method) {
                        "vozes" -> comVoz(aoFalhar = { resultado.success(emptyList<Map<String, Any>>()) }) { tts ->
                            val lista = try {
                                tts.voices.orEmpty().map { v ->
                                    mapOf(
                                        "nome" to v.name,
                                        "idioma" to v.locale.toLanguageTag(),
                                        "qualidade" to v.quality
                                    )
                                }
                            } catch (e: Exception) {
                                Log.w("Shema", "listar vozes", e)
                                emptyList()
                            }
                            resultado.success(lista)
                        }
                        "falar" -> {
                            val texto = chamada.argument<String>("texto").orEmpty()
                            val idioma = chamada.argument<String>("idioma") ?: "pt-BR"
                            val nomeVoz = chamada.argument<String>("voz").orEmpty()
                            val tom = chamada.argument<Double>("tom") ?: 1.0
                            val ritmo = chamada.argument<Double>("ritmo") ?: 0.92
                            if (texto.isBlank()) {
                                resultado.success(false)
                            } else {
                                comVoz(aoFalhar = { resultado.success(false) }) { tts ->
                                    resultado.success(
                                        falar(tts, texto, idioma, nomeVoz, tom, ritmo)
                                    )
                                }
                            }
                        }
                        "parar" -> {
                            voz?.stop()
                            resultado.success(true)
                        }
                        else -> resultado.notImplemented()
                    }
                } catch (e: Exception) {
                    Log.e("Shema", "canal voz: ${chamada.method}", e)
                    if (chamada.method == "vozes") {
                        resultado.success(emptyList<Map<String, Any>>())
                    } else {
                        resultado.success(false)
                    }
                }
            }
    }


    /**
     * Cria o TTS uma vez e só chama [acao] quando ele estiver pronto.
     * Se o aparelho não tiver voz, [aoFalhar] responde na hora — a
     * tela nunca fica esperando um resultado que não vem.
     */
    private fun comVoz(
        aoFalhar: () -> Unit,
        acao: (TextToSpeech) -> Unit
    ) {
        val atual = voz
        if (atual != null && vozPronta) {
            acao(atual)
            return
        }
        if (atual != null && vozFalhou) {
            aoFalhar()
            return
        }
        pendentesVoz.add(acao to aoFalhar)
        if (atual != null) return
        voz = TextToSpeech(applicationContext) { status ->
            vozPronta = status == TextToSpeech.SUCCESS
            vozFalhou = !vozPronta
            val pendentes = pendentesVoz.toList()
            pendentesVoz.clear()
            if (vozPronta) {
                voz?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(utteranceId: String?) {}
                    override fun onDone(utteranceId: String?) {}
                    @Deprecated("deprecated")
                    override fun onError(utteranceId: String?) {
                        Log.w("Shema", "voz: erro na leitura $utteranceId")
                    }
                })
                val tts = voz
                if (tts == null) {
                    pendentes.forEach { it.second() }
                } else {
                    pendentes.forEach { it.first(tts) }
                }
            } else {
                Log.e("Shema", "voz: TTS não iniciou ($status)")
                pendentes.forEach { it.second() }
            }
        }
    }

    private fun falar(
        tts: TextToSpeech,
        texto: String,
        idioma: String,
        nomeVoz: String,
        tom: Double,
        ritmo: Double
    ): Boolean {
        val locale = localePara(idioma, tts)
        val resultadoIdioma = tts.setLanguage(locale)
        if (resultadoIdioma == TextToSpeech.LANG_MISSING_DATA ||
            resultadoIdioma == TextToSpeech.LANG_NOT_SUPPORTED
        ) {
            Log.w("Shema", "voz: idioma $idioma indisponível")
            // Ainda tenta com a voz padrão: melhor ler do que ficar mudo.
        }
        if (nomeVoz.isNotBlank()) {
            try {
                tts.voices?.firstOrNull { it.name == nomeVoz }?.let { escolhida ->
                    // Voz escolhida de outro idioma só vale se combinar
                    // com o texto; senão o latim sairia com voz pt-BR.
                    val prefixo = idioma.substringBefore('-').lowercase()
                    val prefixoVoz = escolhida.locale.language.lowercase()
                    if (prefixo == prefixoVoz ||
                        (prefixo == "la" && prefixoVoz in listOf("la", "it", "es"))
                    ) {
                        tts.voice = escolhida
                    }
                }
            } catch (e: Exception) {
                Log.w("Shema", "voz: escolher $nomeVoz", e)
            }
        }
        tts.setPitch(tom.toFloat().coerceIn(0.5f, 2.0f))
        tts.setSpeechRate(ritmo.toFloat().coerceIn(0.5f, 1.5f))
        val parametros = android.os.Bundle().apply {
            putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, 1.0f)
        }
        val r = tts.speak(
            texto,
            TextToSpeech.QUEUE_FLUSH,
            parametros,
            "shema-leitura"
        )
        return r == TextToSpeech.SUCCESS
    }

    /**
     * Latim nem sempre tem voz própria no aparelho; italiano e
     * espanhol pronunciam o latim litúrgico bem melhor que português.
     */
    private fun localePara(idioma: String, tts: TextToSpeech): Locale {
        if (!idioma.startsWith("la")) return Locale.forLanguageTag(idioma)
        for (candidato in listOf("la", "it-IT", "es-ES", "pt-BR")) {
            val locale = Locale.forLanguageTag(candidato)
            val disponivel = try {
                tts.isLanguageAvailable(locale)
            } catch (e: Exception) {
                TextToSpeech.LANG_NOT_SUPPORTED
            }
            if (disponivel >= TextToSpeech.LANG_AVAILABLE) return locale
        }
        return Locale.forLanguageTag("pt-BR")
    }

    override fun onDestroy() {
        voz?.stop()
        voz?.shutdown()
        voz = null
        super.onDestroy()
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
