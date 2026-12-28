/*
 * 페이나우비즈 앱투앱(웹투앱) - 공통 설정과 함수
 *
 *  - data : 토스페이먼츠 공개키로 JWE(RSA-OAEP-256 + A256GCM) 암호화 (앱투앱·웹투앱 data 암호화 규격 v1.0)
 *  - hmac : HMAC-SHA256(키: certkey), 원문 끝에 nonce + timestamp (HMAC·nonce·timestamp 규격)
 *  - 암호화키(apikey)는 쓰지 않습니다.
 *  - certkey는 비밀값입니다. 호출 URL은 이 파일처럼 가맹점 서버에서 만들고,
 *    화면(HTML)이나 앱 소스에는 완성된 URL만 전달하세요.
 *  - .NET Framework 4.7 이상이 필요합니다. 추가 라이브러리는 필요 없습니다.
 *    (System.Numerics 참조는 web.config에 있습니다)
 *
 *  .NET Framework에는 AES-GCM과 OAEP(SHA-256) 공개키 암호화 API가 없어서
 *  RFC 8017(OAEP), NIST SP 800-38D(GCM) 절차를 이 파일에 직접 구현했습니다.
 */
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Numerics;
using System.Security.Cryptography;
using System.Text;

public static class PaynowBizApp
{
    // ------------------------------------------------------------------ 상점 설정
    public const string MERTID  = "";       // 상점 ID
    public const string CERTKEY = "";       // 가맹점 인증키

    // ------------------------------------------------------------------ 토스페이먼츠 공개키
    // 공개키 SHA-256 지문: 8bea2324132f4ce317bfa26e5f759cd85173ae8d3ea62d9b41b15dd0135431f1
    public const string KID = "pnb-a2a-live-202612";
    public const string PUBLIC_KEY =
          "-----BEGIN PUBLIC KEY-----\n"
        + "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAyGb3vDYHLrugI13nqj/J\n"
        + "LosHUlURzFaf3UV0fXruKnEA0esOFlE436cF6e/7y9AIlD6chbYMNs7UubRkSfh1\n"
        + "jdJMo6j8zv98QRcQ7o9EuHUwiFpFXiwWdVb3T/+29XhdPMrurde1AmXurXiJvdgY\n"
        + "IdXWIUXVVf/SNGWuIMB0NOlXqtZY2D9WpBGg71lW31awBFIMWd7x251Zms6WepxR\n"
        + "1ziyN7tmSYdYmWES242wELojS4s4KI2jg8DiVWwDx+RKIhN00fRWAMOmlp30IjBR\n"
        + "2SlHpY/1KxuFby2ymO9acw6cw9NcERDNFWm4piDeC82GMftZ06z2zJeYF4Ad7vih\n"
        + "hQIDAQAB\n"
        + "-----END PUBLIC KEY-----";


    // ------------------------------------------------------------------ hmac, nonce, timestamp

    // HMAC-SHA256(키: certkey) 결과 바이트를 Base64로 인코딩합니다.
    // (16진수 문자열로 바꾼 뒤 Base64로 인코딩하면 값이 달라집니다)
    public static string Hmac(string message)
    {
        using (HMACSHA256 h = new HMACSHA256(Encoding.UTF8.GetBytes(CERTKEY)))
        {
            return Convert.ToBase64String(h.ComputeHash(Encoding.UTF8.GetBytes(message)));
        }
    }

    // 앱을 호출할 때마다(재시도 포함) 새로 만드는 값. 영문·숫자 32자 (하이픈을 뺀 UUID)
    public static string Nonce()
    {
        return Guid.NewGuid().ToString("N");
    }

    // 앱을 호출하는 시점의 한국 시각 yyyyMMddHHmmss (UTC+9, 일광절약시간 없음)
    public static string Timestamp()
    {
        return DateTime.UtcNow.AddHours(9).ToString("yyyyMMddHHmmss");
    }


    // ------------------------------------------------------------------ 호출 URL 만들기

    static string Param(NameValueCollection input, string name)
    {
        return input[name] ?? "";
    }

