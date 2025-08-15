package com.aman.amanet.tls

import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.net.URL
import javax.net.ssl.HttpsURLConnection
import java.security.cert.X509Certificate
import java.util.concurrent.Executors

class CertInspectorPlugin: FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private val executor = Executors.newSingleThreadExecutor()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.aman.amanet/tls")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "check") {
            val host = call.argument<String>("host") ?: run {
                result.error("bad_args", "host required", null); return
            }
            executor.execute {
                try {
                    val url = URL("https://$host")
                    val conn = (url.openConnection() as HttpsURLConnection)
                    conn.connectTimeout = 3000
                    conn.readTimeout = 3000
                    conn.connect()
                    val certs = conn.serverCertificates
                    var sanMismatch = false
                    var ageDays = 0
                    var daysToExpiry = 0
                    if (certs.isNotEmpty()) {
                        val x509 = certs[0] as X509Certificate
                        x509.checkValidity()
                        val subject = x509.subjectX500Principal.name
                        val cn = subject.split(",").firstOrNull { it.trim().startsWith("CN=") }?.substringAfter("CN=")
                        if (cn != null && !host.endsWith(cn.removePrefix("*."))) {
                            sanMismatch = true
                        }
                        val now = System.currentTimeMillis()
                        ageDays = ((now - x509.notBefore.time) / (1000 * 60 * 60 * 24)).toInt()
                        daysToExpiry = ((x509.notAfter.time - now) / (1000 * 60 * 60 * 24)).toInt()
                    }
                    conn.disconnect()
                    result.success(mapOf(
                        "sanMismatch" to sanMismatch,
                        "handshakeFailed" to false,
                        "ageDays" to ageDays,
                        "daysToExpiry" to daysToExpiry
                    ))
                } catch (e: Exception) {
                    Log.w("CertInspector", "TLS check failed", e)
                    result.success(mapOf(
                        "sanMismatch" to false,
                        "handshakeFailed" to true,
                        "ageDays" to 0,
                        "daysToExpiry" to 0
                    ))
                }
            }
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }
}