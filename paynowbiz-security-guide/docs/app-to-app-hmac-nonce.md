# ① APP(Web) to APP 연동: nonce·timestamp 추가, hmac 생성 방식 변경

| 항목 | 내용 |
|---|---|
| 대상 | 가맹점 앱 또는 웹에서 페이나우비즈 앱을 호출(`paynow://`, `paynowauth://`)하여 결제하는 가맹점 |
| 적용 기한 | **2027년 2월 말** |
| 적용 URL | `paymentSimple`(간편결제), `paymentCancel`(간편취소), `payment`(일반결제), `transaction`(거래내역) **전체** |
| 규격서 | [paynowbiz-app-to-app-guide-hmac-nonce-timestamp.pdf](../spec/paynowbiz-app-to-app-guide-hmac-nonce-timestamp.pdf) |

## 1. 무엇이 바뀌나요

| 구분 | 기존 | 변경 |
|---|---|---|
| hmac 생성 방식 | SHA-256 (certkey를 원문에 포함) | **HMAC-SHA256 (키: certkey)**, 원문에서 certkey 제외 |
| 요청 재사용 방지 | 없음 | data에 **nonce, timestamp 추가 (필수)**, hmac 원문 끝에도 추가 |
| data 암호화 | AES-128-ECB | **변경 없음** (2027년 4월 말 별도 변경 예정, [②](app-to-app-encryption.md) 참고) |

## 2. 적용 일정과 유예 기간 운영

| 기간 | 처리 방식 |
|---|---|
| 2027년 2월 말까지 (유예 기간) | 요청에 nonce가 **없으면** 기존 hmac 방식으로 검증합니다.<br>요청에 nonce가 **있으면** 변경된 HMAC-SHA256 방식으로 검증합니다. |
| 2027년 3월부터 | nonce 또는 timestamp가 없는 요청은 **거절**되어 결제가 진행되지 않습니다. |

> **한 번 적용하면 기존 방식으로 돌아갈 수 없습니다.**
> nonce를 포함한 요청이 처리되면 해당 상점ID(MID)는 유예 기간 중이라도 그 시점부터 변경된 방식이 필수로 적용됩니다.
> 운영 상점ID에 적용하기 전에 테스트가 필요하면 techsupport@tosspayments.com으로 요청해 주시기 바랍니다.

## 3. 변경 상세

### 3-1. data에 nonce, timestamp 추가

| 항목 | 필수 | 형식 | 설명 |
|---|---|---|---|
| nonce | 필수 | 영문, 숫자 | 앱을 호출할 때마다 새로 만드는 값입니다. 하이픈을 뺀 UUID(32자)를 권장합니다. |
| timestamp | 필수 | `yyyyMMddHHmmss` (14자리 숫자) | 앱을 호출하는 시점의 **한국 시간**입니다. 예: `20261209143000` |

`reqtype=JSON`이면 JSON 항목으로, `reqtype=PARAM`이면 파라미터 문자열 끝에 `&nonce=...&timestamp=...`로 추가합니다.

### 3-2. hmac 원문 변경

URL별로 아래 값을 **순서대로, 구분자 없이** 이어 붙인 원문을 certkey를 키로 HMAC-SHA256 서명합니다.

| URL | 기존 원문 (SHA-256) | 변경 원문 (HMAC-SHA256, 키: certkey) |
|---|---|---|
| `paymentSimple` 간편결제 | mertid + certkey + subid + amount + oid | mertid + subid + amount + oid + **nonce + timestamp** |
| `paymentCancel` 간편취소 | mertid + certkey + subid + tid + oid | mertid + subid + tid + oid + **nonce + timestamp** |
| `payment` 일반결제<br>`transaction` 거래내역 | certkey + subid | subid + **nonce + timestamp** |

### 3-3. 인코딩 규칙

1. 키(certkey)와 원문은 **UTF-8 바이트**로 넣습니다.
2. 서명 결과 **바이트를 그대로 Base64로 인코딩**합니다. 16진수 문자열로 바꾼 뒤 Base64로 인코딩하면 값이 달라집니다.
3. Base64 결과에는 `+`, `/`, `=`가 들어갈 수 있으므로 URL에 넣을 때 **URL 인코딩**합니다.
4. data에 넣은 nonce·timestamp와 hmac 원문에 쓴 nonce·timestamp는 **같은 값**이어야 합니다.

