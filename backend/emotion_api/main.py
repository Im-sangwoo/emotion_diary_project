from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# 반드시 backend 패키지 기준으로 import!
from emotion_api.routers import diaries, emotion, auth_google

app = FastAPI(title="Emotion Diary API")

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(diaries.router)
app.include_router(emotion.router)
app.include_router(auth_google.router)

@app.get("/")
def home():
    return {"message": "Emotion API Running"}

import logging

@app.on_event("startup")
def debug_routes():
    logging.warning("📌 Registered Routes:")
    for route in app.routes:
        logging.warning(f" - {route.path}  ({route.name})")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)