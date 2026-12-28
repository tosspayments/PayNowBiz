<?php
/*
 * 페이나우비즈 앱투앱(웹투앱) - 공통 설정과 함수
 *
 *  - data : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화 (앱투앱·웹투앱 data 암호화 규격 v1.0)
 *  - hmac : HMAC-SHA256(키: certkey), 원문 끝에 nonce + timestamp (HMAC·nonce·timestamp 규격)
 *  - 암호화키(apikey)는 쓰지 않습니다.
 *  - certkey는 비밀값입니다. 호출 URL은 이 파일처럼 가맹점 서버에서 만들고,
 *    화면(HTML)이나 앱 소스에는 완성된 URL만 전달하세요.
 *  - PHP 7.1 이상, openssl 확장이 필요합니다. 추가 라이브러리는 필요 없습니다.
 */

ini_set("display_errors", "Off");

// ------------------------------------------------------------------ 상점 설정
define("PAYNOWBIZ_MERTID",  "");        // 상점 ID
define("PAYNOWBIZ_CERTKEY", "");        // 가맹점 인증키

// ------------------------------------------------------------------ 토스페이먼츠 공개키
// 공개키 SHA-256 지문: 8bea2324132f4ce317bfa26e5f759cd85173ae8d3ea62d9b41b15dd0135431f1
define("PAYNOWBIZ_KID", "pnb-a2a-live-202612");
define("PAYNOWBIZ_PUBLIC_KEY", "-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyGb3vDYHLrugI13nqj/J
LosHUlURzFaf3UV0fXruKnEA0esOFlE436cF6e/7y9AIlD6chbYMNs7UubRkSfh1
jdJMo6j8zv98QRcQ7o9EuHUwiFpFXiwWdVb3T/+29XhdPMrurde1AmXurXiJvdgY
IdXWIUXVVf/SNGWuIMB0NOlXqtZY2D9WpBGg71lW31awBFIMWd7x251Zms6WepxR
1ziyN7tmSYdYmWES242wELojS4s4KI2jg8DiVWwDx+RKIhN00fRWAMOmlp30IjBR
2SlHpY/1KxuFby2ymO9acw6cw9NcERDNFWm4piDeC82GMftZ06z2zJeYF4Ad7vih
hQIDAQAB
-----END PUBLIC KEY-----");


// ------------------------------------------------------------------ hmac, nonce, timestamp

// HMAC-SHA256(키: certkey) 결과 바이트를 Base64로 인코딩합니다.
// (16진수 문자열로 바꾼 뒤 Base64로 인코딩하면 값이 달라집니다)
function paynowbiz_hmac($message) {
	return base64_encode(hash_hmac("sha256", $message, PAYNOWBIZ_CERTKEY, true));
}

// 앱을 호출할 때마다(재시도 포함) 새로 만드는 값. 영문·숫자 32자
function paynowbiz_nonce() {
	return bin2hex(random_bytes(16));
}

// 앱을 호출하는 시점의 한국 시각 yyyyMMddHHmmss
function paynowbiz_timestamp() {
	$now = new DateTime("now", new DateTimeZone("Asia/Seoul"));
	return $now->format("YmdHis");
}


// ------------------------------------------------------------------ 호출 URL 만들기
// $in : 요청 화면에서 받은 값 (method, auth, type, reqtype와 기능별 항목)
function paynowbiz_app_url($in) {
	$method  = isset($in["method"]) ? $in["method"] : "normal";
	$reqtype = (isset($in["reqtype"]) && $in["reqtype"] == "JSON") ? "JSON" : "PARAM";
	$v = function ($name) use ($in) { return isset($in[$name]) ? $in[$name] : ""; };

	// nonce, timestamp는 요청마다 새로 만들고, data와 hmac 원문에 같은 값을 씁니다.
	$nonce = paynowbiz_nonce();
	$timestamp = paynowbiz_timestamp();

	if ($method == "simple") {                 // 간편결제
		$path = "paymentSimple";
		$names = array("version", "certkey", "subid", "name", "phone", "autoreg", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5");
		$hmacSource = PAYNOWBIZ_MERTID . $v("subid") . $v("amount") . $v("oid");     // 원문: mertid + subid + amount + oid + nonce + timestamp
	} else if ($method == "cancel") {          // 간편취소
		$path = "paymentCancel";
		$names = array("version", "certkey", "subid", "oid", "paynowbiz_oid", "tid", "callbackurl");
		$hmacSource = PAYNOWBIZ_MERTID . $v("subid") . $v("tid") . $v("oid");     // 원문: mertid + subid + tid + oid + nonce + timestamp
	} else if ($method == "transaction") {     // 거래내역
		$path = "transaction";
		$names = array("version", "certkey", "subid", "callbackurl");
		$hmacSource = $v("subid");     // 원문: subid + nonce + timestamp
	} else {                                   // 일반결제
		$path = "payment";
		$names = array("version", "certkey", "subid", "name", "phone", "autoreg", "displaytype", "cashpay", "divisionpayskip", "memberskip", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5");
		$hmacSource = $v("subid");     // 원문: subid + nonce + timestamp
	}

	// data 평문 : 기능별 항목 + nonce + timestamp
	$fields = array();
	foreach ($names as $name) {
		if ($name == "version") {
			$fields[$name] = "1.0";
		} else if ($name == "certkey") {
			$fields[$name] = PAYNOWBIZ_CERTKEY;
		} else {
			$fields[$name] = $v($name);
		}
	}
	$fields["nonce"] = $nonce;
	$fields["timestamp"] = $timestamp;

	if ($reqtype == "JSON") {
		$plain = json_encode($fields, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
	} else {
		// PARAM : key=value를 &로 이어 붙입니다. (값에 & 또는 =가 들어가면 안 됩니다)
		$pairs = array();
		foreach ($fields as $name => $value) {
			$pairs[] = $name . "=" . $value;
		}
		$plain = implode("&", $pairs);
	}

	$data = paynowbiz_encrypt_data($plain);
	$hmac = paynowbiz_hmac($hmacSource . $nonce . $timestamp);

	// 앱 호출 URL (인증 앱 paynowauth, 미인증 앱 paynow)
	$scheme = ($v("auth") == "unauth") ? "paynow" : "paynowauth";
	$query = "mertid=" . rawurlencode(PAYNOWBIZ_MERTID) . "&type=" . rawurlencode($v("type")) . "&reqtype=" . $reqtype;
	if ($path == "payment") {
		$query .= "&amount_modify=" . rawurlencode($v("amount_modify"));
	}
	if ($path == "payment" || $path == "paymentSimple") {
		$query .= "&partnercd=" . rawurlencode($v("partnercd")) . "&partnernm=" . rawurlencode($v("partnernm"))
			. "&partner_search_type=" . rawurlencode($v("partner_search_type"));
	}
	$query .= "&data=" . $data . "&hmac=" . rawurlencode($hmac);     // data(JWE)는 URL 인코딩이 필요 없는 문자만 씁니다.

	return $scheme . "://paynowbiz.tosspayments.com/" . $path . "?" . $query;
}


// ------------------------------------------------------------------ data 암호화 (JWE)

function paynowbiz_b64url($bin) {
	return rtrim(strtr(base64_encode($bin), "+/", "-_"), "=");
}

// MGF1(SHA-256) - RFC 8017 B.2.1
function paynowbiz_mgf1_sha256($seed, $len) {
	$t = "";
	for ($c = 0; strlen($t) < $len; $c++) {
		$t .= hash("sha256", $seed . pack("N", $c), true);
	}
	return substr($t, 0, $len);
}

// RSA-OAEP-256 (OAEP 해시 SHA-256, MGF1 SHA-256)
// openssl_public_encrypt()의 OAEP는 SHA-1만 지원하므로,
// RFC 8017 7.1.1 EME-OAEP 인코딩을 직접 한 뒤 패딩 없는 RSA로 암호화합니다.
function paynowbiz_rsa_oaep256_encrypt($data, $pem) {
	$pub = openssl_pkey_get_public($pem);
	if ($pub === false) {
		throw new Exception("invalid public key");
	}
	$details = openssl_pkey_get_details($pub);
	$k = intval($details["bits"] / 8);      // 2048비트 → 256바이트
	$hLen = 32;
	$mLen = strlen($data);
	if ($mLen > $k - 2 * $hLen - 2) {
		throw new Exception("message too long");
	}
	$lHash = hash("sha256", "", true);
	$db = $lHash . str_repeat("\x00", $k - $mLen - 2 * $hLen - 2) . "\x01" . $data;
	$seed = random_bytes($hLen);
	$maskedDb = $db ^ paynowbiz_mgf1_sha256($seed, $k - $hLen - 1);
	$maskedSeed = $seed ^ paynowbiz_mgf1_sha256($maskedDb, $hLen);
	$em = "\x00" . $maskedSeed . $maskedDb;

	$out = "";
	if (!openssl_public_encrypt($em, $out, $pub, OPENSSL_NO_PADDING)) {
		throw new Exception("rsa encrypt failed");
	}
	return $out;
}

// 요청 평문(JSON) → JWE Compact 문자열
function paynowbiz_encrypt_data($plain) {
	// 1. 헤더 (alg, enc, kid 세 항목만)
	$h = paynowbiz_b64url('{"alg":"RSA-OAEP-256","enc":"A256GCM","kid":"' . PAYNOWBIZ_KID . '"}');

	// 2. 요청마다 새 콘텐츠 키(32바이트)와 IV(12바이트)
	$cek = random_bytes(32);
	$iv  = random_bytes(12);

	// 3. 콘텐츠 키를 공개키로 RSA-OAEP-256 암호화
	$ek = paynowbiz_rsa_oaep256_encrypt($cek, PAYNOWBIZ_PUBLIC_KEY);

	// 4. 평문을 AES-256-GCM 암호화 (AAD = 헤더 문자열의 ASCII 바이트)
	$tag = "";
	$ct = openssl_encrypt($plain, "aes-256-gcm", $cek, OPENSSL_RAW_DATA, $iv, $tag, $h, 16);
	if ($ct === false) {
		throw new Exception("aes-gcm encrypt failed");
	}

	// 5. 다섯 구간을 점(.)으로 연결
	return $h . "." . paynowbiz_b64url($ek) . "." . paynowbiz_b64url($iv) . "." . paynowbiz_b64url($ct) . "." . paynowbiz_b64url($tag);
}
