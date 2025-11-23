from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# 반드시 backend.routers 로 import
from backend.routers import diaries, emotion, auth_google

app = FastAPI(title="Emotion Diary API")

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 라우터 등록
app.include_router(diaries.router)
app.include_router(emotion.router)
app.include_router(auth_google.router)

@app.get("/")
def home():
    return {"message": "Emotion API Running"}
