"""
Repository layer.

Provides a high-level interface for querying the Fairway AI database.
"""

from __future__ import annotations

from fairway_ai.database import Database

from fairway_ai.models import (
    Hole,
    RoundSummary,
    Shot,
    ShotWithRound,
    CourseRatingRow,
)


class Repository:

    def __init__(
        self,
        db: Database,
    ):

        self.db = db
        
    # ---------------------------------------------------------
    # Counts
    # ---------------------------------------------------------

    def round_count(self) -> int:

        row = self.db.execute(
            """
            SELECT COUNT(*)
            FROM rounds
            """
        ).fetchone()

        return row[0]



    def shot_count(self) -> int:

        row = self.db.execute(
            """
            SELECT COUNT(*)
            FROM shots
            """
        ).fetchone()

        return row[0]



    # ---------------------------------------------------------
    # Rounds
    # ---------------------------------------------------------

    def get_rounds(self):

        rows = self.db.execute(
            """
            SELECT
                id,
                played_at,
                course,
                score
            FROM rounds
            ORDER BY played_at
            """
        ).fetchall()


        rounds = []


        for row in rows:

            rounds.append(

                RoundSummary(

                    id=row[0],

                    played_at=row[1],

                    course=row[2],

                    score=row[3]

                )

            )


        return rounds



    # ---------------------------------------------------------
    # Shots
    # ---------------------------------------------------------

    def get_shots(
        self,
        club: str | None = None,
        good: bool | None = None,
        minimum_distance: int | None = None,
        maximum_distance: int | None = None,
    ):

        sql = """

        SELECT

            id,

            round_id,

            hole,

            club,

            distance,

            good,

            lat_start,

            lon_start,

            lat_end,

            lon_end

        FROM shots

        """


        where = []

        parameters = []



        if club is not None:

            where.append(
                "club = ?"
            )

            parameters.append(
                club
            )



        if good is not None:

            where.append(
                "good = ?"
            )

            parameters.append(
                int(good)
            )



        if minimum_distance is not None:

            where.append(
                "distance >= ?"
            )

            parameters.append(
                minimum_distance
            )



        if maximum_distance is not None:

            where.append(
                "distance <= ?"
            )

            parameters.append(
                maximum_distance
            )



        if where:

            sql += (
                "\nWHERE "
                +
                " AND ".join(where)
            )



        sql += """

        ORDER BY

            round_id,

            hole,

            id

        """



        rows = self.db.execute(
            sql,
            parameters,
        ).fetchall()



        shots = []



        for row in rows:

            shots.append(

                Shot(

                    id=row[0],

                    round_id=row[1],

                    hole=row[2],

                    club=row[3],

                    distance=row[4],

                    good=bool(row[5]),

                    lat_start=row[6],

                    lon_start=row[7],

                    lat_end=row[8],

                    lon_end=row[9]

                )

            )


        return shots

    # ---------------------------------------------------------
    # Holes
    # ---------------------------------------------------------

    def get_holes(
        self,
    ):

        rows = self.db.execute(

            """
            SELECT

                round_id,

                hole,

                par,

                score,

                putts

            FROM holes

            ORDER BY

                round_id,

                hole

            """

        ).fetchall()


        holes = []


        for row in rows:

            holes.append(

                Hole(

                    round_id=row[0],

                    hole=row[1],

                    par=row[2],

                    score=row[3],

                    putts=row[4],

                )

            )


        return holes

    # ---------------------------------------------------------
    # Shots with rounds
    # ---------------------------------------------------------

    def get_shots_with_rounds(self):

        rows = self.db.execute(
            """
            SELECT

                s.id,
                s.round_id,
                s.hole,
                s.club,
                s.distance,
                s.good,
                s.lat_start,
                s.lon_start,
                s.lat_end,
                s.lon_end,

                r.played_at,
                r.course,
                r.score

            FROM shots s

            INNER JOIN rounds r

                ON r.id = s.round_id

            ORDER BY

                r.played_at,

                s.id

            """
        ).fetchall()



        shots = []



        hole_index = 0

        current_round = None

        last_hole = None



        for row in rows:


            if row[1] != current_round:

                current_round = row[1]

                hole_index = 1

                last_hole = row[2]


            elif row[2] != last_hole:

                hole_index += 1

                last_hole = row[2]



            shots.append(

                ShotWithRound(

                    id=row[0],

                    round_id=row[1],

                    played_at=row[10],

                    course=row[11],

                    score=row[12],

                    hole=row[2],

                    hole_index=hole_index,

                    club=row[3],

                    distance=row[4],

                    good=bool(row[5]),

                    lat_start=row[6],

                    lon_start=row[7],

                    lat_end=row[8],

                    lon_end=row[9]

                )

            )


        return shots

    # ---------------------------------------------------------
    # First shots
    # ---------------------------------------------------------

    def get_first_shots_with_rounds(self):
        """
        Return the first shot played on each hole of every round.
        """

        shots = self.get_shots_with_rounds()

        first_shots = []

        current_round_id = None

        seen_holes = set()


        for shot in shots:


            if shot.round_id != current_round_id:

                current_round_id = shot.round_id

                seen_holes.clear()



            if shot.hole in seen_holes:

                continue



            seen_holes.add(
                shot.hole
            )


            first_shots.append(
                shot
            )


        return first_shots

    # ---------------------------------------------------------
    # Convenience
    # ---------------------------------------------------------

    def get_all_shots(self):

        return self.get_shots()



    def get_driver_shots(self):

        return self.get_shots(
            club="Driver"
        )

    # ---------------------------------------------------------
    # Course Ratings
    # ---------------------------------------------------------

    def get_course_ratings(self) -> list[CourseRatingRow]:

        rows = self.db.execute(
            """
            SELECT
                course,
                course_rating,
                slope_rating,
                rating_basis_holes,
                note
            FROM course_ratings
            ORDER BY course
            """
        ).fetchall()

        return [

            CourseRatingRow(
                course=row[0],
                course_rating=row[1],
                slope_rating=row[2],
                rating_basis_holes=row[3],
                note=row[4],
            )

            for row in rows

        ]

    def save_course_rating(
        self,
        course: str,
        course_rating: float,
        slope_rating: int,
        rating_basis_holes: int,
        note: str | None = None,
    ) -> None:
        """
        Insert or update — courses are keyed by name, so saving an
        existing course's name just corrects its numbers rather than
        creating a duplicate.
        """

        self.db.execute(
            """
            INSERT INTO course_ratings (
                course,
                course_rating,
                slope_rating,
                rating_basis_holes,
                note
            )
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(course) DO UPDATE SET
                course_rating = excluded.course_rating,
                slope_rating = excluded.slope_rating,
                rating_basis_holes = excluded.rating_basis_holes,
                note = excluded.note
            """,
            (
                course,
                course_rating,
                slope_rating,
                rating_basis_holes,
                note,
            ),
        )

        self.db.commit()

    def delete_course_rating(
        self,
        course: str,
    ) -> None:

        self.db.execute(
            "DELETE FROM course_ratings WHERE course = ?",
            (course,),
        )

        self.db.commit()

