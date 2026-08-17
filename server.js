const http = require('http');

const PORT = process.env.PORT || 3000;

const page = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hello World — Ninja</title>
<style>
  :root { color-scheme: dark; }
  body { margin:0; min-height:100vh; display:grid; place-items:center;
         font-family: ui-sans-serif, system-ui, -apple-system, sans-serif;
         background: radial-gradient(circle at 30% 20%, #1e293b, #020617); color:#e2e8f0; }
  .card { text-align:center; padding:3rem 4rem; border:1px solid #1e293b; border-radius:20px;
          background:rgba(15,23,42,.6); box-shadow:0 20px 60px rgba(0,0,0,.5); }
  h1 { font-size:3rem; margin:0 0 .5rem; }
  p { margin:.25rem 0; color:#94a3b8; }
  code { color:#38bdf8; }
</style>
</head>
<body>
  <div class="card">
    <h1>🥷 Hello, World!</h1>
    <p>Deployed by Ninja on Railway.</p>
    <p><code>status: ok</code></p>
  </div>
</body>
</html>`;

const VERSION = process.env.APP_VERSION || require('./package.json').version;

http.createServer((req, res) => {
  if (req.url === '/version') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ version: VERSION }));
  }
  if (req.url === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    return res.end(JSON.stringify({ status: 'ok' }));
  }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(page);
}).listen(PORT, '0.0.0.0', () => console.log(`listening on ${PORT}`));
