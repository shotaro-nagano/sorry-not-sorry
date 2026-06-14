// 依存なしの静的サーバー。web/ をそのまま配信し、PC/スマホ(同じWi-Fi)から開けるURLを作る。
// 起動: node web/server.js   停止: Ctrl+C
const http = require("http");
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;            // web/
const PORT = process.env.PORT || 8080;
const TYPES = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8", ".css": "text/css; charset=utf-8",
  ".png": "image/png", ".svg": "image/svg+xml", ".ico": "image/x-icon" };

http.createServer((req, res) => {
  let p = decodeURIComponent((req.url || "/").split("?")[0]);
  if (p === "/" || p === "") p = "/index.html";
  const file = path.normalize(path.join(ROOT, p));
  if (!file.startsWith(ROOT)) { res.writeHead(403); res.end("403"); return; }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" }); res.end("404 Not Found"); return; }
    res.writeHead(200, { "Content-Type": TYPES[path.extname(file).toLowerCase()] || "application/octet-stream",
      "Cache-Control": "no-cache" });
    res.end(data);
  });
}).listen(PORT, "0.0.0.0", () => {
  console.log("SORRY NOT SORRY web prototype serving:");
  console.log("  PC:    http://localhost:" + PORT + "/");
  console.log("  Phone: http://<このPCのLAN IP>:" + PORT + "/  (同じWi-Fi)");
});
