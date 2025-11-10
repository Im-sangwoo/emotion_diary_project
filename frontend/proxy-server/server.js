const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = 3000;

// CORS 설정
app.use(cors({
  origin: '*',
  credentials: true
}));

// API 프록시 설정
const apiProxy = createProxyMiddleware('/api', {
  target: 'https://obscuredly-trypanosomic-adah.ngrok-free.dev',
  changeOrigin: true,
  secure: true,
  onProxyReq: (proxyReq, req, res) => {
    // ngrok 경고 건너뛰기
    proxyReq.setHeader('ngrok-skip-browser-warning', 'true');
    console.log(`🔄 Proxy: ${req.method} ${req.url} -> ${proxyReq.getHeader('host')}${proxyReq.path}`);
  },
  onProxyRes: (proxyRes, req, res) => {
    // CORS 헤더 추가
    proxyRes.headers['Access-Control-Allow-Origin'] = '*';
    proxyRes.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS';
    proxyRes.headers['Access-Control-Allow-Headers'] = 'Content-Type, Authorization, ngrok-skip-browser-warning';
    console.log(`✅ Response: ${proxyRes.statusCode} for ${req.url}`);
  },
  onError: (err, req, res) => {
    console.error('❌ Proxy Error:', err.message);
    res.status(500).json({ error: 'Proxy Error', message: err.message });
  }
});

app.use('/api', apiProxy);

// Flutter 웹 빌드 파일 서빙 (프로덕션용)
const webBuildPath = path.join(__dirname, '../build/web');
app.use(express.static(webBuildPath));

// SPA 라우팅 지원
app.get('*', (req, res) => {
  if (req.url.startsWith('/api')) {
    return; // API 요청은 프록시에서 처리
  }
  res.sendFile(path.join(webBuildPath, 'index.html'));
});

app.listen(PORT, () => {
  console.log(`🚀 프록시 서버가 http://localhost:${PORT}에서 실행 중입니다`);
  console.log(`📡 API 프록시: /api/* -> https://obscuredly-trypanosomic-adah.ngrok-free.dev/api/*`);
  console.log(`📱 Flutter 앱: http://localhost:${PORT}`);
  console.log(`\n사용 방법:`);
  console.log(`1. Flutter 웹 빌드: flutter build web`);
  console.log(`2. 이 서버 실행: npm start`);
  console.log(`3. 브라우저에서 http://localhost:3000 열기`);
});