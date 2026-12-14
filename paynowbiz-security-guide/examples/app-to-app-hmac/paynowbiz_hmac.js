// Node.js
const crypto = require("crypto");

// HMAC-SHA256(key=certkey) 결과 바이트를 Base64로 인코딩합니다.
function paynowbizHmac(certkey, message) {
  return crypto.createHmac("sha256", Buffer.from(certkey, "utf8"))
    .update(Buffer.from(message, "utf8"))
    .digest("base64");
}

// 요청마다 새로 만듭니다. 하이픈을 뺀 UUID(32자)
function paynowbizNonce() {
  return crypto.randomUUID().replace(/-/g, "");
}

// 한국 시간 yyyyMMddHHmmss (서버 시간대와 관계없이 UTC+9로 계산)
function paynowbizTimestamp() {
  const kst = new Date(Date.now() + 9 * 60 * 60 * 1000);
  return kst.toISOString().replace(/[-:T]/g, "").slice(0, 14);
}

// 연동 가이드의 검증용 예시(간편결제)
console.log(paynowbizHmac("TESTCERTKEY12345",
  "testmert" + "ABC001" + "1000" + "ORDER0001"
  + "0f8fad5bd9cb469fa16570867728950e" + "20261210143000"));
// 6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=
console.log(paynowbizNonce(), paynowbizTimestamp());

module.exports = { paynowbizHmac, paynowbizNonce, paynowbizTimestamp };
