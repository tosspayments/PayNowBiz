"""
페이나우비즈 앱투앱(웹투앱) - 공통 설정과 함수 (Python)

 - data : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화 (앱투앱·웹투앱 data 암호화 규격 v1.0)
 - hmac : HMAC-SHA256(키: certkey), 원문 끝에 nonce + timestamp (HMAC·nonce·timestamp 규격)
 - 암호화키(apikey)는 쓰지 않습니다.
 - certkey는 비밀값입니다. 호출 URL은 이 파일처럼 가맹점 서버에서 만들고,
   화면(HTML)이나 앱 소스에는 완성된 URL만 전달하세요.
 - Python 3.7 이상, cryptography 패키지가 필요합니다. (pip install cryptography)
"""
import base64
import hashlib
import hmac as _hmac
import json
import os
import uuid
from datetime import datetime, timedelta, timezone
from urllib.parse import quote

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

# ------------------------------------------------------------------ 상점 설정
MERTID = ""        # 상점 ID
CERTKEY = ""       # 가맹점 인증키

# ------------------------------------------------------------------ 토스페이먼츠 공개키
# 공개키 SHA-256 지문: 8bea2324132f4ce317bfa26e5f759cd85173ae8d3ea62d9b41b15dd0135431f1
KID = "pnb-a2a-live-202612"
PUBLIC_KEY = """-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyGb3vDYHLrugI13nqj/J
LosHUlURzFaf3UV0fXruKnEA0esOFlE436cF6e/7y9AIlD6chbYMNs7UubRkSfh1
jdJMo6j8zv98QRcQ7o9EuHUwiFpFXiwWdVb3T/+29XhdPMrurde1AmXurXiJvdgY
IdXWIUXVVf/SNGWuIMB0NOlXqtZY2D9WpBGg71lW31awBFIMWd7x251Zms6WepxR
1ziyN7tmSYdYmWES242wELojS4s4KI2jg8DiVWwDx+RKIhN00fRWAMOmlp30IjBR
2SlHpY/1KxuFby2ymO9acw6cw9NcERDNFWm4piDeC82GMftZ06z2zJeYF4Ad7vih
hQIDAQAB
-----END PUBLIC KEY-----"""


# ------------------------------------------------------------------ hmac, nonce, timestamp

def make_hmac(message):
    """HMAC-SHA256(키: certkey) 결과 바이트를 Base64로 인코딩합니다."""
    digest = _hmac.new(CERTKEY.encode("utf-8"), message.encode("utf-8"), hashlib.sha256).digest()
    return base64.b64encode(digest).decode("ascii")


def make_nonce():
    """앱을 호출할 때마다(재시도 포함) 새로 만드는 값. 영문·숫자 32자 (하이픈을 뺀 UUID)"""
    return uuid.uuid4().hex


def make_timestamp():
    """앱을 호출하는 시점의 한국 시각 yyyyMMddHHmmss"""
    return datetime.now(timezone(timedelta(hours=9))).strftime("%Y%m%d%H%M%S")


# ------------------------------------------------------------------ 호출 URL 만들기

