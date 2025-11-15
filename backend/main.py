from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routers import diaries, emotion


app = FastAPI(title="Emotion Diary API")


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


app.include_router(diaries.router)
app.include_router(emotion.router)


@app.get("/")
def home():
    return {"message": "Backend Running"}