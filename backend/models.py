# models.py
from sqlalchemy import Column, Integer, String, Text, JSON, ForeignKey, TIMESTAMP, func
from sqlalchemy.orm import relationship
from emotion_api.database import Base


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    email = Column(String(255), nullable=False, unique=True)
    profile_image = Column(Text)
    created_at = Column(TIMESTAMP(timezone=True), server_default=func.now())
    last_login = Column(TIMESTAMP(timezone=True))

    # diaries와의 관계 설정 (1:N)
    diaries = relationship("Diary", back_populates="user", cascade="all, delete")


class Diary(Base):
    __tablename__ = "diaries"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    title = Column(String(200), nullable=False)
    content = Column(Text, nullable=False)
    emotions = Column(JSON)  # {"happiness":0.8, "sadness":0.1, ...}
    score = Column(JSON)     # {"score": 85}
    primary_emotion = Column(String(50))
    ai_feedback = Column(Text)
    created_at = Column(TIMESTAMP(timezone=True), server_default=func.now())

    # users 테이블과 연결
    user = relationship("User", back_populates="diaries")