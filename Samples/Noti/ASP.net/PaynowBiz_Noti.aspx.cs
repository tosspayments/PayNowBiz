using System;
using System.Security.Cryptography;
using System.Text;

public partial class PaynowBiz_Noti : System.Web.UI.Page
{
    /*
     * [페이나우비즈 노티 수신 페이지] v1.1.0
     *
     * 1) 노티 전송 IP 확인 : 토스페이먼츠 노티 전송 IP가 아니면 처리하지 않습니다.
     * 2) hashdata3 검증    : 위변조 방지를 위해 반드시 적용해야 합니다. (HMAC-SHA256)
     * 3) 처리 결과 응답    : 정상 처리 시 "OK" 두 글자만 출력합니다.
     *
     * - .NET Framework 2.0 이상
     * - PaynowBiz_Noti.aspx 파일 끝에 줄바꿈이 있으면 "OK" 뒤에 붙어 출력되니 주의하세요.
     */

    // 노티 전송 IP
    private static readonly string[] NOTI_IPS = {
        "203.233.124.59", "203.233.124.98",
        "115.92.221.121", "115.92.221.122", "115.92.221.123", "115.92.221.125", "115.92.221.126", "115.92.221.127",
        "3.36.173.151", "3.38.81.32", "13.124.108.35", "13.124.18.147"
    };

