# hashdata3 검증

노티가 토스페이먼츠에서 보낸 것인지, 전송 중에 값이 바뀌지 않았는지 확인하는 검증값입니다.
노티 수신 페이지는 `hashdata3`를 직접 계산해 수신한 값과 같은 노티만 처리해야 합니다.

| 항목 | 값 |
|---|---|
| 이름 | `hashdata3` |
| 위치 | 노티 파라미터의 맨 끝 (`…&hashdata3=<값>`) |
| 알고리즘 | HMAC-SHA256 (RFC 2104) |
| 키 | mertkey (UTF-8) |
| 원문 | 아래 [원문](#source) 표의 필드 값을 구분자 없이 순서대로 이어 붙인 문자열 (UTF-8) |
| 값 | HMAC-SHA256 결과를 **소문자 16진수**로 쓴 64자 |

mertkey는 [페이나우비즈 상점관리자](https://paynowbiz.tosspayments.com/pnbmert/salesadmin)에서 확인할 수 있습니다. mertkey는 비밀값이므로 소스 저장소나 로그에 남기지 마세요.

<a id="source"></a>

## 원문

| 노티 | 원문 |
|---|---|
| 승인 | `transaction` + `mid` + `oid` + `paydate` + `respcode` + `amount` |
| 취소, 예약취소 | `transaction` + `mid` + `oid` + `paytype` + `respcode` |
| 부분취소 | `transaction` + `mid` + `oid` + `paytype` + `respcode` + `partical_amount` |

- 승인과 취소는 `cancelDate` 유무로 구분합니다. 부분취소는 `partical_amount`가 있는 취소 노티입니다.
- 원문에는 URL 디코딩한 필드 값을 그대로 사용합니다. 대부분의 서버 프레임워크는 파라미터를 읽을 때 자동으로 디코딩합니다.
- mertkey는 원문에 넣지 않고 HMAC 키로만 사용합니다. 기존 `hashdata2`와 다른 점입니다.

## 검증 순서

1. 수신한 노티에서 원문 필드 값을 꺼내 순서대로 이어 붙입니다.
2. mertkey를 키로 HMAC-SHA256을 계산해 소문자 16진수로 바꿉니다.
3. 계산한 값과 수신한 `hashdata3`가 같은 노티만 처리합니다. 비교에는 가능하면 상수 시간 비교 함수를 사용하세요. (PHP `hash_equals`, Java `MessageDigest.isEqual`)

검증과 함께 아래 값도 확인하면 더 안전합니다.

- `mid`가 가맹점의 상점아이디와 같은지
- `amount`(부분취소는 `partical_amount`)가 가맹점이 알고 있는 주문 금액과 맞는지

## 계산 예

구현한 코드에 아래 값을 넣어 결과를 비교하세요. 아래 mertkey는 예시용 값입니다.

| 항목 | 값 |
|---|---|
| mertkey | `test_mertkey_0123456789abcdef` |
| transaction | `tpnb2027031514053012345` |
| mid | `testmid` |
| oid | `ORDER-20270315-0001` |
| paydate | `20270315140530` |
| paytype | `SC0010` |
| respcode | `0000` |
| amount | `1004` |
| partical_amount | `500` |

| 노티 | 원문 | hashdata3 |
|---|---|---|
| 승인 | `tpnb2027031514053012345testmidORDER-20270315-00012027031514053000001004` | `171fd7e5c7c935f5855ec9366e5c3923027e23672528bbbd421b0d05c302f241` |
| 취소 | `tpnb2027031514053012345testmidORDER-20270315-0001SC00100000` | `82a6836fd025f0b7757b2da5bc7ec0087c5986cc4804625dd86e79c4e3f42eeb` |
| 부분취소 | `tpnb2027031514053012345testmidORDER-20270315-0001SC00100000500` | `f8ce4b6d071062a3e0fbb9c5b8e02d8be10c7b451c1ec9ff8d1475cd735e0fae` |

## 언어별 계산 코드

`source`는 원문, `mertkey`는 가맹점의 mertkey입니다.

```php
// PHP 5.6 이상
$hashdata3 = hash_hmac("sha256", $source, $mertkey);    // 소문자 16진수
$isValid = hash_equals($hashdata3, $_POST["hashdata3"]);
```

```java
// Java (JSP)
Mac mac = Mac.getInstance("HmacSHA256");
mac.init(new SecretKeySpec(mertkey.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
StringBuilder hashdata3 = new StringBuilder();
for (byte b : mac.doFinal(source.getBytes(StandardCharsets.UTF_8))) {
    hashdata3.append(String.format("%02x", b));
}
boolean isValid = MessageDigest.isEqual(hashdata3.toString().getBytes(StandardCharsets.UTF_8),
                                        request.getParameter("hashdata3").getBytes(StandardCharsets.UTF_8));
```

```csharp
// C# (ASP.NET, .NET Framework 2.0 이상)
HMACSHA256 hmac = new HMACSHA256(Encoding.UTF8.GetBytes(mertkey));
StringBuilder hashdata3 = new StringBuilder();
foreach (byte b in hmac.ComputeHash(Encoding.UTF8.GetBytes(source))) {
    hashdata3.Append(b.ToString("x2"));
}
bool isValid = string.Equals(hashdata3.ToString(), Request.Form["hashdata3"], StringComparison.Ordinal);
```

```vb
' Classic ASP (VBScript, .NET Framework 3.5 기능 필요)
Set utf8 = Server.CreateObject("System.Text.UTF8Encoding")
Set hmac = Server.CreateObject("System.Security.Cryptography.HMACSHA256")
hmac.Key = utf8.GetBytes_4(mertkey)

Set hexNode = Server.CreateObject("MSXML2.DOMDocument").createElement("hex")
hexNode.dataType = "bin.hex"
hexNode.nodeTypedValue = hmac.ComputeHash_2(utf8.GetBytes_4(source))
hashdata3 = hexNode.Text                                ' 소문자 16진수

isValid = (StrComp(hashdata3, Request.Form("hashdata3"), vbBinaryCompare) = 0)
```

```javascript
// Node.js
const hashdata3 = crypto.createHmac("sha256", mertkey).update(source, "utf8").digest("hex");
```

```python
# Python
hashdata3 = hmac.new(mertkey.encode("utf-8"), source.encode("utf-8"), hashlib.sha256).hexdigest()
```

## 기존 hashdata, hashdata2에서 전환하기

`hashdata`, `hashdata2`(MD5)는 기존 필드로 당분간 함께 전송됩니다. 종료 일정은 공지를 따릅니다.

- 전환 기간에는 `hashdata3`가 있으면 `hashdata3`로, 없으면 `hashdata2`로 검증하도록 구현할 수 있습니다. [노티 수신 샘플](samples.md)이 이 방식입니다.
- 기존 필드 종료 후에는 `hashdata2`로 검증하는 부분을 삭제하고, `hashdata3`가 없는 노티는 처리하지 마세요.

| 구분 | hashdata2 (기존) | hashdata3 |
|---|---|---|
| 알고리즘 | MD5 | HMAC-SHA256 |
| mertkey | 원문 끝에 붙임 | HMAC 키로 사용 |
| 부분취소 | 취소와 같은 원문 | 원문 끝에 `partical_amount` 추가 |
| 결과 형식 | 소문자 16진수 32자 | 소문자 16진수 64자 |
