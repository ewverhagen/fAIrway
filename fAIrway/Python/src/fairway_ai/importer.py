"""
Importer for Golf4Watch HTML exports.

Reads HTML round files and stores:
- rounds
- shots

into the Fairway AI database.
"""

from __future__ import annotations

from pathlib import Path

from fairway_ai.database import Database
from fairway_ai.models import (
    RoundSummary,
    Hole,
    Shot,
)

from fairway_ai.parser import (
    parse_rounds,
    parse_holes,
    parse_shots,
)



class Importer:
    """
    Imports Golf4Watch HTML data into SQLite.
    """

    def __init__(
        self,
        database: Database,
    ):

        self.database = database



    # ---------------------------------------------------------
    # Import folder
    # ---------------------------------------------------------

    def import_folder(
        self,
        folder: str,
    ):

        folder_path = Path(folder)


        html_files = list(
            folder_path.glob("*.html")
        )


        for file in html_files:

            self.import_file(
                file
            )



    # ---------------------------------------------------------
    # Import single file
    # ---------------------------------------------------------

    def import_file(
        self,
        file: Path,
    ):

        html = file.read_text(
            encoding="utf-8"
        )
        
        print(f"Importing {file.name}")

        rounds = parse_rounds(html)

        print(f"parse_rounds found {len(rounds)} rounds")


        rounds = parse_rounds(
            html
        )


        for round_summary in rounds:


            self.insert_round(
                round_summary
            )


            holes = parse_holes(

                html,

                round_summary.id

            )


            self.insert_holes(
                holes
            )


            shots = parse_shots(

                html,

                round_summary.id

            )


            self.insert_shots(
                shots
            )


    # ---------------------------------------------------------
    # Import round summaries
    # ---------------------------------------------------------

    def import_directory(
        self,
        summaries: list[RoundSummary],
    ):
        """
        Import downloaded Golf4Watch HTML files.
        """

        base_dir = Path(__file__).resolve().parent.parent.parent

        html_dir = (
            base_dir
            / "data"
            / "html"
        )

        for summary in summaries:

            file = (
                html_dir
                / f"{summary.id}.html"
            )

            if not file.exists():

                print(
                    f"Missing HTML: {file}"
                )

                continue

            html = file.read_text(
                encoding="utf-8"
            )

            self.insert_round(
                summary
            )

            holes = parse_holes(
                html,
                summary.id,
            )

            self.insert_holes(
                holes
            )

            shots = parse_shots(
                html,
                summary.id,
            )

            self.insert_shots(
                shots
            )



    # ---------------------------------------------------------
    # Insert round
    # ---------------------------------------------------------

    def insert_round(
        self,
        round_summary: RoundSummary,
    ):

        self.database.execute(

            """
            INSERT OR REPLACE INTO rounds
            (
                id,
                played_at,
                course,
                score
            )
            VALUES (?, ?, ?, ?)
            """,

            (
                round_summary.id,
                round_summary.played_at.isoformat(),
                round_summary.course,
                round_summary.score,
            )

        )

        self.database.commit()


    # ---------------------------------------------------------
    # Insert holes
    # ---------------------------------------------------------

    def insert_holes(
        self,
        holes: list[Hole],
    ):

        for hole in holes:

            self.database.execute(

                """
                INSERT OR REPLACE INTO holes
                (
                    round_id,
                    hole,
                    par,
                    score,
                    putts
                )
                VALUES (?, ?, ?, ?, ?)
                """,

                (
                    hole.round_id,
                    hole.hole,
                    hole.par,
                    hole.score,
                    hole.putts,
                )

            )

        self.database.commit()


    # ---------------------------------------------------------
    # Insert shots
    # ---------------------------------------------------------

    def insert_shots(
        self,
        shots: list[Shot],
    ):

        for shot in shots:

            self.database.execute(

                """
                INSERT OR REPLACE INTO shots
                (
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
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,

                (
                    shot.id,
                    shot.round_id,
                    shot.hole,
                    shot.club,
                    shot.distance,
                    int(shot.good),
                    shot.lat_start,
                    shot.lon_start,
                    shot.lat_end,
                    shot.lon_end,
                )

            )

        self.database.commit()
