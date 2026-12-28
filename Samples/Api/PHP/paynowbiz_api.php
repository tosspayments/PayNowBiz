<?php
/*
 * 페이나우비즈 가맹점 API V2 - 공통 설정과 함수
 *
 *  - 요청 data는 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화합니다.
 *  - V1의 암호화키(apikey)는 쓰지 않습니다.
 *  - V2 경로는 paynowbiz-api.tosspayments.com 에만 있습니다.
 *  - PHP 7.1 이상, openssl·curl 확장이 필요합니다. 추가 라이브러리는 필요 없습니다.
 */

ini_set("display_errors", "Off");

// ------------------------------------------------------------------ 상점 설정
// certkey는 비밀값입니다. 서버 파일에만 두고 화면(HTML)이나 앱 소스에 넣지 마세요.
define("PAYNOWBIZ_MERTID",  "");        // 상점 ID
define("PAYNOWBIZ_CERTKEY", "");        // 가맹점 인증키

define("PAYNOWBIZ_API_URL", "https://paynowbiz-api.tosspayments.com/2/v2/");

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


// ------------------------------------------------------------------ reqid
// yyyyMMddHHmmssSSS 17자리, 한국 시각
function paynowbiz_reqid() {
	$now = new DateTime("now", new DateTimeZone("Asia/Seoul"));
	return $now->format("YmdHis") . substr($now->format("u"), 0, 3);
}

// ------------------------------------------------------------------ API 호출
// $function : branch, member, customer, goods, payments, settlements, cancel, cancelShopOid, partCancel
// $json     : 요청 평문(JSON)
function paynowbiz_api($function, $json) {
	$url  = PAYNOWBIZ_API_URL . PAYNOWBIZ_MERTID . "/" . $function;
	$data = "data=" . urlencode(paynowbiz_encrypt_data($json));

	$curl = curl_init();
	curl_setopt_array($curl, array(
		CURLOPT_URL            => $url,
		CURLOPT_RETURNTRANSFER => true,
		CURLOPT_TIMEOUT        => 30,
		CURLOPT_POST           => true,
		CURLOPT_POSTFIELDS     => $data,
		CURLOPT_HTTPHEADER     => array("Content-Type: application/x-www-form-urlencoded")
	));
	$response = curl_exec($curl);
	$err = curl_error($curl);
	curl_close($curl);

	if ($response === false) {
		return "cURL Error : " . $err;
	}
	return $response;     // JSON. 결과는 result.status로 판단합니다.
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
