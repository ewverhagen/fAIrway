"""
Database schema for Fairway AI.
"""

from fairway_ai.database import Database


def create_schema(db: Database) -> None:
    """Create all database tables."""

    # ---------------------------------------------------------
    # Rounds
    # ---------------------------------------------------------

    db.execute("""
    CREATE TABLE IF NOT EXISTS rounds (
        id INTEGER PRIMARY KEY,
        played_at TEXT NOT NULL,
        course TEXT NOT NULL,
        score INTEGER NOT NULL
    );
    """)

    # ---------------------------------------------------------
    # Holes
    # ---------------------------------------------------------

    db.execute("""
    CREATE TABLE IF NOT EXISTS holes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        round_id INTEGER NOT NULL,

        hole INTEGER NOT NULL,

        par INTEGER NOT NULL,

        score INTEGER NOT NULL,

        putts INTEGER NOT NULL,

        UNIQUE(round_id, hole),

        FOREIGN KEY(round_id)
            REFERENCES rounds(id)
    );
    """)

    # ---------------------------------------------------------
    # Shots
    # ---------------------------------------------------------

    db.execute("""
    CREATE TABLE IF NOT EXISTS shots (
        id INTEGER PRIMARY KEY,

        round_id INTEGER NOT NULL,

        hole INTEGER NOT NULL,

        club TEXT NOT NULL,

        distance INTEGER NOT NULL,

        good INTEGER NOT NULL,

        lat_start REAL,

        lon_start REAL,

        lat_end REAL,

        lon_end REAL,

        FOREIGN KEY(round_id)
            REFERENCES rounds(id)
    );
    """)

    db.commit()
