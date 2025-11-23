import os
from dotenv import load_dotenv

# ---- 🔥 backend/.env를 확실하게 로딩하는 코드 추가 ----
BASE_DIR = os.path.dirname(os.path.abspath(__file__))     # backend 경로
ENV_PATH = os.path.join(BASE_DIR, ".env")                 # backend/.env
load_dotenv(ENV_PATH)

# ---- 기존 코드 ----
from emotion_api.database import engine, Base
from models import *

print("📦 PostgreSQL에 테이블 생성 중...")
Base.metadata.create_all(bind=engine)
print("✅ 테이블 생성 완료!")
