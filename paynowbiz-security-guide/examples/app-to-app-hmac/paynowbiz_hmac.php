<?php
// HMAC-SHA256(key=certkey) 결과 바이트를 Base64로 인코딩합니다.
// hash_hmac()의 네 번째 인자(true)가 없으면 16진수 문자열이 반환되어 값이 달라집니다.
function paynowbiz_hmac($certkey, $message) {
    return base64_encode(hash_hmac('sha256', $message, $certkey, true));
}

// 요청마다 새로 만듭니다. 32자 영문·숫자 (PHP 7 이상: random_bytes)
function paynowbiz_nonce() {
    return bin2hex(random_bytes(16));
}

// 한국 시간 yyyyMMddHHmmss (서버 시간대 설정과 관계없이 Asia/Seoul 기준)
function paynowbiz_timestamp() {
    $now = new DateTime('now', new DateTimeZone('Asia/Seoul'));
    return $now->format('YmdHis');
}

// 연동 가이드의 검증용 예시(간편결제)
echo paynowbiz_hmac('TESTCERTKEY12345',
    'testmert' . 'ABC001' . '1000' . 'ORDER0001'
    . '0f8fad5bd9cb469fa16570867728950e' . '20261210143000'), "\n";
// 6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=
echo paynowbiz_nonce(), ' ', paynowbiz_timestamp(), "\n";
