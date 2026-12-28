package com.example.paynowbiz

/*
 * 페이나우비즈 앱투앱 샘플 (Android · Kotlin)
 *
 *  1. 가맹점 서버(PHP·JSP·ASP.NET·Classic ASP·Node.js·Python 샘플의 pay 페이지)에 결제 정보를 보내
 *     앱 호출 URL을 받습니다.
 *  2. 받은 URL로 페이나우비즈 앱을 호출합니다.
 *  3. 결제가 끝나면 callbackurl(가맹점 앱 스킴)로 결과가 돌아옵니다.
 *
 *  - data 암호화와 hmac에는 certkey가 필요합니다. certkey는 비밀값이므로 앱에 넣지 않고,
 *    호출 URL은 가맹점 서버에서 만듭니다.
 *  - nonce는 한 번만 쓸 수 있으므로 앱을 호출할 때마다 서버에서 URL을 새로 받으세요.
 *  - 추가 라이브러리는 필요 없습니다. (minSdk 21 이상)
 */

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import kotlin.concurrent.thread

class MainActivity : Activity() {

    companion object {
        // 가맹점 서버의 앱 호출 URL 생성 주소 (예: PHP 샘플의 pay.php)
        private const val PAY_URL = "https://merchant.example.com/paynowbiz/pay.php"

        // 결제 결과를 돌려받을 가맹점 앱 스킴 (AndroidManifest.xml의 intent-filter와 같아야 합니다)
        private const val CALLBACK_URL = "myshop://paynowbiz/callback"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private lateinit var logView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        val payButton = Button(this).apply {
            text = "페이나우비즈 결제"
            setOnClickListener { requestPayment() }
        }
        logView = TextView(this)
        layout.addView(payButton)
        layout.addView(logView)
        setContentView(layout)

        handleCallback(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleCallback(intent)
    }

    // 1. 가맹점 서버에서 앱 호출 URL 받기
    private fun requestPayment() {
        val params = linkedMapOf(
            "method" to "normal",          // normal 일반결제, simple 간편결제, cancel 간편취소, transaction 거래내역
            "auth" to "auth",              // auth 인증 앱(paynowauth), unauth 미인증 앱(paynow)
            "type" to "APP",
            "reqtype" to "JSON",
            "amount_modify" to "N",
            "subid" to "ABC001",
            "name" to "홍길동",
            "autoreg" to "Y",
            "oid" to "ORDER${System.currentTimeMillis()}",
            "amount" to "1000",
            "productinfo" to "상품명",
            "callbackurl" to CALLBACK_URL
        )

        thread {
            try {
                val appUrl = post(PAY_URL, params)
                mainHandler.post { launchPaynowBiz(appUrl) }
            } catch (e: Exception) {
                mainHandler.post { logView.text = "URL 요청 실패: ${e.message}" }
            }
        }
    }

    // 2. 페이나우비즈 앱 호출
    private fun launchPaynowBiz(appUrl: String) {
        if (!appUrl.startsWith("paynowauth://") && !appUrl.startsWith("paynow://")) {
            logView.text = "가맹점 서버 응답이 앱 호출 URL이 아닙니다.\n$appUrl"
            return
        }
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(appUrl)))
        } catch (e: ActivityNotFoundException) {
            logView.text = "페이나우비즈 앱이 설치되어 있지 않습니다."
        }
    }

    // 3. 결제 결과 받기 (CALLBACK_URL로 앱이 다시 열림)
    //    결과 파라미터(respcd, respmsg, oid, paynowbiz_oid, tid, amount ...)가 전달되는 형식은
    //    페이나우비즈 연동 가이드의 응답 항목을 확인하세요.
    private fun handleCallback(intent: Intent?) {
        val uri = intent?.data ?: return
        if (uri.scheme != "myshop") return
        logView.text = buildString {
            append("결제 결과\n")
            for (name in uri.queryParameterNames) {
                append(name).append(" = ").append(uri.getQueryParameter(name)).append("\n")
            }
        }
    }

    // application/x-www-form-urlencoded POST, 응답 본문(UTF-8)을 돌려줍니다.
    private fun post(url: String, params: Map<String, String>): String {
        val body = params.entries.joinToString("&") {
            URLEncoder.encode(it.key, "UTF-8") + "=" + URLEncoder.encode(it.value, "UTF-8")
        }
        val conn = URL(url).openConnection() as HttpURLConnection
        try {
            conn.requestMethod = "POST"
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            conn.connectTimeout = 10000
            conn.readTimeout = 10000
            conn.doOutput = true
            conn.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            if (conn.responseCode != 200) throw Exception("HTTP ${conn.responseCode}")
            return conn.inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }.trim()
        } finally {
            conn.disconnect()
        }
    }
}
