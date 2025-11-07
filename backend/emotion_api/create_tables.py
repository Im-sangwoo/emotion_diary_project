
from database import engine, Base
from models import *

Base.metadata.create_all(bind=engine)
print("✅ PostgreSQL 테이블이 정상 생성되었습니다!")
