<%@ Page Language="C#" ContentType="application/json" ResponseEncoding="utf-8" %><script runat="server">
    /*
     * 페이나우비즈 API V2 샘플 - 정산내역 조회 (settlements)
     */
    protected void Page_Load(object sender, EventArgs e)
    {
        // 요청 평문 (JSON)
        // 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
        string json = "{"
            + "\"reqid\":\"" + PaynowBizApi.Reqid() + "\","
            + "\"certkey\":\"" + PaynowBizApi.CERTKEY + "\","
            + "\"startdt\":\"" + Request.Form["startdt"] + "\","
            + "\"enddt\":\"" + Request.Form["enddt"] + "\","
            + "\"oid\":\"" + Request.Form["oid"] + "\","
            + "\"tid\":\"" + Request.Form["tid"] + "\","
            + "\"userid\":\"" + Request.Form["userid"] + "\","
            + "\"shop_oid\":\"" + Request.Form["shop_oid"] + "\""
            + "}";

        // data 암호화(JWE) 후 API 호출
        string result = PaynowBizApi.Call("settlements", json);

        // 응답 (JSON)
        // 결과는 result.status로 판단합니다. 200이면 result.result에 내역이 배열로 옵니다.
        // 한 번에 180일, 1만 건까지 조회합니다.
        Response.Write(result);
    }
</script>