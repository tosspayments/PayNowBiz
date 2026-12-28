<%@ Page Language="C#" ContentType="application/json" ResponseEncoding="utf-8" %><script runat="server">
    /*
     * 페이나우비즈 API V2 샘플 - 거래처(고객) 관리 (customer)
     */
    protected void Page_Load(object sender, EventArgs e)
    {
        // 요청 평문 (JSON)
        // 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
        string json = "{"
            + "\"reqid\":\"" + PaynowBizApi.Reqid() + "\","
            + "\"certkey\":\"" + PaynowBizApi.CERTKEY + "\","
            + "\"app2appyn\":\"" + Request.Form["app2appyn"] + "\","
            + "\"list\":[{"
            + "\"userid\":\"" + Request.Form["userid"] + "\","
            + "\"custcode\":\"" + Request.Form["custcode"] + "\","
            + "\"custphone\":\"" + Request.Form["custphone"] + "\","
            + "\"custname\":\"" + Request.Form["custname"] + "\","
            + "\"useyn\":\"" + Request.Form["useyn"] + "\","
            + "\"custaddress1\":\"" + Request.Form["custaddress1"] + "\","
            + "\"custaddress2\":\"" + Request.Form["custaddress2"] + "\","
            + "\"custzip\":\"" + Request.Form["custzip"] + "\","
            + "\"businessno\":\"" + Request.Form["businessno"] + "\","
            + "\"custfax\":\"" + Request.Form["custfax"] + "\","
            + "\"custemail\":\"" + Request.Form["custemail"] + "\","
            + "\"chgcustphone\":\"" + Request.Form["chgcustphone"] + "\","
            + "\"bigo\":\"" + Request.Form["bigo"] + "\""
            + "}]"
            + "}";

        // data 암호화(JWE) 후 API 호출
        string result = PaynowBizApi.Call("customer", json);

        // 응답 (JSON)
        // 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
        // 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
        Response.Write(result);
    }
</script>