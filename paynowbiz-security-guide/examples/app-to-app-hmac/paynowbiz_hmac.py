import base64
import hashlib
import hmac
import uuid
from datetime import datetime, timedelta, timezone

KST = timezone(timedelta(hours=9))


def paynowbiz_hmac(certkey: str, message: str) -> str:
    """HMAC-SHA256(key=certkey) 결과 바이트를 Base64로 인코딩합니다."""
    digest = hmac.new(certkey.encode("utf-8"), message.encode("utf-8"), hashlib.sha256).digest()
    return base64.b64encode(digest).decode("ascii")


def paynowbiz_nonce() -> str:
    """요청마다 새로 만듭니다. 하이픈을 뺀 UUID(32자)"""
    return uuid.uuid4().hex


def paynowbiz_timestamp() -> str:
    """한국 시간 yyyyMMddHHmmss"""
    return datetime.now(KST).strftime("%Y%m%d%H%M%S")


if __name__ == "__main__":
    # 연동 가이드의 검증용 예시(간편결제)
    print(paynowbiz_hmac("TESTCERTKEY12345",
                         "testmert" + "ABC001" + "1000" + "ORDER0001"
                         + "0f8fad5bd9cb469fa16570867728950e" + "20261210143000"))
    # 6Zjt95PE+PcAze5kGcXwToJKebKpoFi7e7JEw9YPMOs=
    print(paynowbiz_nonce(), paynowbiz_timestamp())
