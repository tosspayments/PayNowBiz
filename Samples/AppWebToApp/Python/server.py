"""
페이나우비즈 앱투앱(웹투앱) 샘플 서버 (Python)

  python server.py  →  http://127.0.0.1:8000/pay.html

 - GET  /pay.html : 요청 화면
 - POST /pay      : 화면(또는 가맹점 앱)에서 받은 값으로 앱 호출 URL을 만들어 돌려줍니다.
가맹점 서비스에 적용할 때는 /pay 처리 부분만 기존 서버(Django, Flask 등)로 옮기면 됩니다.
"""
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qsl

from paynowbiz_app import build_app_url

PORT = 8000
HERE = os.path.dirname(os.path.abspath(__file__))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", "/pay.html"):
            with open(os.path.join(HERE, "pay.html"), "rb") as f:
                self._send(200, "text/html; charset=utf-8", f.read())
        else:
            self._send(404, "text/plain; charset=utf-8", b"")

    def do_POST(self):
        if self.path != "/pay":
            self._send(404, "text/plain; charset=utf-8", b"")
            return
        body = self.rfile.read(int(self.headers.get("Content-Length", 0))).decode("utf-8")
        form = dict(parse_qsl(body, keep_blank_values=True))
        self._send(200, "text/plain; charset=utf-8", build_app_url(form).encode("utf-8"))

    def _send(self, status, content_type, body):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    print("http://127.0.0.1:%d/pay.html" % PORT)
    HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
