<%@ Page Language="C#" ContentType="application/json" ResponseEncoding="utf-8" %><script runat="server">
    /*
     * 페이나우비즈 API V2 샘플 - 상품 관리 (goods)
     */
    protected void Page_Load(object sender, EventArgs e)
    {
        // 요청 평문 (JSON)
        // 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
        string json = "{"
            + "\"reqid\":\"" + PaynowBizApi.Reqid() + "\","
            + "\"certkey\":\"" + PaynowBizApi.CERTKEY + "\","
            + "\"list\":[{"
            + "\"no\":\"" + Request.Form["no"] + "\","
            + "\"name\":\"" + Request.Form["name"] + "\","
            + "\"price\":\"" + Request.Form["price"] + "\","
            + "\"visible\":\"" + Request.Form["visible"] + "\","
            + "\"taxfree\":\"" + Request.Form["taxfree"] + "\","
            + "\"group1\":\"" + Request.Form["group1"] + "\","
            + "\"group2\":\"" + Request.Form["group2"] + "\","
            + "\"group3\":\"" + Request.Form["group3"] + "\","
            + "\"medictype\":\"" + Request.Form["medictype"] + "\""
            + "}]"
            + "}";

        // data 암호화(JWE) 후 API 호출
        string result = PaynowBizApi.Call("goods", json);

        // 응답 (JSON)
        // 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
        // 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
        Response.Write(result);
    }
</script>