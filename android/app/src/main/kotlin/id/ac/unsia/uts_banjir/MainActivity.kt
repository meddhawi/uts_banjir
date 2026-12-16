package id.ac.unsia.uts_banjir

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "id.ac.unsia.uts_banjir/peta",
        ).setMethodCallHandler { call, result ->
            if (call.method != "bukaPeta") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val lintang = call.argument<Double>("lintang")
            val bujur = call.argument<Double>("bujur")
            if (lintang == null || lintang !in -90.0..90.0 ||
                bujur == null || bujur !in -180.0..180.0
            ) {
                result.error("KOORDINAT_INVALID", "Koordinat di luar rentang.", null)
                return@setMethodCallHandler
            }

            try {
                result.success(bukaPeta(lintang, bujur))
            } catch (error: SecurityException) {
                result.error("INTENT_DIBLOKIR", error.localizedMessage, null)
            }
        }
    }

    private fun bukaPeta(lintang: Double, bujur: Double): String? {
        val koordinat = "$lintang,$bujur"
        val geo = Uri.parse("geo:$koordinat?q=${Uri.encode(koordinat)}")
        try {
            startActivity(Intent(Intent.ACTION_VIEW, geo))
            return "geo"
        } catch (_: ActivityNotFoundException) {
            // Jika perangkat tidak punya penangan geo:, buka titik yang sama lewat web.
        }

        val web = Uri.parse("https://www.openstreetmap.org").buildUpon()
            .appendQueryParameter("mlat", lintang.toString())
            .appendQueryParameter("mlon", bujur.toString())
            .fragment("map=17/$lintang/$bujur")
            .build()
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, web).addCategory(Intent.CATEGORY_BROWSABLE))
            "web"
        } catch (_: ActivityNotFoundException) {
            null
        }
    }
}
