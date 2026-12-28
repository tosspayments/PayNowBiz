<%@ Page Language="C#" ContentType="text/plain" ResponseEncoding="utf-8" %><script runat="server">
    /*
     * 페이나우비즈 앱투앱(웹투앱) 샘플 - 앱 호출 URL 만들기
     * pay.html에서 받은 값으로 호출 URL을 만들어 돌려줍니다.
     */
    protected void Page_Load(object sender, EventArgs e)
    {
        Response.Write(PaynowBizApp.BuildUrl(Request.Form));
    }
</script>