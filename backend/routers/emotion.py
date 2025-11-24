from fastapi import APIRouter, Depends
from pydantic import BaseModel
import os
from sqlalchemy.orm import Session
from sqlalchemy import func
from datetime import date, datetime, timedelta

from database import get_db
from models import Diary

router = APIRouter(prefix="/emotion")


# ----------------------------
# Request 모델
# ----------------------------
class DiaryCreateRequest(BaseModel):
    user_id: int
    title: str | None = None
    content: str


# ----------------------------
# 데모 감정 분석
# ----------------------------
def simple_emotion_analysis(text: str):
    if any(k in text for k in ["슬프", "우울", "눈물", "힘들"]):
        return "슬픔", 0.92
    elif any(k in text for k in ["기쁘", "행복", "좋았", "웃음", "설렘"]):
        return "기쁨", 0.88
    elif any(k in text for k in ["화나", "짜증", "빡치", "불만", "열받"]):
        return "분노", 0.90
    elif any(k in text for k in ["무서", "두렵", "불안", "걱정"]):
        return "불안", 0.85
    else:
        return "중립", 0.50


# ----------------------------
# 1) 감정 분석 + 일기 저장 API
# ----------------------------
@router.post("/analyze_and_save")
def analyze_and_save(req: DiaryCreateRequest, db: Session = Depends(get_db)):
    content = req.content
    title = req.title or ""

    # 1) 일기 저장 (초기 상태)
    diary = Diary(
        user_id=req.user_id,
        content=content,
        title=title,
        primary_emotion="분석 중",
        score=0.0,
        created_at=datetime.utcnow()
    )
    db.add(diary)
    db.commit()
    db.refresh(diary)

    # 2) 감정 분석
    emotion, score = simple_emotion_analysis(content)

    # 3) 결과 업데이트
    diary.primary_emotion = emotion
    diary.score = score
    db.commit()
    db.refresh(diary)

    return {
        "id": diary.id,
        "primary_emotion": emotion,
        "score": score,
        "content": diary.content,
        "created_at": diary.created_at,
    }


# ----------------------------
# 2) 최근 7일 감정 통계 API
# ----------------------------
@router.get("/stats/weekly")
def get_weekly_emotion_stats(user_id: int, db: Session = Depends(get_db)):
 
    today = date.today()
    start = today - timedelta(days=6)  # 6일 전 ~ 오늘까지 = 7일

    # 해당 유저의 최근 7일 일기들만 조회
    diaries = (
        db.query(Diary)
        .filter(
            Diary.user_id == user_id,
            func.date(Diary.created_at) >= start
        )
        .order_by(Diary.created_at.asc())
        .all()
    )

    # 일기 없으면 빈 배열들 반환
    if not diaries:
        return {
            "days": [],
            "emotions": [],
            "scores": [],
        }

    days = []
    emotions = []
    scores = []

    for d in diaries:
        days.append(d.created_at.strftime("%Y-%m-%d"))
        emotions.append(d.primary_emotion or "분석 전")
        # score가 None인 경우(예전 데이터, 분석 전 등) 0.0으로 처리
        scores.append(float(d.score) if d.score is not None else 0.0)

    return {
        "days": days,
        "emotions": emotions,
        "scores": scores,
    }
