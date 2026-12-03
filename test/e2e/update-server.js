'use strict';
// 自动更新测试用的本地"GitHub"：提供 <dir> 下的文件，每个请求记一行到 <dir>/requests.log，端口写到 <dir>/port
//   node update-server.js <dir>
const http = require('http');
const fs = require('fs');
const path = require('path');
const dir = process.argv[2];
const server = http.createServer((req, res) => {
  const name = decodeURIComponent(req.url.split('?')[0]).replace(/^\/+/, '');
  fs.appendFileSync(path.join(dir, 'requests.log'), `${name} ${req.headers['user-agent'] || ''}\n`);
  const file = path.join(dir, name);
  if (!name || name.includes('..') || !fs.existsSync(file)) {
    res.writeHead(404);
    return res.end('not found');
  }
  res.writeHead(200, { 'Content-Type': name.endsWith('.json') ? 'application/json' : 'application/zip' });
  return fs.createReadStream(file).pipe(res);
});
server.listen(0, '127.0.0.1', () => fs.writeFileSync(path.join(dir, 'port'), String(server.address().port)));
