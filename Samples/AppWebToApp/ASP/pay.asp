<%@ Language="VBScript" CodePage="65001" %><!-- #include file="paynowbiz_app.asp" --><%
'
' 페이나우비즈 앱투앱(웹투앱) 샘플 - 앱 호출 URL 만들기
' pay.html에서 받은 값으로 호출 URL을 만들어 돌려줍니다.
'
Dim input, key
Set input = Server.CreateObject("Scripting.Dictionary")
For Each key In Request.Form
    input(key) = CStr(Request.Form(key))
Next

Response.ContentType = "text/plain"
Response.CharSet = "utf-8"
Response.Write PNB_AppUrl(input, PAYNOWBIZ_MERTID, PAYNOWBIZ_CERTKEY)
%>