## 4. 요청 만드는 순서

```
1. nonce, timestamp 생성
2. data 구성 (기존 항목 + nonce + timestamp)
3. data 암호화 (기존 방식 그대로: AES-128-ECB → Base64 → URL 인코딩)
4. hmac 생성 (URL별 원문 → HMAC-SHA256(certkey) → Base64 → URL 인코딩)
5. URL 조립
```

**data 예시 (간편결제, `reqtype=JSON`)**

```json
{
  "version": "1.0",
  "certkey": "TESTCERTKEY12345",
  "subid": "ABC001",
  "name": "홍길동",
  "autoreg": "N",
  "oid": "ORDER0001",
  "amount": "1000",
  "callbackurl": "https://merchant.example.com/paynow/callback",
  "nonce": "0f8fad5bd9cb469fa16570867728950e",
  "timestamp": "20261210143000"
}
```

**URL 예시**

```
paynowauth://paynowbiz.tosspayments.com/paymentSimple
  ?mertid=testmert
  &type=APP
  &reqtype=JSON
  &data={암호화한 data를 URL 인코딩한 값}
  &hmac={hmac을 URL 인코딩한 값}
```

## 5. 검증용 예시 (간편결제)

구현한 코드에 아래 값을 넣어 같은 결과가 나오는지 먼저 확인하시기 바랍니다.

| 항목 | 값 |
|---|---|
| certkey | `TESTCERTKEY12345` |
| mertid | `testmert` |
| subid | `ABC001` |
| amount | `1000` |
| oid | `ORDER0001` |
| nonce | `0f8fad5bd9cb469fa16570867728950e` |
| timestamp | `20261210143000` |
| 원문 | `testmertABC0011000ORDER00010f8fad5bd9cb469fa16570867728950e20261210143000` |
| **hmac** | **`6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=`** |

## 6. 언어별 코드

아래 코드는 모두 위 검증용 예시로 결과를 확인했습니다. 실행 가능한 전체 파일은 [examples/app-to-app-hmac](../examples/app-to-app-hmac)에 있습니다.

### Java

```java
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.Base64;
import java.util.Date;
import java.util.TimeZone;
import java.util.UUID;

public static String makeHmac(String certkey, String message) throws Exception {
    Mac mac = Mac.getInstance("HmacSHA256");
    mac.init(new SecretKeySpec(certkey.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
    byte[] signature = mac.doFinal(message.getBytes(StandardCharsets.UTF_8));
    return Base64.getEncoder().encodeToString(signature);
}

String nonce = UUID.randomUUID().toString().replace("-", "");
SimpleDateFormat format = new SimpleDateFormat("yyyyMMddHHmmss");
format.setTimeZone(TimeZone.getTimeZone("Asia/Seoul"));
String timestamp = format.format(new Date());

String paymentSimpleHmac = makeHmac(certkey, mertid + subid + amount + oid + nonce + timestamp);
String paymentCancelHmac = makeHmac(certkey, mertid + subid + tid + oid + nonce + timestamp);
String paymentHmac       = makeHmac(certkey, subid + nonce + timestamp);   // payment, transaction 공통
```

> **Android API 26 미만**에서는 `java.util.Base64` 대신 `android.util.Base64.encodeToString(signature, Base64.NO_WRAP)`을 사용하시기 바랍니다. `NO_WRAP`이 없으면 끝에 줄바꿈이 붙어 값이 달라집니다.

### PHP

```php
function paynowbiz_hmac($certkey, $message) {
    // 네 번째 인자 true가 없으면 16진수 문자열이 반환되어 값이 달라집니다.
    return base64_encode(hash_hmac('sha256', $message, $certkey, true));
}

$nonce = bin2hex(random_bytes(16));   // PHP 7 이상
$timestamp = (new DateTime('now', new DateTimeZone('Asia/Seoul')))->format('YmdHis');

$hmac = paynowbiz_hmac($certkey, $mertid . $subid . $amount . $oid . $nonce . $timestamp);
$url .= '&hmac=' . urlencode($hmac);
```

### Python

