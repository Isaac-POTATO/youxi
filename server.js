// 简易本地 HTTP 服务器 - 用于测试 full-body-tracking.html
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 8080;
const ROOT = __dirname;

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js':   'application/javascript',
  '.wasm': 'application/wasm',
  '.data': 'application/octet-stream',
  '.tflite': 'application/octet-stream',
  '.binarypb': 'application/octet-stream',
  '.css':  'text/css',
  '.json': 'application/json',
  '.png':  'image/png',
  '.jpg':  'image/jpeg',
  '.svg':  'image/svg+xml',
};

const server = http.createServer((req, res) => {
  const urlPath = req.url.split('?')[0];
  let filePath = path.join(ROOT, req.url === '/' ? 'full-body-tracking.html' : urlPath);

  // Security: prevent directory traversal
  if (!filePath.startsWith(ROOT)) {
    console.log(`[403] ${urlPath}`);
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }

  const ext = path.extname(filePath);
  const mime = MIME[ext] || 'text/plain';

  fs.readFile(filePath, (err, data) => {
    if (err) {
      console.log(`[404] ${urlPath}`);
      res.writeHead(404);
      res.end('Not Found');
      return;
    }
    const size = data.length;
    const sizeStr = size > 1024*1024 ? `${(size/(1024*1024)).toFixed(1)}MB` : size > 1024 ? `${(size/1024).toFixed(1)}KB` : `${size}B`;
    console.log(`[200] ${urlPath} (${sizeStr})`);
    res.writeHead(200, {
      'Content-Type': mime,
      'Access-Control-Allow-Origin': '*',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
    });
    res.end(data);
  });
});

server.listen(PORT, () => {
  console.log(`✅ 服务器已启动: http://localhost:${PORT}/`);
  console.log(`📁 根目录: ${ROOT}`);
  console.log(`🔗 打开: http://localhost:${PORT}/full-body-tracking.html`);
  console.log(`⏎ 按 Ctrl+C 停止服务器`);
});
