/*
 * 페이나우비즈 앱투앱(웹투앱) - 공통 설정과 함수 (Node.js)
 *
 *  - data : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화 (앱투앱·웹투앱 data 암호화 규격 v1.0)
 *  - hmac : HMAC-SHA256(키: certkey), 원문 끝에 nonce + timestamp (HMAC·nonce·timestamp 규격)
 *  - 암호화키(apikey)는 쓰지 않습니다.
 *  - certkey는 비밀값입니다. 호출 URL은 이 파일처럼 가맹점 서버에서 만들고,
 *    화면(HTML)이나 앱 소스에는 완성된 URL만 전달하세요.
 *  - Node.js 16 이상. 추가 패키지는 필요 없습니다. (node:crypto)
 */
"use strict";
const crypto = require("crypto");

// ------------------------------------------------------------------ 상점 설정
const MERTID  = "";        // 상점 ID
const CERTKEY = "";        // 가맹점 인증키

// ------------------------------------------------------------------ 토스페이먼츠 공개키
// 공개키 SHA-256 지문: 8bea2324132f4ce317bfa26e5f759cd85173ae8d3ea62d9b41b15dd0135431f1
const KID = "pnb-a2a-live-202612";
const PUBLIC_KEY = `-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyGb3vDYHLrugI13nqj/J
LosHUlURzFaf3UV0fXruKnEA0esOFlE436cF6e/7y9AIlD6chbYMNs7UubRkSfh1
jdJMo6j8zv98QRcQ7o9EuHUwiFpFXiwWdVb3T/+29XhdPMrurde1AmXurXiJvdgY
IdXWIUXVVf/SNGWuIMB0NOlXqtZY2D9WpBGg71lW31awBFIMWd7x251Zms6WepxR
1ziyN7tmSYdYmWES242wELojS4s4KI2jg8DiVWwDx+RKIhN00fRWAMOmlp30IjBR
2SlHpY/1KxuFby2ymO9acw6cw9NcERDNFWm4piDeC82GMftZ06z2zJeYF4Ad7vih
hQIDAQAB
-----END PUBLIC KEY-----`;


// ------------------------------------------------------------------ hmac, nonce, timestamp

// HMAC-SHA256(키: certkey) 결과 바이트를 Base64로 인코딩합니다.
function hmac(message) {
  return crypto.createHmac("sha256", Buffer.from(CERTKEY, "utf8")).update(message, "utf8").digest("base64");
}

// 앱을 호출할 때마다(재시도 포함) 새로 만드는 값. 영문·숫자 32자 (하이픈을 뺀 UUID)
function nonce() {
  return crypto.randomUUID().replace(/-/g, "");
}

// 앱을 호출하는 시점의 한국 시각 yyyyMMddHHmmss (UTC+9)
function timestamp() {
  return new Date(Date.now() + 9 * 3600000).toISOString().replace(/[-T:]/g, "").slice(0, 14);
}