```python
import base64, hashlib, hmac, uuid
from datetime import datetime, timedelta, timezone

def paynowbiz_hmac(certkey: str, message: str) -> str:
    digest = hmac.new(certkey.encode("utf-8"), message.encode("utf-8"), hashlib.sha256).digest()
    return base64.b64encode(digest).decode("ascii")

nonce = uuid.uuid4().hex
timestamp = datetime.now(timezone(timedelta(hours=9))).strftime("%Y%m%d%H%M%S")
```

### Node.js

```javascript
const crypto = require("crypto");

function paynowbizHmac(certkey, message) {
  return crypto.createHmac("sha256", Buffer.from(certkey, "utf8"))
    .update(Buffer.from(message, "utf8"))
    .digest("base64");
}

const nonce = crypto.randomUUID().replace(/-/g, "");
const kst = new Date(Date.now() + 9 * 60 * 60 * 1000);
const timestamp = kst.toISOString().replace(/[-:T]/g, "").slice(0, 14);
```

## 7. 유의 사항

- **nonce 추가와 hmac 변경은 함께 적용합니다.** 요청에 nonce가 있으면 변경된 방식으로 검증하므로, nonce만 추가하고 hmac을 기존 방식으로 보내면 인증에 실패합니다.
- **nonce는 요청마다 새로 만듭니다.** 실패한 뒤 다시 시도할 때도 새 값을 씁니다. 24시간 안에 같은 nonce로 요청하면 페이나우비즈 앱에 "이미 처리된 요청입니다." 알림이 표시되고 종료되며, 가맹점으로 콜백이 가지 않습니다.
- **timestamp는 반드시 한국 시간입니다.** 서버 시간대가 UTC이면 9시간 차이가 납니다. 페이나우비즈 서버 시각과 10분 넘게 차이 나거나 형식이 맞지 않으면 "요청 시각이 유효하지 않습니다." 알림이 표시되고 종료되며, 가맹점으로 콜백이 가지 않습니다. 서버 시각 동기화(NTP) 상태도 함께 확인하시기 바랍니다.
- **페이나우비즈 앱은 신규 버전으로 업데이트합니다.** 2027년 1월 말부터 구버전 앱으로는 결제할 수 없습니다.

## 8. 문제 해결

| 증상 | 확인할 내용 |
|---|---|
| "이미 처리된 요청입니다." 알림 후 종료 | 재시도할 때 nonce를 새로 만들었는지, nonce를 상수나 캐시로 재사용하지 않는지 |
| "요청 시각이 유효하지 않습니다." 알림 후 종료 | timestamp를 한국 시간으로 만들었는지(UTC 서버 주의), 14자리 형식인지, 서버 시각이 맞는지 |
| 인증 실패 | 아래 항목을 차례로 확인 |
| ↳ 결과가 검증용 예시와 다름 | 서명 결과를 16진수 문자열로 바꾼 뒤 Base64로 인코딩하지 않았는지 (PHP `hash_hmac`의 네 번째 인자 `true`) |
| ↳ Android에서만 실패 | `android.util.Base64`에 `NO_WRAP`을 지정했는지 |
| ↳ 간헐적으로 실패 | hmac을 URL 인코딩했는지 (`+`가 공백으로 바뀌는 경우) |
| ↳ 특정 거래만 실패 | data의 값과 hmac 원문의 값이 같은지 (금액 `1,000` vs `1000`, 앞뒤 공백 등) |
| ↳ nonce 적용 후 전부 실패 | hmac 원문에서 certkey를 뺐는지, certkey를 키로 사용했는지 |

## 9. 적용 전 확인 목록

- [ ] 사용하는 URL(간편결제, 간편취소, 일반결제, 거래내역)을 모두 수정했습니다.
- [ ] 검증용 예시로 `6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=`가 나오는 것을 확인했습니다.
- [ ] nonce를 요청마다, 재시도할 때도 새로 만듭니다.
- [ ] timestamp를 한국 시간으로 만듭니다.
- [ ] data와 hmac 원문에 같은 nonce·timestamp를 사용합니다.
- [ ] hmac을 URL 인코딩해서 넣습니다.
- [ ] 페이나우비즈 앱을 신규 버전으로 업데이트했습니다.

## 문의

- 이메일: techsupport@tosspayments.com
