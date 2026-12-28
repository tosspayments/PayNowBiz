<%@ Page Language="C#" ContentType="application/json" ResponseEncoding="utf-8" %><script runat="server">
    /*
     * 페이나우비즈 API V2 샘플 - 부분취소 (partCancel)
     */
    protected void Page_Load(object sender, EventArgs e)
    {
        // 요청 평문 (JSON)
        // 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 JSON 라이브러리로 만드세요.
        string json = "{"
            + "\"reqid\":\"" + PaynowBizApi.Reqid() + "\","
            + "\"certkey\":\"" + PaynowBizApi.CERTKEY + "\","
            + "\"type\":\"" + Request.Form["type"] + "\","
            + "\"cancelamount\":\"" + Request.Form["cancelamount"] + "\","
            + "\"cancelreason\":\"" + Request.Form["cancelreason"] + "\","
            + "\"oid\":\"" + Request.Form["oid"] + "\","
            + "\"shop_oid\":\"" + Request.Form["shop_oid"] + "\","
            + "\"tid\":\"" + Request.Form["tid"] + "\""
            + "}";

        // data 암호화(JWE) 후 API 호출
        string result = PaynowBizApi.Call("partCancel", json);

        // 응답 (JSON)
        // 취소 성공은 result.status가 200이고 result.result.code가 0000인 경우입니다.
        // 취소 요청에 이미 쓴 reqid를 다시 보내면 거절됩니다. (취소가 실패한 요청의 reqid는 다시 쓸 수 있습니다)
        Response.Write(result);
    }
</script>