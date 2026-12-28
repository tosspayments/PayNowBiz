<%@ Language="VBScript" CodePage="65001" %><!-- #include file="paynowbiz_api.asp" --><%
'
' 페이나우비즈 API V2 샘플 - 정산내역 조회 (settlements)
'
Dim json, result

' 요청 평문 (JSON)
' 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 이스케이프해서 넣으세요.
json = "{" _
    & """reqid"":""" & PNB_Reqid() & """," _
    & """certkey"":""" & PAYNOWBIZ_CERTKEY & """," _
    & """startdt"":""" & Request.Form("startdt") & """," _
    & """enddt"":""" & Request.Form("enddt") & """," _
    & """oid"":""" & Request.Form("oid") & """," _
    & """tid"":""" & Request.Form("tid") & """," _
    & """userid"":""" & Request.Form("userid") & """," _
    & """shop_oid"":""" & Request.Form("shop_oid") & """" _
    & "}"

' data 암호화(JWE) 후 API 호출
result = PaynowBizApi("settlements", json)

' 응답 (JSON)
' 결과는 result.status로 판단합니다. 200이면 result.result에 내역이 배열로 옵니다.
' 한 번에 180일, 1만 건까지 조회합니다.
Response.ContentType = "application/json"
Response.CharSet = "utf-8"
Response.Write result
%>