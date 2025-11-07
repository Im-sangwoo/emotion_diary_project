from emotion_api.database import engine, Base
from models import *

print("📦 PostgreSQL에 테이블 생성 중...")
Base.metadata.create_all(bind=engine)
print("✅ 테이블 생성 완료!")