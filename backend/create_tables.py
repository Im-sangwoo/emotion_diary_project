from backend.database import engine, Base
from backend.models import User, Diary

print("📦 PostgreSQL 테이블 생성 중...")
Base.metadata.create_all(bind=engine)
print("✅ 테이블 생성 완료!")
