package com.example.paynowbiz;

/*
 * 페이나우비즈 앱투앱 샘플 (Android · Java)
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
 *  - 추가 라이브러리는 필요 없습니다. (minSdk 21 이상, Java 8 문법)
 */

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class MainActivity extends Activity {

    // 가맹점 서버의 앱 호출 URL 생성 주소 (예: PHP 샘플의 pay.php)
    private static final String PAY_URL = "https://merchant.example.com/paynowbiz/pay.php";

    // 앱투앱 Android는 callbackurl=Y로 요청해야 결과를 Intent로 돌려받습니다.
    private static final String CALLBACK_URL = "Y";

    private static final int REQUEST_PAYNOWBIZ = 1001;

    private final ExecutorService executor = Executors.newSingleThreadExecutor();
    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private TextView logView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        Button payButton = new Button(this);
        payButton.setText("페이나우비즈 결제");
        payButton.setOnClickListener(v -> requestPayment());
        logView = new TextView(this);
        layout.addView(payButton);
        layout.addView(logView);
        setContentView(layout);
    }

    // 1. 가맹점 서버에서 앱 호출 URL 받기
    private void requestPayment() {
        final Map<String, String> params = new LinkedHashMap<>();
        params.put("method", "normal");          // normal 일반결제, simple 간편결제, cancel 간편취소, transaction 거래내역
        params.put("auth", "auth");              // auth 인증 앱(paynowauth), unauth 미인증 앱(paynow)
        params.put("type", "APP");
        params.put("reqtype", "JSON");
        params.put("amount_modify", "N");
        params.put("subid", "ABC001");
        params.put("name", "홍길동");
        params.put("autoreg", "Y");
        params.put("oid", "ORDER" + System.currentTimeMillis());
        params.put("amount", "1000");
        params.put("productinfo", "상품명");
        params.put("callbackurl", CALLBACK_URL);

        executor.execute(() -> {
            try {
                final String appUrl = post(PAY_URL, params);
                mainHandler.post(() -> launchPaynowBiz(appUrl));
            } catch (final Exception e) {
                mainHandler.post(() -> logView.setText("URL 요청 실패: " + e.getMessage()));
            }
        });
    }

    // 2. 페이나우비즈 앱 호출
    private void launchPaynowBiz(String appUrl) {
        if (!appUrl.startsWith("paynowauth://") && !appUrl.startsWith("paynow://")) {
            logView.setText("가맹점 서버 응답이 앱 호출 URL이 아닙니다.\n" + appUrl);
            return;
        }
        try {
            startActivityForResult(new Intent(Intent.ACTION_VIEW, Uri.parse(appUrl)), REQUEST_PAYNOWBIZ);
        } catch (ActivityNotFoundException e) {
            // 페이나우비즈 앱 미설치 : 스토어로 이동 (인증 앱 com.lguopg.paynowauth, 미인증 앱 com.lguopg.paynow)
            String pkg = appUrl.startsWith("paynowauth://") ? "com.lguopg.paynowauth" : "com.lguopg.paynow";
            logView.setText("페이나우비즈 앱이 설치되어 있지 않습니다.");
            try {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=" + pkg)));
            } catch (ActivityNotFoundException e2) {
                startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=" + pkg)));
            }
        }
    }

    // 3. 결제 결과 받기 (페이나우비즈 앱 종료 후 이 화면으로 돌아옴)
    //    결과 항목 : respcd, respmsg, version, oid, paynowbiz_oid, pay_type, tid, amount, vbv_eci, reserved1~5 ...
    //    결제 확정은 노티(hashdata3 검증)나 조회 API로 확인하세요.
    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != REQUEST_PAYNOWBIZ) {
            return;
        }
        Bundle extras = data == null ? null : data.getExtras();
        if (extras == null || extras.isEmpty()) {
            logView.setText("결제 결과가 없습니다. (사용자 취소 또는 callbackurl 미설정)");
            return;
        }
        StringBuilder sb = new StringBuilder("결제 결과\n");
        for (String key : extras.keySet()) {
            sb.append(key).append(" = ").append(extras.get(key)).append("\n");
        }
        logView.setText(sb.toString());
    }

    // application/x-www-form-urlencoded POST, 응답 본문(UTF-8)을 돌려줍니다.
    private static String post(String url, Map<String, String> params) throws Exception {
        StringBuilder body = new StringBuilder();
        for (Map.Entry<String, String> e : params.entrySet()) {
            if (body.length() > 0) body.append("&");
            body.append(URLEncoder.encode(e.getKey(), "UTF-8")).append("=").append(URLEncoder.encode(e.getValue(), "UTF-8"));
        }
        HttpURLConnection conn = (HttpURLConnection) new URL(url).openConnection();
        try {
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(10000);
            conn.setDoOutput(true);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(body.toString().getBytes("UTF-8"));
            }
            if (conn.getResponseCode() != 200) {
                throw new Exception("HTTP " + conn.getResponseCode());
            }
            StringBuilder sb = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"))) {
                String line;
                while ((line = reader.readLine()) != null) sb.append(line);
            }
            return sb.toString().trim();
        } finally {
            conn.disconnect();
        }
    }
}
