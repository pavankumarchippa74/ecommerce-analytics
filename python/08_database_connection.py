
from sqlalchemy import text, Numeric, create_engine

engine = create_engine("postgresql+psycopg2://")


# Test database connection
with engine.connect() as connection:

    result = connection.execute(
        text("SELECT current_database();")
    )

    print("Connected to PostgreSQL successfully!")
    print("Database:", result.scalar())

engine.dispose()
