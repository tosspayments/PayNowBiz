<?php
    // 경고·오류 문구가 출력되면 "OK" 응답이 깨지므로 화면 출력을 끕니다. (로그로 확인하세요)
    ini_set("display_errors", "Off");

    /*
     * [페이나우비즈 노티 수신 페이지] v1.1.0
     *
     * 1) 노티 전송 IP 확인 : 토스페이먼츠 노티 전송 IP가 아니면 처리하지 않습니다.
     * 2) hashdata3 검증    : 위변조 방지를 위해 반드시 적용해야 합니다. (HMAC-SHA256)
     * 3) 처리 결과 응답    : 정상 처리 시 "OK" 두 글자만 출력합니다.
     *
     * - 노티 파라미터는 EUC-KR로 URL 인코딩되어 전송됩니다. 수신 후 모든 파라미터를 UTF-8로 변환합니다.
     * - PHP 5.6 이상
     */

    /*
     * 1. 노티 전송 IP 확인
     *    로드밸런서·프록시 뒤에 있으면 REMOTE_ADDR이 프록시 IP가 됩니다.
     *    이 경우 프록시가 넘겨주는 원래 IP(예: X-Forwarded-For)를 쓰되, 그 프록시에서 설정한 값만 신뢰하세요.
     */
    $NOTI_IPS = array(
        "203.233.124.59", "203.233.124.98",
        "115.92.221.121", "115.92.221.122", "115.92.221.123", "115.92.221.125", "115.92.221.126", "115.92.221.127",
        "3.36.173.151", "3.38.81.32", "13.124.108.35", "13.124.18.147"
    );

    if (!in_array($_SERVER["REMOTE_ADDR"], $NOTI_IPS, true)) {
        echo "접근IP ".$_SERVER["REMOTE_ADDR"]." 는 토스페이먼츠 노티전송 IP가 아닙니다";
        exit;
    }

    /*
     * EUC-KR → UTF-8 변환
     * 노티 파라미터는 모두 EUC-KR로 전송되므로, $_POST 값은 EUC-KR 바이트 그대로입니다.
     * respmsg, productinfo, financename 등 한글 값을 UTF-8로 쓰기 위해 모든 파라미터를 변환합니다.
     * CP949는 EUC-KR을 포함하는 확장 문자셋으로, EUC-KR에 없는 한글(예: 똠, 햏)도 변환됩니다.
     * 영문·숫자 값은 변환해도 바뀌지 않으므로 hashdata3 검증 결과에는 영향이 없습니다.
     */
    foreach ($_POST as $key => $value) {
        $_POST[$key] = iconv("CP949", "UTF-8", $value);
    }

    /*
     * 공통 결제결과 정보
     */
    $LGD_MSGTYPE            = $_POST["msgtype"];            // 전문객체타입 (승인 : GMC, 상점관리자 취소 : MMC)
    $LGD_RESPCODE           = $_POST["respcode"];           // 응답코드 : 0000(성공) 그 외 실패
    $LGD_RESPMSG            = $_POST["respmsg"];            // 응답메시지
    $LGD_MID                = $_POST["mid"];                // 상점아이디
    $LGD_OID                = $_POST["oid"];                // 페이나우비즈 주문번호
    $LGD_AMOUNT             = $_POST["amount"];             // 결제금액
    $LGD_TID                = $_POST["transaction"];        // 토스페이먼츠 거래번호
    $LGD_PAYTYPE            = $_POST["paytype"];            // 결제수단코드 (SC0010 : 카드, SC0030 : 퀵계좌이체, SC0100 : 현금)
    $LGD_PAYDATE            = $_POST["paydate"];            // 결제일시 (yyyyMMddHHmmss)
    $LGD_HASHDATA2          = $_POST["hashdata2"];          // 기존 검증값 (MD5) - 전환 기간에만 사용
    $LGD_HASHDATA3          = $_POST["hashdata3"];          // 검증값 (HMAC-SHA256, 소문자 16진수 64자)
    $LGD_FINANCECODE        = $_POST["financecode"];        // 결제기관코드 (카드사 코드)
    $LGD_FINANCENAME        = $_POST["financename"];        // 결제기관명 (카드사명)
    $LGD_FINANCEAUTHNUM     = $_POST["authnumber"];         // 승인번호 (신용카드, 현금영수증)
    $LGD_CUSTOMPARAM        = $_POST["customparam"];        // 결제 요청 시 넘긴 예약필드 (reserved1~5 등)

    /*
     * 신용카드 결제결과 정보
     */
    $LGD_CARDNUM            = $_POST["cardnumber"];         // 카드번호 (마스킹)
    $LGD_CARDINSTALLMONTH   = $_POST["cardperiod"];         // 할부개월
    $LGD_CARDNOINTYN        = $_POST["nointerestflag"];     // 무이자할부여부 (0 : 일반, 1 : 무이자)
    $LGD_TRANSAMOUNT        = $_POST["transamount"];        // 거래금액
    $LGD_EXCHANGERATE       = $_POST["exchangerate"];       // 환율

    /*
     * 구매정보
     */
    $LGD_BUYER              = $_POST["buyer"];              // 구매자
    $LGD_PRODUCTINFO        = $_POST["productinfo"];        // 상품명
    $LGD_BUYERID            = $_POST["buyerid"];            // 구매자 ID
    $LGD_BUYERPHONE         = $_POST["buyerphone"];         // 구매자 전화번호
    $LGD_BUYEREMAIL         = $_POST["buyeremail"];         // 구매자 이메일

    /*
     * 취소정보
     */
    $LGD_CANCELDATE         = $_POST["cancelDate"];         // 취소일시 (취소·예약취소·부분취소 노티에만 있음)
    $LGD_PARTIALREASON      = $_POST["partical_reason"];    // 부분취소사유
    $LGD_PARTIALAMOUNT      = $_POST["partical_amount"];    // 부분취소금액 (부분취소 노티에만 있음)

    /*
     * 현금영수증정보
     */
    $LGD_CASH_RECEIPT_USE   = $_POST["cash_receipt_use"];   // 현금영수증 발급종류 (소득공제, 지출증빙)

    /*
     * 2. hashdata3 검증
     *    mertkey는 페이나우비즈 상점관리자에서 확인할 수 있습니다.
     *    토스페이먼츠에서 발급한 mertkey로 반드시 변경해 주시기 바랍니다.
     */
    $LGD_MERTKEY = "";      // mertkey

    if (empty($LGD_CANCELDATE)) {
        // 승인 : transaction + mid + oid + paydate + respcode + amount
        $source = $LGD_TID . $LGD_MID . $LGD_OID . $LGD_PAYDATE . $LGD_RESPCODE . $LGD_AMOUNT;
    } else {
        // 취소, 예약취소 : transaction + mid + oid + paytype + respcode
        $source = $LGD_TID . $LGD_MID . $LGD_OID . $LGD_PAYTYPE . $LGD_RESPCODE;
        if (!empty($LGD_PARTIALAMOUNT)) {
            // 부분취소 : 맨 뒤에 partical_amount 추가
            $source .= $LGD_PARTIALAMOUNT;
        }
    }

    if (!empty($LGD_HASHDATA3)) {
        $LGD_HASHDATA_CHECK = hash_hmac("sha256", $source, $LGD_MERTKEY);       // 소문자 16진수
        $isValid = hash_equals($LGD_HASHDATA_CHECK, $LGD_HASHDATA3);
    } else {
        /*
         * [전환 기간] hashdata3가 오지 않는 노티는 기존 hashdata2(MD5)로 검증합니다.
         * 기존 hashdata2 종료 일정(공지 참고) 이후에는 이 분기를 삭제하세요.
         */
        if (empty($LGD_CANCELDATE)) {
            $LGD_HASHDATA_CHECK = md5($LGD_TID . $LGD_MID . $LGD_OID . $LGD_PAYDATE . $LGD_RESPCODE . $LGD_AMOUNT . $LGD_MERTKEY);
        } else {
            $LGD_HASHDATA_CHECK = md5($LGD_TID . $LGD_MID . $LGD_OID . $LGD_PAYTYPE . $LGD_RESPCODE . $LGD_MERTKEY);
        }
        $isValid = hash_equals($LGD_HASHDATA_CHECK, (string)$LGD_HASHDATA2);
    }

    /*
     * 3. 상점 처리결과 응답
     *
     * OK   : 상점 처리결과 성공
     * 그 외 : 상점 처리결과 실패
     *
     * ※ 성공 시 "OK" 이외의 문자(공백, 줄바꿈 포함)가 출력되면 실패로 처리되니 주의하시기 바랍니다.
     */
    if ($isValid) {     // 검증 성공

        if ($LGD_RESPCODE == "0000") {     // 결제(취소) 성공
            /*
             * 결제(취소) 성공 결과 상점 처리(DB) 부분
             * 같은 노티가 재전송될 수 있으니 transaction 기준으로 중복 처리를 막아 주세요.
             * 상점 처리결과가 정상이면 "OK"
             */
            $resultMSG = "OK";
        } else {                            // 결제(취소) 실패
            /*
             * 결제(취소) 실패 결과 상점 처리(DB) 부분
             * 상점 처리결과가 정상이면 "OK"
             */
            $resultMSG = "OK";
        }

    } else {            // 검증 실패
        /*
         * 검증 실패 로그를 남겨 주세요.
         */
        $resultMSG = "노티 수신 페이지 hashdata 검증에 실패하였습니다.";
    }

    echo $resultMSG;
    exit;
?>
