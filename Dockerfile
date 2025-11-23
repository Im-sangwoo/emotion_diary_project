FROM python:3.12

WORKDIR /app

# backend 전체 복사
COPY backend ./backend

# requirements 설치
RUN pip install --no-cache-dir -r backend/requirements.txt

# uvicorn 기본 포트
EXPOSE 8000

# 실행 명령
CMD ["uvicorn", "backend.emotion_api.main:app", "--host", "0.0.0.0", "--port", "8000"]