    protected void Page_Load(object sender, EventArgs e)
    {
        /*
         * 1. 노티 전송 IP 확인
         *    로드밸런서·프록시 뒤에 있으면 UserHostAddress가 프록시 IP가 됩니다.
         *    이 경우 프록시가 넘겨주는 원래 IP(예: X-Forwarded-For)를 쓰되, 그 프록시에서 설정한 값만 신뢰하세요.
         */
        if (Array.IndexOf(NOTI_IPS, Request.UserHostAddress) < 0)
        {
            Response.Write("접근IP " + Request.UserHostAddress + " 는 토스페이먼츠 노티전송 IP가 아닙니다");
            Response.End();
        }

        /*
         * EUC-KR → UTF-8 변환
         * 노티 파라미터는 모두 EUC-KR로 전송됩니다. Request.Form을 읽기 전에 요청 인코딩을 지정하면
         * Request.Form 값이 유니코드 문자열(string)로 변환되어, UTF-8 DB·파일·화면에 그대로 쓸 수 있습니다.
         * 949(CP949)는 EUC-KR을 포함하는 확장 문자셋으로, EUC-KR에 없는 한글(예: 똠, 햏)도 변환됩니다.
         * 반드시 첫 Request.Form 접근보다 먼저 지정해야 합니다.
         */
        Request.ContentEncoding = Encoding.GetEncoding(949);
        Response.ContentEncoding = Encoding.UTF8;      // 응답은 UTF-8

        /*
         * 공통 결제결과 정보
         */
        string LGD_MSGTYPE          = Request.Form["msgtype"];          // 전문객체타입 (승인 : GMC, 상점관리자 취소 : MMC)
        string LGD_RESPCODE         = Request.Form["respcode"];         // 응답코드 : 0000(성공) 그 외 실패
        string LGD_RESPMSG          = Request.Form["respmsg"];          // 응답메시지
        string LGD_MID              = Request.Form["mid"];              // 상점아이디
        string LGD_OID              = Request.Form["oid"];              // 페이나우비즈 주문번호
        string LGD_AMOUNT           = Request.Form["amount"];           // 결제금액
        string LGD_TID              = Request.Form["transaction"];      // 토스페이먼츠 거래번호
        string LGD_PAYTYPE          = Request.Form["paytype"];          // 결제수단코드 (SC0010 : 카드, SC0030 : 퀵계좌이체, SC0100 : 현금)
        string LGD_PAYDATE          = Request.Form["paydate"];          // 결제일시 (yyyyMMddHHmmss)
        string LGD_HASHDATA2        = Request.Form["hashdata2"];        // 기존 검증값 (MD5) - 전환 기간에만 사용
        string LGD_HASHDATA3        = Request.Form["hashdata3"];        // 검증값 (HMAC-SHA256, 소문자 16진수 64자)
        string LGD_FINANCECODE      = Request.Form["financecode"];      // 결제기관코드 (카드사 코드)
        string LGD_FINANCENAME      = Request.Form["financename"];      // 결제기관명 (카드사명)
        string LGD_FINANCEAUTHNUM   = Request.Form["authnumber"];       // 승인번호 (신용카드, 현금영수증)
        string LGD_CUSTOMPARAM      = Request.Form["customparam"];      // 결제 요청 시 넘긴 예약필드 (reserved1~5 등)

        /*
         * 신용카드 결제결과 정보
         */
        string LGD_CARDNUM          = Request.Form["cardnumber"];       // 카드번호 (마스킹)
        string LGD_CARDINSTALLMONTH = Request.Form["cardperiod"];       // 할부개월
        string LGD_CARDNOINTYN      = Request.Form["nointerestflag"];   // 무이자할부여부 (0 : 일반, 1 : 무이자)
        string LGD_TRANSAMOUNT      = Request.Form["transamount"];      // 거래금액
        string LGD_EXCHANGERATE     = Request.Form["exchangerate"];     // 환율

        /*
         * 구매정보
         */
        string LGD_BUYER            = Request.Form["buyer"];            // 구매자
        string LGD_PRODUCTINFO      = Request.Form["productinfo"];      // 상품명
        string LGD_BUYERID          = Request.Form["buyerid"];          // 구매자 ID
        string LGD_BUYERPHONE       = Request.Form["buyerphone"];       // 구매자 전화번호
        string LGD_BUYEREMAIL       = Request.Form["buyeremail"];       // 구매자 이메일

        /*
         * 취소정보
         */
        string LGD_CANCELDATE       = Request.Form["cancelDate"];       // 취소일시 (취소·예약취소·부분취소 노티에만 있음)
        string LGD_PARTIALREASON    = Request.Form["partical_reason"];  // 부분취소사유
        string LGD_PARTIALAMOUNT    = Request.Form["partical_amount"];  // 부분취소금액 (부분취소 노티에만 있음)

        /*
         * 현금영수증정보
         */
        string LGD_CASH_RECEIPT_USE = Request.Form["cash_receipt_use"]; // 현금영수증 발급종류 (소득공제, 지출증빙)

        /*
         * 2. hashdata3 검증
         *    mertkey는 페이나우비즈 상점관리자에서 확인할 수 있습니다.
         *    토스페이먼츠에서 발급한 mertkey로 반드시 변경해 주시기 바랍니다.
         */
        string LGD_MERTKEY = "";    // mertkey

        bool isApproval = string.IsNullOrEmpty(LGD_CANCELDATE);
        string source;

        if (isApproval)
        {
            // 승인 : transaction + mid + oid + paydate + respcode + amount
            source = LGD_TID + LGD_MID + LGD_OID + LGD_PAYDATE + LGD_RESPCODE + LGD_AMOUNT;
        }
        else
        {
            // 취소, 예약취소 : transaction + mid + oid + paytype + respcode
            source = LGD_TID + LGD_MID + LGD_OID + LGD_PAYTYPE + LGD_RESPCODE;
            if (!string.IsNullOrEmpty(LGD_PARTIALAMOUNT))
            {
                // 부분취소 : 맨 뒤에 partical_amount 추가
                source += LGD_PARTIALAMOUNT;
            }
        }

        bool isValid;
        StringBuilder check = new StringBuilder();

        if (!string.IsNullOrEmpty(LGD_HASHDATA3))
        {
            HMACSHA256 hmac = new HMACSHA256(Encoding.UTF8.GetBytes(LGD_MERTKEY));
            foreach (byte b in hmac.ComputeHash(Encoding.UTF8.GetBytes(source)))
            {
                check.Append(b.ToString("x2"));     // 소문자 16진수
            }
            isValid = string.Equals(check.ToString(), LGD_HASHDATA3, StringComparison.Ordinal);
        }
        else
        {
            /*
             * [전환 기간] hashdata3가 오지 않는 노티는 기존 hashdata2(MD5)로 검증합니다.
             * 기존 hashdata2 종료 일정(공지 참고) 이후에는 이 분기를 삭제하세요.
             */
            string md5Source = isApproval
                ? LGD_TID + LGD_MID + LGD_OID + LGD_PAYDATE + LGD_RESPCODE + LGD_AMOUNT + LGD_MERTKEY
                : LGD_TID + LGD_MID + LGD_OID + LGD_PAYTYPE + LGD_RESPCODE + LGD_MERTKEY;
            MD5 md5 = MD5.Create();
            foreach (byte b in md5.ComputeHash(Encoding.UTF8.GetBytes(md5Source)))
            {
                check.Append(b.ToString("x2"));
            }
            isValid = string.Equals(check.ToString(), LGD_HASHDATA2, StringComparison.Ordinal);
        }

        /*
         * 3. 상점 처리결과 응답
         *
         * OK   : 상점 처리결과 성공
         * 그 외 : 상점 처리결과 실패
         *
         * ※ 성공 시 "OK" 이외의 문자(공백, 줄바꿈 포함)가 출력되면 실패로 처리되니 주의하시기 바랍니다.
         */
        string resultMSG;

        if (isValid)        // 검증 성공
        {
            if ("0000".Equals(LGD_RESPCODE))    // 결제(취소) 성공
            {
                /*
                 * 결제(취소) 성공 결과 상점 처리(DB) 부분
                 * 같은 노티가 재전송될 수 있으니 transaction 기준으로 중복 처리를 막아 주세요.
                 * 상점 처리결과가 정상이면 "OK"
                 */
                resultMSG = "OK";
            }
            else                                // 결제(취소) 실패
            {
                /*
                 * 결제(취소) 실패 결과 상점 처리(DB) 부분
                 * 상점 처리결과가 정상이면 "OK"
                 */
                resultMSG = "OK";
            }
        }
        else                // 검증 실패
        {
            /*
             * 검증 실패 로그를 남겨 주세요.
             */
            resultMSG = "노티 수신 페이지 hashdata 검증에 실패하였습니다.";
        }

        Response.Write(resultMSG);
    }
}
