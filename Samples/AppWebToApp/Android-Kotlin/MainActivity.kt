package com.example.paynowbiz

/*
 * 페이나우비즈 앱투앱 샘플 (Android · Kotlin)
 *
 *  1. 가맹점 서버(PHP·JSP·ASP.NET·Classic ASP·Node.js·Python 샘플의 pay 페이지)에 결제 정보를 보내
 *     앱 호출 URL을 받습니다.
 *  2. 받은 URL로 페이나우비즈 앱을 호출합니다.
 *  3. 결제가 끝나면 페이나우비즈 앱이 종료(finish)되면서 이 화면으로 돌아오고,
 *     callbackurl=Y로 요청한 경우 결과를 Intent로 돌려줍니다. (onActivityResult)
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

        // 앱투앱 Android는 callbackurl=Y로 요청해야 결과를 Intent로 돌려받습니다.
        private const val CALLBACK_URL = "Y"

        private const val REQUEST_PAYNOWBIZ = 1001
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
            startActivityForResult(Intent(Intent.ACTION_VIEW, Uri.parse(appUrl)), REQUEST_PAYNOWBIZ)
        } catch (e: ActivityNotFoundException) {
            // 페이나우비즈 앱 미설치 : 스토어로 이동 (인증 앱 com.lguopg.paynowauth, 미인증 앱 com.lguopg.paynow)
            val pkg = if (appUrl.startsWith("paynowauth://")) "com.lguopg.paynowauth" else "com.lguopg.paynow"
            logView.text = "페이나우비즈 앱이 설치되어 있지 않습니다."
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$pkg")))
            } catch (e2: ActivityNotFoundException) {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$pkg")))
            }
        }
    }

    // 3. 결제 결과 받기 (페이나우비즈 앱 종료 후 이 화면으로 돌아옴)
    //    결과 항목 : respcd, respmsg, version, oid, paynowbiz_oid, pay_type, tid, amount, vbv_eci, reserved1~5 ...
    //    결제 확정은 노티(hashdata3 검증)나 조회 API로 확인하세요.
    @Deprecated("Activity Result API를 쓰는 경우 registerForActivityResult로 바꿔도 됩니다.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_PAYNOWBIZ) return
        val extras = data?.extras
        if (extras == null || extras.isEmpty) {
            logView.text = "결제 결과가 없습니다. (사용자 취소 또는 callbackurl 미설정)"
            return
        }
        logView.text = buildString {
            append("결제 결과\n")
            for (key in extras.keySet()) {
                append(key).append(" = ").append(extras.get(key)).append("\n")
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
