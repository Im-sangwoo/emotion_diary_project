// 프록시 서버 설정 (개발용)
const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const path = require('path');

const app = express();

// 정적 파일 서빙
app.use(express.static(path.join(__dirname, '../build/web')));

// API 프록시 설정
app.use('/api', createProxyMiddleware({
  target: 'https://obscuredly-trypanosomic-adah.ngrok-free.dev',
  changeOrigin: true,
  pathRewrite: {
    '^/api': '/api'
  },
  onProxyReq: (proxyReq, req, res) => {
    proxyReq.setHeader('ngrok-skip-browser-warning', 'true');
  }
}));

// 모든 라우트를 index.html로 리다이렉트 (SPA)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, '../build/web/index.html'));
});

const port = process.env.PORT || 3000;
app.listen(port, () => {
  console.log(`🚀 프록시 서버가 포트 ${port}에서 실행 중입니다`);
  console.log(`📱 앱 주소: http://localhost:${port}`);
});