def build_app_url(input):
    """input : 요청 화면에서 받은 값 (method, auth, type, reqtype와 기능별 항목)"""
    def v(name):
        value = input.get(name)
        return "" if value is None else str(value)

    method = v("method")
    reqtype = "JSON" if v("reqtype") == "JSON" else "PARAM"

    # nonce, timestamp는 요청마다 새로 만들고, data와 hmac 원문에 같은 값을 씁니다.
    nonce = make_nonce()
    timestamp = make_timestamp()

    if method == "simple":              # 간편결제
        path = "paymentSimple"
        names = ["version", "certkey", "subid", "name", "phone", "autoreg", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"]
        hmac_source = MERTID + v("subid") + v("amount") + v("oid")     # 원문: mertid + subid + amount + oid + nonce + timestamp
    elif method == "cancel":            # 간편취소
        path = "paymentCancel"
        names = ["version", "certkey", "subid", "oid", "paynowbiz_oid", "tid", "callbackurl"]
        hmac_source = MERTID + v("subid") + v("tid") + v("oid")     # 원문: mertid + subid + tid + oid + nonce + timestamp
    elif method == "transaction":       # 거래내역
        path = "transaction"
        names = ["version", "certkey", "subid", "callbackurl"]
        hmac_source = v("subid")     # 원문: subid + nonce + timestamp
    else:                               # 일반결제
        path = "payment"
        names = ["version", "certkey", "subid", "name", "phone", "autoreg", "displaytype", "cashpay", "divisionpayskip", "memberskip", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5"]
        hmac_source = v("subid")     # 원문: subid + nonce + timestamp

    # data 평문 : 기능별 항목 + nonce + timestamp (순서 유지)
    fields = []
    for name in names:
        fields.append((name, "1.0" if name == "version" else CERTKEY if name == "certkey" else v(name)))
    fields += [("nonce", nonce), ("timestamp", timestamp)]

    if reqtype == "JSON":
        plain = json.dumps(dict(fields), ensure_ascii=False, separators=(",", ":"))
    else:
        # PARAM : key=value를 &로 이어 붙입니다. (값에 & 또는 =가 들어가면 안 됩니다)
        plain = "&".join(k + "=" + val for k, val in fields)

    data = encrypt_data(plain)
    mac = make_hmac(hmac_source + nonce + timestamp)

    # 앱 호출 URL (인증 앱 paynowauth, 미인증 앱 paynow)
    scheme = "paynow" if v("auth") == "unauth" else "paynowauth"
    q = lambda s: quote(s, safe="")
    query = "mertid=" + q(MERTID) + "&type=" + q(v("type")) + "&reqtype=" + reqtype
    if path == "payment":
        query += "&amount_modify=" + q(v("amount_modify"))
    if path in ("payment", "paymentSimple"):
        query += ("&partnercd=" + q(v("partnercd")) + "&partnernm=" + q(v("partnernm"))
                  + "&partner_search_type=" + q(v("partner_search_type")))
    query += "&data=" + data + "&hmac=" + q(mac)     # data(JWE)는 URL 인코딩이 필요 없는 문자만 씁니다.

    return scheme + "://paynowbiz.tosspayments.com/" + path + "?" + query


# ------------------------------------------------------------------ data 암호화 (JWE)

def _b64url(b):
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode("ascii")


def encrypt_data(plain):
    """요청 평문 → JWE Compact 문자열"""
    # 1. 헤더 (alg, enc, kid 세 항목만)
    h = _b64url(json.dumps({"alg": "RSA-OAEP-256", "enc": "A256GCM", "kid": KID}, separators=(",", ":")).encode("utf-8"))

    # 2. 요청마다 새 콘텐츠 키(32바이트)와 IV(12바이트)
    cek = os.urandom(32)
    iv = os.urandom(12)

    # 3. 콘텐츠 키를 공개키로 RSA-OAEP-256 암호화 (OAEP 해시·MGF1 해시 모두 SHA-256)
    public_key = serialization.load_pem_public_key(PUBLIC_KEY.encode("ascii"))
    ek = public_key.encrypt(cek, padding.OAEP(mgf=padding.MGF1(hashes.SHA256()), algorithm=hashes.SHA256(), label=None))

    # 4. 평문을 AES-256-GCM 암호화 (AAD = 헤더 문자열의 ASCII 바이트). 결과는 암호문 + 태그(16바이트)
    out = AESGCM(cek).encrypt(iv, plain.encode("utf-8"), h.encode("ascii"))
    ct, tag = out[:-16], out[-16:]

    # 5. 다섯 구간을 점(.)으로 연결
    return ".".join([h, _b64url(ek), _b64url(iv), _b64url(ct), _b64url(tag)])
