<%
'
' 페이나우비즈 앱투앱(웹투앱) - 공통 설정과 함수 (Classic ASP)
'
'  - data : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화 (앱투앱·웹투앱 data 암호화 규격 v1.0)
'  - hmac : HMAC-SHA256(키: certkey), 원문 끝에 nonce + timestamp (HMAC·nonce·timestamp 규격)
'  - 암호화키(apikey)는 쓰지 않습니다.
'  - certkey는 비밀값입니다. 호출 URL은 가맹점 서버에서 만들고, 화면이나 앱에는 완성된 URL만 전달하세요.
'  - URL 만들기와 암호화는 아래 JScript 블록에서 합니다. (PNB_AppUrl)
'  - 필요 환경 : IIS, .NET Framework 3.5 기능(SHA-256·HMAC·AES COM 개체)
'  - 이 파일은 UTF-8로 저장되어 있습니다. 이 파일을 include하는 페이지는 CodePage="65001"이어야 합니다.
'  - Option Explicit은 스크립트의 첫 문장이어야 하므로 이 파일에 둡니다. 페이지의 변수는 Dim으로 선언하세요.
'
Option Explicit

' ------------------------------------------------------------------ 상점 설정
Const PAYNOWBIZ_MERTID  = ""        ' 상점 ID
Const PAYNOWBIZ_CERTKEY = ""        ' 가맹점 인증키
%><script language="JScript" runat="server">
/*
 * 요청 평문(JSON) → JWE Compact 문자열 (RSA-OAEP-256 + A256GCM)
 *
 * Classic ASP(VBScript)에는 RSA-OAEP(SHA-256)와 AES-GCM이 없어서 JScript로 직접 구현했습니다.
 *  - SHA-256, AES 블록 암호화, 난수 : .NET Framework COM 개체 (서버에 .NET Framework 3.5 기능 필요)
 *  - RSA 모듈러 거듭제곱 : 몽고메리 곱셈 (RFC 8017 OAEP 인코딩 후 계산)
 *  - GCM : AES-ECB로 CTR 키스트림을 만들고 GHASH를 직접 계산 (NIST SP 800-38D)
 * VBScript에서 PNB_AppUrl(입력값, 상점ID, certkey)을 호출합니다.
 */

// ------------------------------------------------------------------ 토스페이먼츠 공개키
// 공개키 SHA-256 지문: 8bea2324132f4ce317bfa26e5f759cd85173ae8d3ea62d9b41b15dd0135431f1
function pnbKid() {
	return "pnb-a2a-live-202612";
}
function pnbPublicKey() {
	return "-----BEGIN PUBLIC KEY-----\n"
		+ "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyGb3vDYHLrugI13nqj/J\n"
		+ "LosHUlURzFaf3UV0fXruKnEA0esOFlE436cF6e/7y9AIlD6chbYMNs7UubRkSfh1\n"
		+ "jdJMo6j8zv98QRcQ7o9EuHUwiFpFXiwWdVb3T/+29XhdPMrurde1AmXurXiJvdgY\n"
		+ "IdXWIUXVVf/SNGWuIMB0NOlXqtZY2D9WpBGg71lW31awBFIMWd7x251Zms6WepxR\n"
		+ "1ziyN7tmSYdYmWES242wELojS4s4KI2jg8DiVWwDx+RKIhN00fRWAMOmlp30IjBR\n"
		+ "2SlHpY/1KxuFby2ymO9acw6cw9NcERDNFWm4piDeC82GMftZ06z2zJeYF4Ad7vih\n"
		+ "hQIDAQAB\n"
		+ "-----END PUBLIC KEY-----";
}

