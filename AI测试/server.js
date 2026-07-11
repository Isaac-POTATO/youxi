// 🎥 统一本地 HTTP 服务器 — 服务全身追踪 + 虚拟角色替换
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 8080;
const ROOT = path.join(__dirname, '..');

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
  const rawPath = req.url.split('?')[0];
  let urlPath;
  try { urlPath = decodeURIComponent(rawPath); } catch(e) { urlPath = rawPath; }

  // 默认页面 → 导航页
  let filePath;
  if (urlPath === '/') {
    filePath = path.join(ROOT, 'AI测试', 'index.html');
  } else {
    filePath = path.join(ROOT, urlPath);
  }

  // 安全检查：防止目录遍历
  const resolved = path.resolve(filePath);
  if (!resolved.startsWith(ROOT)) {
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
  console.log('');
  console.log('  ╔══════════════════════════════════════════════╗');
  console.log('  ║     🎥 视觉测试 — 统一服务器已启动          ║');
  console.log('  ╚══════════════════════════════════════════════╝');
  console.log('');
  console.log(`  🌐 导航页:    http://localhost:${PORT}/`);
  console.log(`  🧍 全身追踪:  http://localhost:${PORT}/全身追踪/full-body-tracking.html`);
  console.log(`  🎭 虚拟角色:  http://localhost:${PORT}/AI测试/🎭 虚拟角色替换 — 图片角色实时驱动.html`);
  console.log('');
  console.log('  ⏎ 按 Ctrl+C 停止服务器');
  console.log('');
});