// ------------------------------------------------------------------ 호출 URL 만들기
// input : 요청 화면에서 받은 값 (method, auth, type, reqtype와 기능별 항목)
function buildAppUrl(input) {
  const v = (name) => (input[name] === undefined || input[name] === null ? "" : String(input[name]));
  const method = v("method");
  const reqtype = v("reqtype") === "JSON" ? "JSON" : "PARAM";

  // nonce, timestamp는 요청마다 새로 만들고, data와 hmac 원문에 같은 값을 씁니다.
  const n = nonce();
  const ts = timestamp();

  let path, names, hmacSource;
  if (method === "simple") {            // 간편결제
    path = "paymentSimple";
    names = ["version", "certkey", "subid", "name", "phone", "autoreg", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"];
    hmacSource = MERTID + v("subid") + v("amount") + v("oid");     // 원문: mertid + subid + amount + oid + nonce + timestamp
  } else if (method === "cancel") {     // 간편취소
    path = "paymentCancel";
    names = ["version", "certkey", "subid", "oid", "paynowbiz_oid", "tid", "callbackurl"];
    hmacSource = MERTID + v("subid") + v("tid") + v("oid");     // 원문: mertid + subid + tid + oid + nonce + timestamp
  } else if (method === "transaction") { // 거래내역
    path = "transaction";
    names = ["version", "certkey", "subid", "callbackurl"];
    hmacSource = v("subid");     // 원문: subid + nonce + timestamp
  } else {                              // 일반결제
    path = "payment";
    names = ["version", "certkey", "subid", "name", "phone", "autoreg", "displaytype", "cashpay", "divisionpayskip", "memberskip", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"];
    hmacSource = v("subid");     // 원문: subid + nonce + timestamp
  }

  // data 평문 : 기능별 항목 + nonce + timestamp (순서 유지)
  const fields = [];
  for (const name of names) {
    fields.push([name, name === "version" ? "1.0" : name === "certkey" ? CERTKEY : v(name)]);
  }
  fields.push(["nonce", n], ["timestamp", ts]);

  let plain;
  if (reqtype === "JSON") {
    plain = JSON.stringify(Object.fromEntries(fields));
  } else {
    // PARAM : key=value를 &로 이어 붙입니다. (값에 & 또는 =가 들어가면 안 됩니다)
    plain = fields.map(([k, val]) => k + "=" + val).join("&");
  }

  const data = encryptData(plain);
  const mac = hmac(hmacSource + n + ts);

  // 앱 호출 URL (인증 앱 paynowauth, 미인증 앱 paynow)
  const scheme = v("auth") === "unauth" ? "paynow" : "paynowauth";
  let query = "mertid=" + encodeURIComponent(MERTID) + "&type=" + encodeURIComponent(v("type")) + "&reqtype=" + reqtype;
  if (path === "payment") {
    query += "&amount_modify=" + encodeURIComponent(v("amount_modify"));
  }
  if (path === "payment" || path === "paymentSimple") {
    query += "&partnercd=" + encodeURIComponent(v("partnercd")) + "&partnernm=" + encodeURIComponent(v("partnernm"))
      + "&partner_search_type=" + encodeURIComponent(v("partner_search_type"));
  }
  query += "&data=" + data + "&hmac=" + encodeURIComponent(mac);   // data(JWE)는 URL 인코딩이 필요 없는 문자만 씁니다.

  return scheme + "://paynowbiz.tosspayments.com/" + path + "?" + query;
}


// ------------------------------------------------------------------ data 암호화 (JWE)

// 요청 평문 → JWE Compact 문자열
function encryptData(plain) {
  // 1. 헤더 (alg, enc, kid 세 항목만)
  const h = Buffer.from(JSON.stringify({ alg: "RSA-OAEP-256", enc: "A256GCM", kid: KID }), "utf8").toString("base64url");

  // 2. 요청마다 새 콘텐츠 키(32바이트)와 IV(12바이트)
  const cek = crypto.randomBytes(32);
  const iv = crypto.randomBytes(12);

  // 3. 콘텐츠 키를 공개키로 RSA-OAEP-256 암호화 (OAEP 해시·MGF1 해시 모두 SHA-256)
  const ek = crypto.publicEncrypt({ key: PUBLIC_KEY, padding: crypto.constants.RSA_PKCS1_OAEP_PADDING, oaepHash: "sha256" }, cek);

  // 4. 평문을 AES-256-GCM 암호화 (AAD = 헤더 문자열의 ASCII 바이트)
  const cipher = crypto.createCipheriv("aes-256-gcm", cek, iv);
  cipher.setAAD(Buffer.from(h, "ascii"));
  const ct = Buffer.concat([cipher.update(plain, "utf8"), cipher.final()]);
  const tag = cipher.getAuthTag();

  // 5. 다섯 구간을 점(.)으로 연결
  return [h, ek.toString("base64url"), iv.toString("base64url"), ct.toString("base64url"), tag.toString("base64url")].join(".");
}

module.exports = { buildAppUrl, encryptData, hmac, nonce, timestamp };
