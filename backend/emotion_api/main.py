from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from backend.routers import diaries, emotion
app = FastAPI(title="Emotion Diary API")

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

@app.get("/")
def home():
    return {"message": "Emotion API Running"}

# uvicorn 실행
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("backend.emotion_api.main:app", host="0.0.0.0", port=8000, reload=True)
