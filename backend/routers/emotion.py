from fastapi import APIRouter
from schemas.emotion import EmotionAnalyze
from modelmain import predict_emotion


router = APIRouter()


@router.post("/emotion/analyze")
def analyze_emotion(req: EmotionAnalyze):
    emotion = predict_emotion(req.content)
    return {"emotion": emotion}