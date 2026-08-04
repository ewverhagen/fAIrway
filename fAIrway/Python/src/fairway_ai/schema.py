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

    # ---------------------------------------------------------
    # Course Ratings
    # ---------------------------------------------------------
    #
    # Course Rating / Slope Rating per course, used by handicap.py and
    # stableford.py. Previously a hardcoded dict in handicap.py — moved
    # here so Settings can let the player add/correct these themselves
    # instead of needing a code change every time.
    #

    db.execute("""
    CREATE TABLE IF NOT EXISTS course_ratings (
        course TEXT PRIMARY KEY,

        course_rating REAL NOT NULL,

        slope_rating INTEGER NOT NULL,

        rating_basis_holes INTEGER NOT NULL,

        note TEXT
    );
    """)

    db.commit()


# ---------------------------------------------------------
# Course Ratings Seed
# ---------------------------------------------------------
#
# The 7 courses researched by hand before this table existed — Course
# Rating / Slope Rating sourced from GolfPass, 18Birdies, Wikipedia, and
# club sites (see the fAIrway project history for the research behind
# each one). Only runs if the table is empty, so it never overwrites
# anything the player has since added or corrected via Settings.
#

_SEED_COURSE_RATINGS = [

    (
        "Amelisweerd", 70.0, 129, 18,
        "Slope confirmed for the 18-hole main course (GolfPass). Course "
        "rating is a rough estimate — not directly confirmed from a "
        "public source; verify against the club's current scorecard if "
        "precision matters.",
    ),

    (
        "Krommerijn", 69.7, 125, 18,
        "Men's yellow tees (Wikipedia / BunnikSamen); this club's "
        "official rating is quoted for the 9-hole loop played twice "
        "(par 70 total). GolfPass separately lists slope as 130 for "
        "this course — small discrepancies like this happen when "
        "ratings are re-certified over time.",
    ),

    (
        "Nieuwegeinse Golfclub zonder hazards", 69.4, 136, 18,
        "Course now trades as 'De Utrechtse'. Rating/slope from "
        "GolfPass, men's tees, for the 9-hole loop played twice (quoted "
        "there as a par-70 'Championship Course'). The 'zonder "
        "hazards' suffix is just how this course name comes out of "
        "Golf4Watch's own parsing — confirmed (by the player) that the "
        "course is played with hazards as normal; it isn't a distinct, "
        "easier layout, so the standard course's rating applies "
        "directly, no adjustment needed.",
    ),

    (
        "De Hoge Dijk Holendrechtbaan", 35.4, 129, 9,
        "Men's yellow tees, Holendrecht nine specifically (18Birdies) "
        "— this club has multiple nines (Bullewijk, Holendrecht, "
        "Abcoude) with different ratings; make sure this stays matched "
        "to the right one if that ever changes.",
    ),

    (
        "Golfpark Wilnis", 71.3, 128, 18,
        "Yellow tees, men (18Birdies). White/championship tees rate "
        "higher (72.3-73.1 / 133-144 depending on source) — adjust "
        "here if these rounds were actually played from further back.",
    ),

    (
        "Schaerweijde Golf", 27.0, 103, 9,
        "Slope confirmed (GolfPass). Course rating is a rough estimate "
        "for this short, mostly-par-3 9-hole course (8 par-3s, 1 "
        "par-4) — not directly confirmed from a public source.",
    ),

    (
        "Boschbaan", 32.6, 122, 9,
        "Golfpark Spanderbosch, 9-hole course (GolfPass).",
    ),

]


def seed_course_ratings_if_empty(db: Database) -> None:

    existing = db.execute(
        "SELECT COUNT(*) FROM course_ratings"
    ).fetchone()[0]

    if existing > 0:
        return

    for course, rating, slope, holes, note in _SEED_COURSE_RATINGS:

        db.execute(
            """
            INSERT INTO course_ratings (
                course, course_rating, slope_rating,
                rating_basis_holes, note
            )
            VALUES (?, ?, ?, ?, ?)
            """,
            (course, rating, slope, holes, note),
        )

    db.commit()

