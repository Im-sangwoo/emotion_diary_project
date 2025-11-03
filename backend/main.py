from sqlalchemy import create_engine, text

engine = create_engine("postgresql://neondb_owner:npg_5BdnxIN9ymup@ep-winter-art-a14we9pe-pooler.ap-southeast-1.aws.neon.tech/neondb")

with engine.connect() as conn:
    result = conn.execute(text("SELECT * FROM playing_with_neon LIMIT 5"))
    for row in result:
        print(row)
