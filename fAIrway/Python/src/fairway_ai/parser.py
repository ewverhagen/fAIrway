"""
HTML parsers for Golf4Watch.
"""

from __future__ import annotations

import json
import re

from datetime import datetime

from bs4 import BeautifulSoup

from fairway_ai.models import (
    Hole,
    RoundSummary,
    Shot,
)


# ---------------------------------------------------------
# Rounds overview
# ---------------------------------------------------------

def parse_rounds(
    html: str,
) -> list[RoundSummary]:
    """
    Parse the Golf4Watch rounds overview page.
    """

    soup = BeautifulSoup(
        html,
        "html.parser",
    )

    rounds: list[RoundSummary] = []

    for row in soup.select(
        "table tbody tr"
    ):

        cols = row.find_all(
            "td"
        )

        if len(cols) != 4:
            continue

        link = row.find("a")

        if link is None:
            continue

        played = datetime.strptime(

            cols[0].get_text(strip=True),

            "%Y-%m-%d %H:%M:%S",

        )

        course = cols[1].get_text(
            strip=True
        )

        score = int(
            cols[2].get_text(
                strip=True
            )
        )

        round_id = int(
            link["href"]
            .rstrip("/")
            .split("/")[-1]
        )

        rounds.append(

            RoundSummary(

                id=round_id,

                played_at=played,

                course=course,

                score=score,

            )

        )

    return rounds


# ---------------------------------------------------------
# Holes
# ---------------------------------------------------------

def parse_holes(
    html: str,
    round_id: int,
) -> list[Hole]:
    """
    Parse the scorecard from a single round page.
    """

    soup = BeautifulSoup(
        html,
        "html.parser",
    )

    tables = soup.select(
        "table.table.table-hover"
    )

    if not tables:

        raise RuntimeError(
            "Could not locate scorecard."
        )

    scorecard = tables[0]

    holes: list[Hole] = []

    for row in scorecard.select(
        "tbody tr"
    ):

        cols = row.find_all("td")

        #
        # Skip footer/header rows.
        #

        if len(cols) != 5:
            continue

        try:

            hole = int(
                cols[0].get_text(strip=True)
            )

            par = int(
                cols[1].get_text(strip=True)
            )

            score = int(
                cols[2].get_text(strip=True)
            )

            putts = int(
                cols[3].get_text(strip=True)
            )

        except ValueError:

            #
            # Skip malformed rows.
            #

            continue

        holes.append(

            Hole(

                round_id=round_id,

                hole=hole,

                par=par,

                score=score,

                putts=putts,

            )

        )

    return holes

# ---------------------------------------------------------
# Shots
# ---------------------------------------------------------

def parse_shots(
    html: str,
    round_id: int,
) -> list[Shot]:
    """
    Parse the embedded JavaScript shots array.

    Each shot is linked to its parent round.
    """

    match = re.search(

        r"var\s+shots\s*=\s*(\[[\s\S]*?\]);",

        html,

    )

    if match is None:

        raise RuntimeError(
            "Could not locate shots array."
        )

    raw_shots = json.loads(
        match.group(1)
    )

    shots: list[Shot] = []

    for shot in raw_shots:

        shots.append(

            Shot(

                id=int(
                    shot["id"]
                ),

                round_id=round_id,

                hole=int(
                    shot["holeNum"]
                ),

                club=shot["club"],

                distance=int(
                    shot["distance"]
                ),

                good=(
                    shot["good"] == "1"
                ),

                lat_start=float(
                    shot["lat_start"]
                ),

                lon_start=float(
                    shot["lon_start"]
                ),

                lat_end=float(
                    shot["lat_end"]
                ),

                lon_end=float(
                    shot["lon_end"]
                ),

            )

        )

    return shots
