import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.Base64;
import java.util.Date;
import java.util.TimeZone;
import java.util.UUID;

public class PaynowbizHmac {

    /** HMAC-SHA256(key=certkey) 결과 바이트를 Base64로 인코딩합니다. */
    public static String makeHmac(String certkey, String message) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(certkey.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        byte[] signature = mac.doFinal(message.getBytes(StandardCharsets.UTF_8));
        return Base64.getEncoder().encodeToString(signature);
    }

    /** 요청마다 새로 만듭니다. 하이픈을 뺀 UUID(32자) */
    public static String newNonce() {
        return UUID.randomUUID().toString().replace("-", "");
    }

    /** 한국 시간 yyyyMMddHHmmss */
    public static String newTimestamp() {
        SimpleDateFormat format = new SimpleDateFormat("yyyyMMddHHmmss");
        format.setTimeZone(TimeZone.getTimeZone("Asia/Seoul"));
        return format.format(new Date());
    }

    public static void main(String[] args) throws Exception {
        // 연동 가이드의 검증용 예시(간편결제)
        String hmac = makeHmac("TESTCERTKEY12345",
                "testmert" + "ABC001" + "1000" + "ORDER0001"
                + "0f8fad5bd9cb469fa16570867728950e" + "20261210143000");
        System.out.println(hmac);  // 6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=
        System.out.println(newNonce() + " " + newTimestamp());
    }
}
