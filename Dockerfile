FROM python:3.12

WORKDIR /app/backend

COPY backend ./ 

RUN pip install --no-cache-dir -r requirements.txt

EXPOSE 8000

CMD ["uvicorn", "emotion_api.main:app", "--host", "0.0.0.0", "--port", "8000"]
