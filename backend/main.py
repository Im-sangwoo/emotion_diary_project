from sqlalchemy import create_engine, text

engine = create_engine(
    "postgresql://neondb_owner:npg_5BdnxIN9ymup@ep-winter-art-a14we9pe-pooler.ap-southeast-1.aws.neon.tech/neondb"
)

with engine.connect() as conn:
    print("✅ PostgreSQL 연결 성공!")

    # 현재 스키마의 테이블 목록 확인 (안심용)
    tables = conn.execute(text("""
        SELECT table_name 
        FROM information_schema.tables 
        WHERE table_schema='public'
        ORDER BY table_name
    """))
    print("\n--- TABLES IN public ---")
    for t in tables:
        print("-", t.table_name)

    # 실제 테이블 조회
    print("\n--- USERS ---")
    for row in conn.execute(text("SELECT * FROM users")):
        print(row)

    print("\n--- DIARIES ---")
    for row in conn.execute(text("SELECT * FROM diaries")):
        print(row)