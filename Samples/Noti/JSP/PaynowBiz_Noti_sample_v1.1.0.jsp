<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %><%@ page import="java.util.Arrays" %><%@ page import="java.security.MessageDigest" %><%@ page import="java.nio.charset.StandardCharsets" %><%@ page import="javax.crypto.Mac" %><%@ page import="javax.crypto.spec.SecretKeySpec" %><%
    /*
     * [페이나우비즈 노티 수신 페이지] v1.1.0
     *
     * 1) 노티 전송 IP 확인 : 토스페이먼츠 노티 전송 IP가 아니면 처리하지 않습니다.
     * 2) hashdata3 검증    : 위변조 방지를 위해 반드시 적용해야 합니다. (HMAC-SHA256)
     * 3) 처리 결과 응답    : 정상 처리 시 "OK" 두 글자만 출력합니다.
     *
     * - Java 7 이상
     * - trimDirectiveWhitespaces : 지시어 줄바꿈이 응답 앞에 붙지 않도록 합니다. (JSP 2.1 이상)
     */

    /*
     * 1. 노티 전송 IP 확인
     *    로드밸런서·프록시 뒤에 있으면 getRemoteAddr()이 프록시 IP가 됩니다.
     *    이 경우 프록시가 넘겨주는 원래 IP(예: X-Forwarded-For)를 쓰되, 그 프록시에서 설정한 값만 신뢰하세요.
     */
    String[] NOTI_IPS = {
        "203.233.124.59", "203.233.124.98",
        "115.92.221.121", "115.92.221.122", "115.92.221.123", "115.92.221.125", "115.92.221.126", "115.92.221.127",
        "3.36.173.151", "3.38.81.32", "13.124.108.35", "13.124.18.147"
    };

    if (!Arrays.asList(NOTI_IPS).contains(request.getRemoteAddr())) {
        out.print("접근IP " + request.getRemoteAddr() + " 는 토스페이먼츠 노티전송 IP가 아닙니다");
        return;
    }

    /*
     * EUC-KR → UTF-8 변환
     * 노티 파라미터는 모두 EUC-KR로 전송됩니다. 파라미터를 읽기 전에 요청 인코딩을 지정하면
     * getParameter() 값이 유니코드 문자열(String)로 변환되어, UTF-8 DB·파일·화면에 그대로 쓸 수 있습니다.
     * MS949(CP949)는 EUC-KR을 포함하는 확장 문자셋으로, EUC-KR에 없는 한글(예: 똠, 햏)도 변환됩니다.
     * 반드시 첫 getParameter() 호출보다 먼저 지정해야 합니다.
     */
    request.setCharacterEncoding("MS949");

    /*
     * 공통 결제결과 정보
     */
    String LGD_MSGTYPE          = request.getParameter("msgtype");          // 전문객체타입 (승인 : GMC, 상점관리자 취소 : MMC)
    String LGD_RESPCODE         = request.getParameter("respcode");         // 응답코드 : 0000(성공) 그 외 실패
    String LGD_RESPMSG          = request.getParameter("respmsg");          // 응답메시지
    String LGD_MID              = request.getParameter("mid");              // 상점아이디
    String LGD_OID              = request.getParameter("oid");              // 페이나우비즈 주문번호
    String LGD_AMOUNT           = request.getParameter("amount");           // 결제금액
    String LGD_TID              = request.getParameter("transaction");      // 토스페이먼츠 거래번호
    String LGD_PAYTYPE          = request.getParameter("paytype");          // 결제수단코드 (SC0010 : 카드, SC0030 : 퀵계좌이체, SC0100 : 현금)
    String LGD_PAYDATE          = request.getParameter("paydate");          // 결제일시 (yyyyMMddHHmmss)
    String LGD_HASHDATA2        = request.getParameter("hashdata2");        // 기존 검증값 (MD5) - 전환 기간에만 사용
    String LGD_HASHDATA3        = request.getParameter("hashdata3");        // 검증값 (HMAC-SHA256, 소문자 16진수 64자)
    String LGD_FINANCECODE      = request.getParameter("financecode");      // 결제기관코드 (카드사 코드)
    String LGD_FINANCENAME      = request.getParameter("financename");      // 결제기관명 (카드사명)
    String LGD_FINANCEAUTHNUM   = request.getParameter("authnumber");       // 승인번호 (신용카드, 현금영수증)
    String LGD_CUSTOMPARAM      = request.getParameter("customparam");      // 결제 요청 시 넘긴 예약필드 (reserved1~5 등)

    /*
     * 신용카드 결제결과 정보
     */
    String LGD_CARDNUM          = request.getParameter("cardnumber");       // 카드번호 (마스킹)
    String LGD_CARDINSTALLMONTH = request.getParameter("cardperiod");       // 할부개월
    String LGD_CARDNOINTYN      = request.getParameter("nointerestflag");   // 무이자할부여부 (0 : 일반, 1 : 무이자)
    String LGD_TRANSAMOUNT      = request.getParameter("transamount");      // 거래금액
    String LGD_EXCHANGERATE     = request.getParameter("exchangerate");     // 환율

    /*
     * 구매정보
     */
    String LGD_BUYER            = request.getParameter("buyer");            // 구매자
    String LGD_PRODUCTINFO      = request.getParameter("productinfo");      // 상품명
    String LGD_BUYERID          = request.getParameter("buyerid");          // 구매자 ID
    String LGD_BUYERPHONE       = request.getParameter("buyerphone");       // 구매자 전화번호
    String LGD_BUYEREMAIL       = request.getParameter("buyeremail");       // 구매자 이메일

    /*
     * 취소정보
     */
    String LGD_CANCELDATE       = request.getParameter("cancelDate");       // 취소일시 (취소·예약취소·부분취소 노티에만 있음)
    String LGD_PARTIALREASON    = request.getParameter("partical_reason");  // 부분취소사유
    String LGD_PARTIALAMOUNT    = request.getParameter("partical_amount");  // 부분취소금액 (부분취소 노티에만 있음)

    /*
     * 현금영수증정보
     */
    String LGD_CASH_RECEIPT_USE = request.getParameter("cash_receipt_use"); // 현금영수증 발급종류 (소득공제, 지출증빙)

    /*
     * 2. hashdata3 검증
     *    mertkey는 페이나우비즈 상점관리자에서 확인할 수 있습니다.
     *    토스페이먼츠에서 발급한 mertkey로 반드시 변경해 주시기 바랍니다.
     */
    String LGD_MERTKEY = "";    // mertkey

    boolean isApproval = (LGD_CANCELDATE == null || LGD_CANCELDATE.length() == 0);

    StringBuilder source = new StringBuilder();
    source.append(LGD_TID).append(LGD_MID).append(LGD_OID);
    if (isApproval) {
        // 승인 : transaction + mid + oid + paydate + respcode + amount
        source.append(LGD_PAYDATE).append(LGD_RESPCODE).append(LGD_AMOUNT);
    } else {
        // 취소, 예약취소 : transaction + mid + oid + paytype + respcode
        source.append(LGD_PAYTYPE).append(LGD_RESPCODE);
        if (LGD_PARTIALAMOUNT != null && LGD_PARTIALAMOUNT.length() > 0) {
            // 부분취소 : 맨 뒤에 partical_amount 추가
            source.append(LGD_PARTIALAMOUNT);
        }
    }

    boolean isValid;
    StringBuilder check = new StringBuilder();

    if (LGD_HASHDATA3 != null && LGD_HASHDATA3.length() > 0) {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(LGD_MERTKEY.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        for (byte b : mac.doFinal(source.toString().getBytes(StandardCharsets.UTF_8))) {
            check.append(String.format("%02x", b));     // 소문자 16진수
        }
        isValid = MessageDigest.isEqual(check.toString().getBytes(StandardCharsets.UTF_8),
                                        LGD_HASHDATA3.getBytes(StandardCharsets.UTF_8));
    } else {
        /*
         * [전환 기간] hashdata3가 오지 않는 노티는 기존 hashdata2(MD5)로 검증합니다.
         * 기존 hashdata2 종료 일정(공지 참고) 이후에는 이 분기를 삭제하세요.
         */
        StringBuilder md5Source = new StringBuilder();
        md5Source.append(LGD_TID).append(LGD_MID).append(LGD_OID);
        if (isApproval) {
            md5Source.append(LGD_PAYDATE).append(LGD_RESPCODE).append(LGD_AMOUNT);
        } else {
            md5Source.append(LGD_PAYTYPE).append(LGD_RESPCODE);
        }
        md5Source.append(LGD_MERTKEY);
        for (byte b : MessageDigest.getInstance("MD5").digest(md5Source.toString().getBytes(StandardCharsets.UTF_8))) {
            check.append(String.format("%02x", b));
        }
        isValid = (LGD_HASHDATA2 != null) && MessageDigest.isEqual(check.toString().getBytes(StandardCharsets.UTF_8),
                                                                   LGD_HASHDATA2.getBytes(StandardCharsets.UTF_8));
    }

    /*
     * 3. 상점 처리결과 응답
     *
     * OK   : 상점 처리결과 성공
     * 그 외 : 상점 처리결과 실패
     *
     * ※ 성공 시 "OK" 이외의 문자(공백, 줄바꿈 포함)가 출력되면 실패로 처리되니 주의하시기 바랍니다.
     */
    String resultMSG;

    if (isValid) {      // 검증 성공

        if ("0000".equals(LGD_RESPCODE)) {     // 결제(취소) 성공
            /*
             * 결제(취소) 성공 결과 상점 처리(DB) 부분
             * 같은 노티가 재전송될 수 있으니 transaction 기준으로 중복 처리를 막아 주세요.
             * 상점 처리결과가 정상이면 "OK"
             */
            resultMSG = "OK";
        } else {                                // 결제(취소) 실패
            /*
             * 결제(취소) 실패 결과 상점 처리(DB) 부분
             * 상점 처리결과가 정상이면 "OK"
             */
            resultMSG = "OK";
        }

    } else {            // 검증 실패
        /*
         * 검증 실패 로그를 남겨 주세요.
         */
        resultMSG = "노티 수신 페이지 hashdata 검증에 실패하였습니다.";
    }

    out.print(resultMSG);
%>