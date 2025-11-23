FROM python:3.12

WORKDIR /app

# backend 전체 복사
COPY backend /app/backend

# requirements 설치
RUN pip install --no-cache-dir -r /app/backend/requirements.txt

# uvicorn 실행
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "8000"]