    // input : 요청 화면에서 받은 값 (Request.Form)
    public static string BuildUrl(NameValueCollection input)
    {
        string method  = Param(input, "method");
        string reqtype = Param(input, "reqtype") == "JSON" ? "JSON" : "PARAM";

        // nonce, timestamp는 요청마다 새로 만들고, data와 hmac 원문에 같은 값을 씁니다.
        string nonce = Nonce();
        string timestamp = Timestamp();

        string path;
        string[] names;
        string hmacSource;
        if (method == "simple")                 // 간편결제
        {
            path = "paymentSimple";
            names = new string[] { "version", "certkey", "subid", "name", "phone", "autoreg", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5" };
            hmacSource = MERTID + Param(input, "subid") + Param(input, "amount") + Param(input, "oid");     // 원문: mertid + subid + amount + oid + nonce + timestamp
        }
        else if (method == "cancel")            // 간편취소
        {
            path = "paymentCancel";
            names = new string[] { "version", "certkey", "subid", "oid", "paynowbiz_oid", "tid", "callbackurl" };
            hmacSource = MERTID + Param(input, "subid") + Param(input, "tid") + Param(input, "oid");     // 원문: mertid + subid + tid + oid + nonce + timestamp
        }
        else if (method == "transaction")       // 거래내역
        {
            path = "transaction";
            names = new string[] { "version", "certkey", "subid", "callbackurl" };
            hmacSource = Param(input, "subid");     // 원문: subid + nonce + timestamp
        }
        else                                    // 일반결제
        {
            path = "payment";
            names = new string[] { "version", "certkey", "subid", "name", "phone", "autoreg", "displaytype", "cashpay", "divisionpayskip", "memberskip", "oid", "amount", "buyer_phone", "buyer_email", "needpaymentinfo", "callbackurl", "productinfo", "reserved1", "reserved2", "reserved3", "reserved4", "reserved5" };
            hmacSource = Param(input, "subid");     // 원문: subid + nonce + timestamp
        }

        // data 평문 : 기능별 항목 + nonce + timestamp (순서 유지)
        List<string[]> fields = new List<string[]>();
        foreach (string name in names)
        {
            string value = name == "version" ? "1.0" : name == "certkey" ? CERTKEY : Param(input, name);
            fields.Add(new string[] { name, value });
        }
        fields.Add(new string[] { "nonce", nonce });
        fields.Add(new string[] { "timestamp", timestamp });

        StringBuilder plain = new StringBuilder();
        if (reqtype == "JSON")
        {
            plain.Append("{");
            foreach (string[] f in fields)
            {
                if (plain.Length > 1) plain.Append(",");
                plain.Append("\"").Append(f[0]).Append("\":\"")
                     .Append(f[1].Replace("\\", "\\\\").Replace("\"", "\\\"")).Append("\"");
            }
            plain.Append("}");
        }
        else
        {
            // PARAM : key=value를 &로 이어 붙입니다. (값에 & 또는 =가 들어가면 안 됩니다)
            foreach (string[] f in fields)
            {
                if (plain.Length > 0) plain.Append("&");
                plain.Append(f[0]).Append("=").Append(f[1]);
            }
        }

        string data = EncryptData(plain.ToString());
        string hmac = Hmac(hmacSource + nonce + timestamp);

        // 앱 호출 URL (인증 앱 paynowauth, 미인증 앱 paynow)
        string scheme = Param(input, "auth") == "unauth" ? "paynow" : "paynowauth";
        StringBuilder query = new StringBuilder();
        query.Append("mertid=").Append(Uri.EscapeDataString(MERTID))
             .Append("&type=").Append(Uri.EscapeDataString(Param(input, "type")))
             .Append("&reqtype=").Append(reqtype);
        if (path == "payment")
        {
            query.Append("&amount_modify=").Append(Uri.EscapeDataString(Param(input, "amount_modify")));
        }
        if (path == "payment" || path == "paymentSimple")
        {
            query.Append("&partnercd=").Append(Uri.EscapeDataString(Param(input, "partnercd")))
                 .Append("&partnernm=").Append(Uri.EscapeDataString(Param(input, "partnernm")))
                 .Append("&partner_search_type=").Append(Uri.EscapeDataString(Param(input, "partner_search_type")));
        }
        query.Append("&data=").Append(data)                // data(JWE)는 URL 인코딩이 필요 없는 문자만 씁니다.
             .Append("&hmac=").Append(Uri.EscapeDataString(hmac));

        return scheme + "://paynowbiz.tosspayments.com/" + path + "?" + query.ToString();
    }


    // ------------------------------------------------------------------ data 암호화 (JWE)

    // 요청 평문(JSON) → JWE Compact 문자열
    public static string EncryptData(string plain)
    {
        // 1. 헤더 (alg, enc, kid 세 항목만)
        string h = B64url(Encoding.UTF8.GetBytes("{\"alg\":\"RSA-OAEP-256\",\"enc\":\"A256GCM\",\"kid\":\"" + KID + "\"}"));

        // 2. 요청마다 새 콘텐츠 키(32바이트)와 IV(12바이트)
        byte[] cek = RandomBytes(32);
        byte[] iv  = RandomBytes(12);

        // 3. 콘텐츠 키를 공개키로 RSA-OAEP-256 암호화
        byte[] ek = RsaOaep256Encrypt(cek, PUBLIC_KEY);

        // 4. 평문을 AES-256-GCM 암호화 (AAD = 헤더 문자열의 ASCII 바이트)
        byte[] tag;
        byte[] ct = AesGcmEncrypt(cek, iv, Encoding.UTF8.GetBytes(plain), Encoding.ASCII.GetBytes(h), out tag);

        // 5. 다섯 구간을 점(.)으로 연결
        return h + "." + B64url(ek) + "." + B64url(iv) + "." + B64url(ct) + "." + B64url(tag);
    }

    static string B64url(byte[] b)
    {
        return Convert.ToBase64String(b).TrimEnd('=').Replace('+', '-').Replace('/', '_');
    }

    static byte[] RandomBytes(int len)
    {
        byte[] b = new byte[len];
        using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
        {
            rng.GetBytes(b);
        }
        return b;
    }

    // ---------------------------------------------- RSA-OAEP-256 (RFC 8017 7.1.1, 해시·MGF1 모두 SHA-256)
    static byte[] RsaOaep256Encrypt(byte[] data, string pem)
    {
        byte[] modulus, exponent;
        ReadRsaPublicKey(pem, out modulus, out exponent);

        int k = modulus.Length;             // 2048비트 → 256바이트
        int hLen = 32;
        if (data.Length > k - 2 * hLen - 2) throw new CryptographicException("message too long");

        byte[] db = new byte[k - hLen - 1];  // lHash || PS(0x00...) || 0x01 || M
        byte[] lHash;
        using (SHA256 sha = SHA256.Create()) { lHash = sha.ComputeHash(new byte[0]); }
        Buffer.BlockCopy(lHash, 0, db, 0, hLen);
        db[db.Length - data.Length - 1] = 0x01;
        Buffer.BlockCopy(data, 0, db, db.Length - data.Length, data.Length);

        byte[] seed = RandomBytes(hLen);
        byte[] dbMask = Mgf1Sha256(seed, db.Length);
        for (int i = 0; i < db.Length; i++) db[i] ^= dbMask[i];             // maskedDB
        byte[] seedMask = Mgf1Sha256(db, hLen);
        for (int i = 0; i < hLen; i++) seed[i] ^= seedMask[i];              // maskedSeed

        byte[] em = new byte[k];                                            // 0x00 || maskedSeed || maskedDB
        Buffer.BlockCopy(seed, 0, em, 1, hLen);
        Buffer.BlockCopy(db, 0, em, 1 + hLen, db.Length);

        // c = em ^ e mod n  (BigInteger는 little-endian, 끝에 0x00을 붙여 양수로 만듭니다)
        BigInteger c = BigInteger.ModPow(ToBigInteger(em), ToBigInteger(exponent), ToBigInteger(modulus));
        byte[] le = c.ToByteArray();
        byte[] outBytes = new byte[k];
        for (int i = 0; i < k && i < le.Length; i++) outBytes[k - 1 - i] = le[i];
        return outBytes;
    }

    static BigInteger ToBigInteger(byte[] bigEndian)
    {
        byte[] le = new byte[bigEndian.Length + 1];
        for (int i = 0; i < bigEndian.Length; i++) le[i] = bigEndian[bigEndian.Length - 1 - i];
        return new BigInteger(le);
    }

    static byte[] Mgf1Sha256(byte[] seed, int len)
    {
        byte[] mask = new byte[len];
        byte[] input = new byte[seed.Length + 4];
        Buffer.BlockCopy(seed, 0, input, 0, seed.Length);
        using (SHA256 sha = SHA256.Create())
        {
            for (int counter = 0, pos = 0; pos < len; counter++, pos += 32)
            {
                input[seed.Length]     = (byte)(counter >> 24);
                input[seed.Length + 1] = (byte)(counter >> 16);
                input[seed.Length + 2] = (byte)(counter >> 8);
                input[seed.Length + 3] = (byte)counter;
                byte[] hash = sha.ComputeHash(input);
                Buffer.BlockCopy(hash, 0, mask, pos, Math.Min(32, len - pos));
            }
        }
        return mask;
    }

    // PEM(SubjectPublicKeyInfo)에서 modulus, exponent를 읽습니다.
    static void ReadRsaPublicKey(string pem, out byte[] modulus, out byte[] exponent)
    {
        string b64 = pem.Replace("-----BEGIN PUBLIC KEY-----", "").Replace("-----END PUBLIC KEY-----", "")
                        .Replace("\r", "").Replace("\n", "").Replace(" ", "");
        byte[] der = Convert.FromBase64String(b64);
        int p = 0;
        ReadTag(der, ref p, 0x30);                  // SubjectPublicKeyInfo
        int algLen = ReadTag(der, ref p, 0x30);     // AlgorithmIdentifier (rsaEncryption)
        p += algLen;
        ReadTag(der, ref p, 0x03);                  // BIT STRING
        p++;                                        // unused bits (0)
        ReadTag(der, ref p, 0x30);                  // RSAPublicKey
        modulus = ReadInteger(der, ref p);
        exponent = ReadInteger(der, ref p);
    }

    static int ReadTag(byte[] der, ref int p, byte tag)
    {
        if (der[p++] != tag) throw new CryptographicException("invalid public key");
        int len = der[p++];
        if (len > 0x80)
        {
            int n = len & 0x7F;
            len = 0;
            for (int i = 0; i < n; i++) len = (len << 8) | der[p++];
        }
        return len;
    }

    static byte[] ReadInteger(byte[] der, ref int p)
    {
        int len = ReadTag(der, ref p, 0x02);
        int start = p;
        p += len;
        while (len > 1 && der[start] == 0) { start++; len--; }     // 앞의 0x00 제거
        byte[] v = new byte[len];
        Buffer.BlockCopy(der, start, v, 0, len);
        return v;
    }

    // ---------------------------------------------- AES-256-GCM (NIST SP 800-38D, IV 96비트, 태그 128비트)
    static byte[] AesGcmEncrypt(byte[] key, byte[] iv, byte[] plain, byte[] aad, out byte[] tag)
    {
        using (Aes aes = Aes.Create())
        {
            aes.Mode = CipherMode.ECB;
            aes.Padding = PaddingMode.None;
            aes.Key = key;
            using (ICryptoTransform ecb = aes.CreateEncryptor())
            {
                byte[] h = new byte[16];
                ecb.TransformBlock(new byte[16], 0, 16, h, 0);         // H = E(K, 0^128)

                byte[] counter = new byte[16];                          // J0 = IV || 0x00000001
                Buffer.BlockCopy(iv, 0, counter, 0, 12);
                counter[15] = 1;
                byte[] ekj0 = new byte[16];
                ecb.TransformBlock(counter, 0, 16, ekj0, 0);

                // CTR 암호화 (카운터 2부터)
                byte[] ct = new byte[plain.Length];
                byte[] ks = new byte[16];
                for (int pos = 0; pos < plain.Length; pos += 16)
                {
                    for (int i = 15; i >= 12; i--) { if (++counter[i] != 0) break; }
                    ecb.TransformBlock(counter, 0, 16, ks, 0);
                    for (int i = 0; i < 16 && pos + i < plain.Length; i++) ct[pos + i] = (byte)(plain[pos + i] ^ ks[i]);
                }

                // GHASH(AAD, 암호문, 길이 블록)
                byte[] s = new byte[16];
                GhashUpdate(s, h, aad);
                GhashUpdate(s, h, ct);
                byte[] lenBlock = new byte[16];
                WriteBitLength(lenBlock, 0, aad.Length);
                WriteBitLength(lenBlock, 8, ct.Length);
                GhashUpdate(s, h, lenBlock);

                tag = new byte[16];
                for (int i = 0; i < 16; i++) tag[i] = (byte)(s[i] ^ ekj0[i]);
                return ct;
            }
        }
    }

    static void WriteBitLength(byte[] b, int offset, int byteLength)
    {
        ulong bits = (ulong)byteLength * 8;
        for (int i = 7; i >= 0; i--) { b[offset + i] = (byte)bits; bits >>= 8; }
    }

    // 데이터를 16바이트 블록으로 나눠(마지막 블록은 0으로 채움) s = (s ^ 블록) * H
    static void GhashUpdate(byte[] s, byte[] h, byte[] data)
    {
        for (int pos = 0; pos < data.Length; pos += 16)
        {
            for (int i = 0; i < 16 && pos + i < data.Length; i++) s[i] ^= data[pos + i];
            GfMultiply(s, h);
        }
    }

    // GF(2^128) 곱셈 x = x * y (SP 800-38D 6.3)
    static void GfMultiply(byte[] x, byte[] y)
    {
        byte[] z = new byte[16];
        byte[] v = (byte[])y.Clone();
        for (int i = 0; i < 128; i++)
        {
            if ((x[i >> 3] & (0x80 >> (i & 7))) != 0)
            {
                for (int j = 0; j < 16; j++) z[j] ^= v[j];
            }
            bool lsb = (v[15] & 1) != 0;
            for (int j = 15; j > 0; j--) v[j] = (byte)((v[j] >> 1) | (v[j - 1] << 7));
            v[0] >>= 1;
            if (lsb) v[0] ^= 0xE1;
        }
        Buffer.BlockCopy(z, 0, x, 0, 16);
    }
}
