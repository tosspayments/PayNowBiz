<%@ Language="VBScript" CodePage="65001" %><!-- #include file="paynowbiz_api.asp" --><%
'
' 페이나우비즈 API V2 샘플 - 지점 관리 (branch)
'
Dim json, result

' 요청 평문 (JSON)
' 값에 큰따옴표(")나 역슬래시(\)가 들어갈 수 있으면 이스케이프해서 넣으세요.
json = "{" _
    & """reqid"":""" & PNB_Reqid() & """," _
    & """certkey"":""" & PAYNOWBIZ_CERTKEY & """," _
    & """app2appyn"":""" & Request.Form("app2appyn") & """," _
    & """list"":[{" _
    & """branchid"":""" & Request.Form("branchid") & """," _
    & """branchnm"":""" & Request.Form("branchnm") & """," _
    & """userphone"":""" & Request.Form("userphone") & """," _
    & """usernm"":""" & Request.Form("usernm") & """," _
    & """validyn"":""" & Request.Form("validyn") & """," _
    & """userpw"":""" & Request.Form("userpw") & """," _
    & """branchaddress1"":""" & Request.Form("branchaddress1") & """," _
    & """branchaddress2"":""" & Request.Form("branchaddress2") & """," _
    & """branchzip"":""" & Request.Form("branchzip") & """," _
    & """branchtel"":""" & Request.Form("branchtel") & """" _
    & "}]" _
    & "}"

' data 암호화(JWE) 후 API 호출
result = PaynowBizApi("branch", json)

' 응답 (JSON)
' 결과는 result.status로 판단합니다. 200 전건 성공, 202 일부 실패, 201 전건 실패.
' 실패한 항목은 result.result.list에 index(요청 list의 순번, 0부터)와 err로 옵니다.
Response.ContentType = "application/json"
Response.CharSet = "utf-8"
Response.Write result
%>