// ------------------------------------------------------------------ JWE
function PNB_EncryptData(plain) {
	// 1. 헤더 (alg, enc, kid 세 항목만)
	var h = pnbHexToB64url(pnbUtf8Hex('{"alg":"RSA-OAEP-256","enc":"A256GCM","kid":"' + pnbKid() + '"}'));

	// 2. 요청마다 새 콘텐츠 키(32바이트)와 IV(12바이트)
	var cek = pnbRandomHex(32);
	var iv = pnbRandomHex(16).substr(0, 24);

	// 3. 콘텐츠 키를 공개키로 RSA-OAEP-256 암호화
	var ek = pnbRsaOaep256(cek, pnbPublicKey());

	// 4. 평문을 AES-256-GCM 암호화 (AAD = 헤더 문자열의 ASCII 바이트)
	var aadHex = pnbAsciiHex(h);
	var gcm = pnbAesGcm(cek, iv, pnbUtf8Hex(plain), aadHex);

	// 5. 다섯 구간을 점(.)으로 연결
	return h + "." + pnbHexToB64url(ek) + "." + pnbHexToB64url(iv) + "." + pnbHexToB64url(gcm.ct) + "." + pnbHexToB64url(gcm.tag);
}

// ------------------------------------------------------------------ COM 도우미 (바이트는 16진수 문자열로 주고받습니다)
function pnbHexToBytes(hex) {
	var e = new ActiveXObject("MSXML2.DOMDocument").createElement("b");
	e.dataType = "bin.hex";
	e.text = hex;
	return e.nodeTypedValue;
}
function pnbBytesToHex(bytes) {
	var e = new ActiveXObject("MSXML2.DOMDocument").createElement("b");
	e.dataType = "bin.hex";
	e.nodeTypedValue = bytes;
	return e.text.toLowerCase();
}
function pnbHexToB64url(hex) {
	if (hex.length == 0) return "";
	var e = new ActiveXObject("MSXML2.DOMDocument").createElement("b");
	e.dataType = "bin.base64";
	e.nodeTypedValue = pnbHexToBytes(hex);
	return e.text.replace(/[\r\n]/g, "").replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
function pnbB64ToHex(b64) {
	var e = new ActiveXObject("MSXML2.DOMDocument").createElement("b");
	e.dataType = "bin.base64";
	e.text = b64;
	return pnbBytesToHex(e.nodeTypedValue);
}
function pnbUtf8Hex(str) {
	if (str.length == 0) return "";
	return pnbBytesToHex(new ActiveXObject("System.Text.UTF8Encoding").GetBytes_4(str));
}
function pnbSha256Hex(hex) {
	return pnbBytesToHex(new ActiveXObject("System.Security.Cryptography.SHA256Managed").ComputeHash_2(pnbHexToBytes(hex)));
}
function pnbRandomHex(len) {     // len <= 32
	var r = new ActiveXObject("System.Security.Cryptography.RijndaelManaged");
	r.KeySize = 256;
	r.GenerateKey();
	return pnbBytesToHex(r.Key).substr(0, len * 2);
}
function pnbAesEcbHex(keyHex, dataHex) {     // dataHex는 16바이트 단위
	var r = new ActiveXObject("System.Security.Cryptography.RijndaelManaged");
	r.KeySize = 256;
	r.BlockSize = 128;
	r.Mode = 2;          // CipherMode.ECB
	r.Padding = 1;       // PaddingMode.None
	var enc = r.CreateEncryptor_2(pnbHexToBytes(keyHex), pnbHexToBytes("00000000000000000000000000000000"));
	return pnbBytesToHex(enc.TransformFinalBlock(pnbHexToBytes(dataHex), 0, dataHex.length / 2));
}

// ------------------------------------------------------------------ 16진수 도우미
function pnbAsciiHex(str) {
	var out = [];
	for (var i = 0; i < str.length; i++) {
		var c = str.charCodeAt(i).toString(16);
		out.push(c.length < 2 ? "0" + c : c);
	}
	return out.join("");
}
function pnbXorHex(a, b) {     // 길이가 같은 두 16진수 문자열 XOR
	var out = [];
	for (var i = 0; i < a.length; i += 2) {
		var v = (parseInt(a.substr(i, 2), 16) ^ parseInt(b.substr(i, 2), 16)).toString(16);
		out.push(v.length < 2 ? "0" + v : v);
	}
	return out.join("");
}
function pnbRepeat(s, n) {
	var out = [];
	for (var i = 0; i < n; i++) out.push(s);
	return out.join("");
}
function pnbHex32(n) {
	var s = n.toString(16);
	while (s.length < 8) s = "0" + s;
	return s;
}

// ------------------------------------------------------------------ RSA-OAEP-256 (RFC 8017 7.1.1)
function pnbMgf1(seedHex, len) {
	var out = [];
	for (var c = 0; out.join("").length < len * 2; c++) {
		out.push(pnbSha256Hex(seedHex + pnbHex32(c)));
	}
	return out.join("").substr(0, len * 2);
}

function pnbRsaOaep256(msgHex, pem) {
	// 2048비트 SubjectPublicKeyInfo에서 modulus 추출 (지수 65537)
	var der = pnbB64ToHex(pem.replace(/-----[A-Z ]+-----/g, "").replace(/\s/g, ""));
	var prefix = "30820122300d06092a864886f70d01010105000382010f003082010a0282010100";
	if (der.length != 588 || der.substr(0, prefix.length) != prefix || der.substr(578) != "0203010001") {
		throw new Error("invalid public key");
	}
	var nHex = der.substr(prefix.length, 512);

	var k = 256, hLen = 32, mLen = msgHex.length / 2;
	var lHash = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855";   // SHA-256("")
	var db = lHash + pnbRepeat("00", k - mLen - 2 * hLen - 2) + "01" + msgHex;
	var seed = pnbRandomHex(hLen);
	var maskedDb = pnbXorHex(db, pnbMgf1(seed, k - hLen - 1));
	var maskedSeed = pnbXorHex(seed, pnbMgf1(maskedDb, hLen));
	var em = "00" + maskedSeed + maskedDb;

	return pnbModPow65537(em, nHex);
}

// ------------------------------------------------------------------ 몽고메리 거듭제곱 (24비트 limb, 86개 = 2064비트)
// 모든 계산은 2^53 미만 정수라 double로 정확합니다.
var PNB_W = 16777216, PNB_S = 86;

function pnbToLimbs(hex) {     // 큰 수(16진수) → little-endian limb 배열
	while (hex.length < PNB_S * 6) hex = "0" + hex;
	var a = [];
	for (var i = 0; i < PNB_S; i++) a.push(parseInt(hex.substr(hex.length - (i + 1) * 6, 6), 16));
	return a;
}
function pnbFromLimbs(a, bytes) {
	var out = [];
	for (var i = PNB_S - 1; i >= 0; i--) {
		var s = a[i].toString(16);
		while (s.length < 6) s = "0" + s;
		out.push(s);
	}
	var hex = out.join("");
	return hex.substr(hex.length - bytes * 2);
}
function pnbGeq(a, n) {
	for (var i = PNB_S - 1; i >= 0; i--) {
		if (a[i] != n[i]) return a[i] > n[i];
	}
	return true;
}
function pnbSub(a, n) {     // a - n (a >= n)
	var r = [], borrow = 0;
	for (var i = 0; i < PNB_S; i++) {
		var v = a[i] - n[i] - borrow;
		if (v < 0) { v += PNB_W; borrow = 1; } else { borrow = 0; }
		r.push(v);
	}
	return r;
}
function pnbDoubleMod(a, n) {     // 2a mod n (a < n)
	var r = [], carry = 0;
	for (var i = 0; i < PNB_S; i++) {
		var v = a[i] * 2 + carry;
		if (v >= PNB_W) { v -= PNB_W; carry = 1; } else { carry = 0; }
		r.push(v);
	}
	if (carry || pnbGeq(r, n)) r = pnbSub(r, n);
	return r;
}
function pnbMont(a, b, n, nInv) {     // a * b * R^-1 mod n (CIOS)
	// (s / PNB_W) | 0 : s < 2^50 이므로 몫이 2^31 미만이라 정수 나눗셈과 같습니다.
	var t = [], i, j, s, c, m, bi;
	for (i = 0; i < PNB_S + 2; i++) t[i] = 0;
	for (i = 0; i < PNB_S; i++) {
		bi = b[i];
		c = 0;
		for (j = 0; j < PNB_S; j++) {
			s = t[j] + a[j] * bi + c;
			c = (s / PNB_W) | 0;
			t[j] = s - c * PNB_W;
		}
		s = t[PNB_S] + c;
		c = (s / PNB_W) | 0;
		t[PNB_S] = s - c * PNB_W;
		t[PNB_S + 1] = c;

		s = t[0] * nInv;
		m = s - ((s / PNB_W) | 0) * PNB_W;
		s = t[0] + m * n[0];
		c = (s / PNB_W) | 0;
		for (j = 1; j < PNB_S; j++) {
			s = t[j] + m * n[j] + c;
			c = (s / PNB_W) | 0;
			t[j - 1] = s - c * PNB_W;
		}
		s = t[PNB_S] + c;
		c = (s / PNB_W) | 0;
		t[PNB_S - 1] = s - c * PNB_W;
		t[PNB_S] = t[PNB_S + 1] + c;
	}
	var r = t.slice(0, PNB_S);
	if (t[PNB_S] > 0 || pnbGeq(r, n)) r = pnbSub(r, n);
	return r;
}

function pnbModPow65537(emHex, nHex) {
	var n = pnbToLimbs(nHex), i;

	// nInv = -n^-1 mod 2^24 (뉴턴법)
	var inv = 1, s;
	for (i = 0; i < 5; i++) {
		s = n[0] * inv;
		s = s - Math.floor(s / PNB_W) * PNB_W;          // n0 * inv mod W
		s = (2 - s + PNB_W) % PNB_W;                    // 2 - n0 * inv mod W
		// inv * s mod W (곱이 2^48 미만)
		s = inv * s;
		inv = s - Math.floor(s / PNB_W) * PNB_W;
	}
	var nInv = (PNB_W - inv) % PNB_W;

	// R mod n = 2^2064 mod n : 2^2048 - n 에서 16번 두 배
	var one = [], zero = [];
	for (i = 0; i < PNB_S; i++) { one.push(i == 0 ? 1 : 0); zero.push(0); }
	var r = pnbSub(pnbToLimbs("1" + pnbRepeat("0", 512)), n);
	for (i = 0; i < 16; i++) r = pnbDoubleMod(r, n);

	// R^2 mod n : 2^129·R에서 몽고메리 제곱 4번 (2^258·R → 2^516·R → 2^1032·R → 2^2064·R = R^2)
	var r2 = r;
	for (i = 0; i < 129; i++) r2 = pnbDoubleMod(r2, n);
	for (i = 0; i < 4; i++) r2 = pnbMont(r2, r2, n, nInv);

	// em^65537 mod n
	var aM = pnbMont(pnbToLimbs(emHex), r2, n, nInv);    // em·R
	var x = aM;
	for (i = 0; i < 16; i++) x = pnbMont(x, x, n, nInv);   // em^(2^16)·R
	x = pnbMont(x, aM, n, nInv);                          // em^65537·R
	x = pnbMont(x, one, n, nInv);                         // em^65537
	return pnbFromLimbs(x, 256);
}

// ------------------------------------------------------------------ AES-256-GCM (IV 96비트, 태그 128비트)
function pnbAesGcm(keyHex, ivHex, plainHex, aadHex) {
	var blocks = Math.ceil(plainHex.length / 32), i;

	// E(K, 0^128) = H, E(K, J0), E(K, J0+1) ... 을 한 번에 계산
	var input = ["00000000000000000000000000000000", ivHex + "00000001"];
	for (i = 0; i < blocks; i++) input.push(ivHex + pnbHex32(i + 2));
	var out = pnbAesEcbHex(keyHex, input.join(""));
	var hHex = out.substr(0, 32);
	var ekj0 = out.substr(32, 32);
	var ks = out.substr(64, plainHex.length);

	var ctHex = pnbXorHex(plainHex, ks);

	// GHASH
	var hw = pnbHexWords(hHex), sw = [0, 0, 0, 0];
	sw = pnbGhash(sw, hw, aadHex);
	sw = pnbGhash(sw, hw, ctHex);
	sw = pnbGhash(sw, hw, pnbHex32(0) + pnbHex32(aadHex.length * 4) + pnbHex32(0) + pnbHex32(ctHex.length * 4));
	var sHex = pnbHex32(sw[0]) + pnbHex32(sw[1]) + pnbHex32(sw[2]) + pnbHex32(sw[3]);

	return { ct: ctHex, tag: pnbXorHex(sHex, ekj0) };
}
function pnbHexWords(hex) {
	return [parseInt(hex.substr(0, 8), 16), parseInt(hex.substr(8, 8), 16), parseInt(hex.substr(16, 8), 16), parseInt(hex.substr(24, 8), 16)];
}
function pnbGhash(s, h, dataHex) {
	for (var pos = 0; pos < dataHex.length; pos += 32) {
		var blk = dataHex.substr(pos, 32);
		while (blk.length < 32) blk += "0";
		var b = pnbHexWords(blk);
		s = pnbGfMul([(s[0] ^ b[0]) >>> 0, (s[1] ^ b[1]) >>> 0, (s[2] ^ b[2]) >>> 0, (s[3] ^ b[3]) >>> 0], h);
	}
	return s;
}
function pnbGfMul(x, y) {     // GF(2^128) 곱셈 (SP 800-38D 6.3)
	var z = [0, 0, 0, 0], v = [y[0], y[1], y[2], y[3]];
	for (var i = 0; i < 128; i++) {
		if ((x[i >> 5] >>> (31 - (i & 31))) & 1) {
			z[0] = (z[0] ^ v[0]) >>> 0; z[1] = (z[1] ^ v[1]) >>> 0; z[2] = (z[2] ^ v[2]) >>> 0; z[3] = (z[3] ^ v[3]) >>> 0;
		}
		var lsb = v[3] & 1;
		v[3] = ((v[3] >>> 1) | ((v[2] & 1) << 31)) >>> 0;
		v[2] = ((v[2] >>> 1) | ((v[1] & 1) << 31)) >>> 0;
		v[1] = ((v[1] >>> 1) | ((v[0] & 1) << 31)) >>> 0;
		v[0] = v[0] >>> 1;
		if (lsb) v[0] = (v[0] ^ 0xE1000000) >>> 0;
	}
	return z;
}

// ------------------------------------------------------------------ hmac, nonce, timestamp

// HMAC-SHA256(키: certkey) 결과 바이트를 Base64로 인코딩합니다.
function pnbHmacB64(certkey, message) {
	var h = new ActiveXObject("System.Security.Cryptography.HMACSHA256");
	var enc = new ActiveXObject("System.Text.UTF8Encoding");
	h.Key = enc.GetBytes_4(certkey);
	var e = new ActiveXObject("MSXML2.DOMDocument").createElement("b");
	e.dataType = "bin.base64";
	e.nodeTypedValue = h.ComputeHash_2(enc.GetBytes_4(message));
	return e.text.replace(/[\r\n]/g, "");
}

// 앱을 호출할 때마다(재시도 포함) 새로 만드는 값. 영문·숫자 32자
function pnbNonce() {
	return pnbRandomHex(16);
}

// 앱을 호출하는 시점의 한국 시각 yyyyMMddHHmmss (UTC+9)
function pnbTimestamp() {
	var d = new Date(new Date().getTime() + 9 * 3600000);
	function p(n, w) { var s = String(n); while (s.length < w) s = "0" + s; return s; }
	return p(d.getUTCFullYear(), 4) + p(d.getUTCMonth() + 1, 2) + p(d.getUTCDate(), 2)
		+ p(d.getUTCHours(), 2) + p(d.getUTCMinutes(), 2) + p(d.getUTCSeconds(), 2);
}

// ------------------------------------------------------------------ 호출 URL 만들기
// input : 요청 화면에서 받은 값 (Scripting.Dictionary)
function PNB_AppUrl(input, mertid, certkey) {
	function v(name) { return input.Exists(name) ? String(input.Item(name)) : ""; }

	var method = v("method");
	var reqtype = v("reqtype") == "JSON" ? "JSON" : "PARAM";

	// nonce, timestamp는 요청마다 새로 만들고, data와 hmac 원문에 같은 값을 씁니다.
	var nonce = pnbNonce();
	var timestamp = pnbTimestamp();

	var path, names, hmacSource;
	if (method == "simple") {                  // 간편결제
		path = "paymentSimple";
		names = ["version", "certkey", "subid", "name", "phone", "autoreg", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"];
		hmacSource = mertid + v("subid") + v("amount") + v("oid");     // 원문: mertid + subid + amount + oid + nonce + timestamp
	} else if (method == "cancel") {           // 간편취소
		path = "paymentCancel";
		names = ["version", "certkey", "subid", "oid", "paynowbiz_oid", "tid", "callbackurl"];
		hmacSource = mertid + v("subid") + v("tid") + v("oid");     // 원문: mertid + subid + tid + oid + nonce + timestamp
	} else if (method == "transaction") {      // 거래내역
		path = "transaction";
		names = ["version", "certkey", "subid", "callbackurl"];
		hmacSource = v("subid");     // 원문: subid + nonce + timestamp
	} else {                                   // 일반결제
		path = "payment";
		names = ["version", "certkey", "subid", "name", "phone", "autoreg", "displaytype", "cashpay", "divisionpayskip", "memberskip", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"];
		hmacSource = v("subid");     // 원문: subid + nonce + timestamp
	}

	// data 평문 : 기능별 항목 + nonce + timestamp
	var keys = [], values = [], i;
	for (i = 0; i < names.length; i++) {
		keys.push(names[i]);
		values.push(names[i] == "version" ? "1.0" : names[i] == "certkey" ? certkey : v(names[i]));
	}
	keys.push("nonce"); values.push(nonce);
	keys.push("timestamp"); values.push(timestamp);

	var parts = [], plain;
	if (reqtype == "JSON") {
		for (i = 0; i < keys.length; i++) {
			parts.push('"' + keys[i] + '":"' + values[i].replace(/\\/g, "\\\\").replace(/"/g, '\\"') + '"');
		}
		plain = "{" + parts.join(",") + "}";
	} else {
		// PARAM : key=value를 &로 이어 붙입니다. (값에 & 또는 =가 들어가면 안 됩니다)
		for (i = 0; i < keys.length; i++) parts.push(keys[i] + "=" + values[i]);
		plain = parts.join("&");
	}

	var data = PNB_EncryptData(plain);
	var hmac = pnbHmacB64(certkey, hmacSource + nonce + timestamp);

	// 앱 호출 URL (인증 앱 paynowauth, 미인증 앱 paynow)
	var scheme = v("auth") == "unauth" ? "paynow" : "paynowauth";
	var query = "mertid=" + encodeURIComponent(mertid) + "&type=" + encodeURIComponent(v("type")) + "&reqtype=" + reqtype;
	if (path == "payment") {
		query += "&amount_modify=" + encodeURIComponent(v("amount_modify"));
	}
	if (path == "payment" || path == "paymentSimple") {
		query += "&partnercd=" + encodeURIComponent(v("partnercd")) + "&partnernm=" + encodeURIComponent(v("partnernm"))
			+ "&partner_search_type=" + encodeURIComponent(v("partner_search_type"));
	}
	query += "&data=" + data + "&hmac=" + encodeURIComponent(hmac);     // data(JWE)는 URL 인코딩이 필요 없는 문자만 씁니다.

	return scheme + "://paynowbiz.tosspayments.com/" + path + "?" + query;
}
</script>