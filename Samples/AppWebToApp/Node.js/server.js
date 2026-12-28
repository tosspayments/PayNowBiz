/*
 * 페이나우비즈 앱투앱(웹투앱) 샘플 서버 (Node.js)
 *
 *   node server.js  →  http://127.0.0.1:3000/pay.html
 *
 *  - GET  /pay.html : 요청 화면
 *  - POST /pay      : 화면(또는 가맹점 앱)에서 받은 값으로 앱 호출 URL을 만들어 돌려줍니다.
 * 가맹점 서비스에 적용할 때는 /pay 처리 부분만 기존 서버(Express 등)로 옮기면 됩니다.
 */
"use strict";
const http = require("http");
const fs = require("fs");
const path = require("path");
const { buildAppUrl } = require("./paynowbiz_app");

const PORT = 3000;

http.createServer((req, res) => {
  if (req.method === "GET" && (req.url === "/" || req.url === "/pay.html")) {
    res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
    res.end(fs.readFileSync(path.join(__dirname, "pay.html")));
    return;
  }
  if (req.method === "POST" && req.url === "/pay") {
    let body = "";
    req.setEncoding("utf8");
    req.on("data", (chunk) => { body += chunk; });
    req.on("end", () => {
      try {
        const input = Object.fromEntries(new URLSearchParams(body));
        res.writeHead(200, { "Content-Type": "text/plain; charset=utf-8" });
        res.end(buildAppUrl(input));
      } catch (e) {
        res.writeHead(500, { "Content-Type": "text/plain; charset=utf-8" });
        res.end("error");
        console.error(e);
      }
    });
    return;
  }
  res.writeHead(404);
  res.end();
}).listen(PORT, "127.0.0.1", () => console.log("http://127.0.0.1:" + PORT + "/pay.html"));
