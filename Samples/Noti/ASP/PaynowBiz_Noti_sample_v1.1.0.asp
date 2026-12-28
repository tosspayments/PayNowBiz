<%@ Language="VBScript" CodePage="65001" %><%
    Option Explicit

    '
    ' [페이나우비즈 노티 수신 페이지] v1.1.0 (Classic ASP)
    '
    ' 1) 노티 전송 IP 확인 : 토스페이먼츠 노티 전송 IP가 아니면 처리하지 않습니다.
    ' 2) hashdata3 검증    : 위변조 방지를 위해 반드시 적용해야 합니다. (HMAC-SHA256)
    ' 3) 처리 결과 응답    : 정상 처리 시 "OK" 두 글자만 출력합니다.
    '
    ' - HMAC-SHA256 계산에 .NET Framework COM 개체(System.Security.Cryptography.HMACSHA256)를 사용합니다.
    '   서버에 .NET Framework 3.5(2.0 포함) 기능이 설치되어 있어야 합니다.
    ' - 이 파일은 UTF-8로 저장되어 있습니다. (CodePage="65001")
    '

    ' EUC-KR → UTF-8 변환 (1/2)
    ' 노티 파라미터는 모두 EUC-KR로 전송되므로, Request.Form을 읽기 전에 코드 페이지를 949(CP949)로 지정합니다.
    ' 949로 읽은 값은 VBScript 내부에서 유니코드 문자열이 됩니다.
    ' CP949는 EUC-KR을 포함하는 확장 문자셋으로, EUC-KR에 없는 한글(예: 똠, 햏)도 변환됩니다.
    ' (한글이 깨지면 Session.CodePage = 949도 함께 지정하세요)
    Response.CodePage = 949
    Response.CharSet = "euc-kr"

    Dim NOTI_IPS, isNotiIp, ip
    Dim LGD_MSGTYPE, LGD_RESPCODE, LGD_RESPMSG, LGD_MID, LGD_OID, LGD_AMOUNT, LGD_TID, LGD_PAYTYPE, LGD_PAYDATE
    Dim LGD_HASHDATA2, LGD_HASHDATA3, LGD_FINANCECODE, LGD_FINANCENAME, LGD_FINANCEAUTHNUM, LGD_CUSTOMPARAM
    Dim LGD_CARDNUM, LGD_CARDINSTALLMONTH, LGD_CARDNOINTYN, LGD_TRANSAMOUNT, LGD_EXCHANGERATE
    Dim LGD_BUYER, LGD_PRODUCTINFO, LGD_BUYERID, LGD_BUYERPHONE, LGD_BUYEREMAIL
    Dim LGD_CANCELDATE, LGD_PARTIALREASON, LGD_PARTIALAMOUNT, LGD_CASH_RECEIPT_USE
    Dim LGD_MERTKEY, isApproval, source, md5Source, check, isValid, resultMSG
    Dim utf8, hasher, xmlDoc, hexNode

    '
    ' 1. 노티 전송 IP 확인
    '    로드밸런서·프록시 뒤에 있으면 REMOTE_ADDR이 프록시 IP가 됩니다.
    '    이 경우 프록시가 넘겨주는 원래 IP(예: X-Forwarded-For)를 쓰되, 그 프록시에서 설정한 값만 신뢰하세요.
    '
    NOTI_IPS = Array( _
        "203.233.124.59", "203.233.124.98", _
        "115.92.221.121", "115.92.221.122", "115.92.221.123", "115.92.221.125", "115.92.221.126", "115.92.221.127", _
        "3.36.173.151", "3.38.81.32", "13.124.108.35", "13.124.18.147")

    isNotiIp = False
    For Each ip In NOTI_IPS
        If ip = Request.ServerVariables("REMOTE_ADDR") Then isNotiIp = True
    Next

    If Not isNotiIp Then
        Response.Write "접근IP " & Request.ServerVariables("REMOTE_ADDR") & " 는 토스페이먼츠 노티전송 IP가 아닙니다"
        Response.End
    End If

    '
    ' 공통 결제결과 정보
    '
    LGD_MSGTYPE          = Request.Form("msgtype")          ' 전문객체타입 (승인 : GMC, 상점관리자 취소 : MMC)
    LGD_RESPCODE         = Request.Form("respcode")         ' 응답코드 : 0000(성공) 그 외 실패
    LGD_RESPMSG          = Request.Form("respmsg")          ' 응답메시지
    LGD_MID              = Request.Form("mid")              ' 상점아이디
    LGD_OID              = Request.Form("oid")              ' 페이나우비즈 주문번호
    LGD_AMOUNT           = Request.Form("amount")           ' 결제금액
    LGD_TID              = Request.Form("transaction")      ' 토스페이먼츠 거래번호
    LGD_PAYTYPE          = Request.Form("paytype")          ' 결제수단코드 (SC0010 : 카드, SC0030 : 퀵계좌이체, SC0100 : 현금)
    LGD_PAYDATE          = Request.Form("paydate")          ' 결제일시 (yyyyMMddHHmmss)
    LGD_HASHDATA2        = Request.Form("hashdata2")        ' 기존 검증값 (MD5) - 전환 기간에만 사용
    LGD_HASHDATA3        = Request.Form("hashdata3")        ' 검증값 (HMAC-SHA256, 소문자 16진수 64자)
    LGD_FINANCECODE      = Request.Form("financecode")      ' 결제기관코드 (카드사 코드)
    LGD_FINANCENAME      = Request.Form("financename")      ' 결제기관명 (카드사명)
    LGD_FINANCEAUTHNUM   = Request.Form("authnumber")       ' 승인번호 (신용카드, 현금영수증)
    LGD_CUSTOMPARAM      = Request.Form("customparam")      ' 결제 요청 시 넘긴 예약필드 (reserved1~5 등)

    '
    ' 신용카드 결제결과 정보
    '
    LGD_CARDNUM          = Request.Form("cardnumber")       ' 카드번호 (마스킹)
    LGD_CARDINSTALLMONTH = Request.Form("cardperiod")       ' 할부개월
    LGD_CARDNOINTYN      = Request.Form("nointerestflag")   ' 무이자할부여부 (0 : 일반, 1 : 무이자)
    LGD_TRANSAMOUNT      = Request.Form("transamount")      ' 거래금액
    LGD_EXCHANGERATE     = Request.Form("exchangerate")     ' 환율

    '
    ' 구매정보
    '
    LGD_BUYER            = Request.Form("buyer")            ' 구매자
    LGD_PRODUCTINFO      = Request.Form("productinfo")      ' 상품명
    LGD_BUYERID          = Request.Form("buyerid")          ' 구매자 ID
    LGD_BUYERPHONE       = Request.Form("buyerphone")       ' 구매자 전화번호
    LGD_BUYEREMAIL       = Request.Form("buyeremail")       ' 구매자 이메일

    '
    ' 취소정보
    '
    LGD_CANCELDATE       = Request.Form("cancelDate")       ' 취소일시 (취소·예약취소·부분취소 노티에만 있음)
    LGD_PARTIALREASON    = Request.Form("partical_reason")  ' 부분취소사유
    LGD_PARTIALAMOUNT    = Request.Form("partical_amount")  ' 부분취소금액 (부분취소 노티에만 있음)

    '
    ' 현금영수증정보
    '
    LGD_CASH_RECEIPT_USE = Request.Form("cash_receipt_use") ' 현금영수증 발급종류 (소득공제, 지출증빙)

    '
    ' EUC-KR → UTF-8 변환 (2/2)
    ' 파라미터를 모두 읽었으므로 이후 응답·출력은 UTF-8로 합니다.
    ' UTF-8 DB에 저장할 때는 DB 연결(드라이버) 설정도 UTF-8인지 확인하세요.
    '
    Response.CodePage = 65001
    Response.CharSet = "utf-8"

    '
    ' 2. hashdata3 검증
    '    mertkey는 페이나우비즈 상점관리자에서 확인할 수 있습니다.
    '    토스페이먼츠에서 발급한 mertkey로 반드시 변경해 주시기 바랍니다.
    '
    LGD_MERTKEY = ""    ' mertkey

    isApproval = (LGD_CANCELDATE = "")

    If isApproval Then
        ' 승인 : transaction + mid + oid + paydate + respcode + amount
        source = LGD_TID & LGD_MID & LGD_OID & LGD_PAYDATE & LGD_RESPCODE & LGD_AMOUNT
    Else
        ' 취소, 예약취소 : transaction + mid + oid + paytype + respcode
        source = LGD_TID & LGD_MID & LGD_OID & LGD_PAYTYPE & LGD_RESPCODE
        If LGD_PARTIALAMOUNT <> "" Then
            ' 부분취소 : 맨 뒤에 partical_amount 추가
            source = source & LGD_PARTIALAMOUNT
        End If
    End If

    Set utf8 = Server.CreateObject("System.Text.UTF8Encoding")
    Set xmlDoc = Server.CreateObject("MSXML2.DOMDocument")
    Set hexNode = xmlDoc.createElement("hex")
    hexNode.dataType = "bin.hex"                            ' 바이트 배열 → 소문자 16진수 문자열

    If LGD_HASHDATA3 <> "" Then
        Set hasher = Server.CreateObject("System.Security.Cryptography.HMACSHA256")
        hasher.Key = utf8.GetBytes_4(LGD_MERTKEY)
        hexNode.nodeTypedValue = hasher.ComputeHash_2(utf8.GetBytes_4(source))
        check = hexNode.Text
        isValid = (StrComp(check, LGD_HASHDATA3, vbBinaryCompare) = 0)
    Else
        '
        ' [전환 기간] hashdata3가 오지 않는 노티는 기존 hashdata2(MD5)로 검증합니다.
        ' 기존 hashdata2 종료 일정(공지 참고) 이후에는 이 분기를 삭제하세요.
        '
        If isApproval Then
            md5Source = LGD_TID & LGD_MID & LGD_OID & LGD_PAYDATE & LGD_RESPCODE & LGD_AMOUNT & LGD_MERTKEY
        Else
            md5Source = LGD_TID & LGD_MID & LGD_OID & LGD_PAYTYPE & LGD_RESPCODE & LGD_MERTKEY
        End If
        Set hasher = Server.CreateObject("System.Security.Cryptography.MD5CryptoServiceProvider")
        hexNode.nodeTypedValue = hasher.ComputeHash_2(utf8.GetBytes_4(md5Source))
        check = hexNode.Text
        isValid = (StrComp(check, LGD_HASHDATA2, vbBinaryCompare) = 0)
    End If

    '
    ' 3. 상점 처리결과 응답
    '
    ' OK   : 상점 처리결과 성공
    ' 그 외 : 상점 처리결과 실패
    '
    ' ※ 성공 시 "OK" 이외의 문자(공백, 줄바꿈 포함)가 출력되면 실패로 처리되니 주의하시기 바랍니다.
    '
    If isValid Then             ' 검증 성공

        If LGD_RESPCODE = "0000" Then       ' 결제(취소) 성공
            '
            ' 결제(취소) 성공 결과 상점 처리(DB) 부분
            ' 같은 노티가 재전송될 수 있으니 transaction 기준으로 중복 처리를 막아 주세요.
            ' 상점 처리결과가 정상이면 "OK"
            '
            resultMSG = "OK"
        Else                                ' 결제(취소) 실패
            '
            ' 결제(취소) 실패 결과 상점 처리(DB) 부분
            ' 상점 처리결과가 정상이면 "OK"
            '
            resultMSG = "OK"
        End If

    Else                        ' 검증 실패
        '
        ' 검증 실패 로그를 남겨 주세요.
        '
        resultMSG = "노티 수신 페이지 hashdata 검증에 실패하였습니다."
    End If

    Response.Write resultMSG
    Response.End
%>