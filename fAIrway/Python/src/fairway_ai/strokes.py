"""
Strokes analysis engine.

Builds a canonical representation of every hole.

Rules

- Ignore holes missing more than one tracked shot.
- Remove obvious logging artefacts.
- First tracked shot = Tee Game.
- Remaining tracked shots = Approach.
- Putts come from the hole summary.
"""

from __future__ import annotations

from dataclasses import dataclass

from .repository import Repository


# ---------------------------------------------------------
# Hole
# ---------------------------------------------------------

@dataclass
class HoleAnalysis:

    round_id: int

    hole: int

    par: int

    score: int

    putts: int

    tracked_shots: list

    tee_shot: object | None

    approach_shots: list

    tracked_count: int

    missing_shots: int

    usable: bool


# ---------------------------------------------------------
# Results
# ---------------------------------------------------------

@dataclass
class StrokesBreakdown:

    holes: list[HoleAnalysis]

    usable_holes: int

    skipped_holes: int


# ---------------------------------------------------------
# Analyzer
# ---------------------------------------------------------

class StrokesAnalyzer:


    def __init__(
        self,
        repository: Repository,
    ):

        self.repository = repository


    # ---------------------------------------------------------
    # Analyze
    # ---------------------------------------------------------

    def analyze(
        self,
    ) -> StrokesBreakdown:


        holes = self._build_holes()


        usable = sum(

            1

            for hole in holes

            if hole.usable

        )


        return StrokesBreakdown(

            holes=holes,

            usable_holes=usable,

            skipped_holes=(
                len(holes)
                - usable
            ),

        )

    # ---------------------------------------------------------
    # Build Holes
    # ---------------------------------------------------------

    def _build_holes(
        self,
    ) -> list[HoleAnalysis]:

        shots = (
            self.repository
            .get_shots_with_rounds()
        )

        holes = (
            self.repository
            .get_holes()
        )


        #
        # Group tracked shots by hole.
        #

        grouped = {}

        for shot in shots:

            key = (
                shot.round_id,
                shot.hole,
            )

            grouped.setdefault(
                key,
                []
            ).append(
                shot
            )


        result = []


        for hole in holes:

            key = (
                hole.round_id,
                hole.hole,
            )

            tracked = self._normalize_tracked_shots(
                grouped.get(
                    key,
                    []
                )
            )

            tracked_count = len(
                tracked
            )

            missing = max(
                hole.score
                - hole.putts
                - tracked_count,
                0,
            )

            tee = (
                tracked[0]
                if tracked_count
                else None
            )

            approaches = (
                tracked[1:]
                if tracked_count > 1
                else []
            )

            result.append(

                HoleAnalysis(

                    round_id=
                        hole.round_id,

                    hole=
                        hole.hole,

                    par=
                        hole.par,

                    score=
                        hole.score,

                    putts=
                        hole.putts,

                    tracked_shots=
                        tracked,

                    tee_shot=
                        tee,

                    approach_shots=
                        approaches,

                    tracked_count=
                        tracked_count,

                    missing_shots=
                        missing,

                    usable=
                        missing <= 1,

                )

            )

        return result


    # ---------------------------------------------------------
    # Normalize tracked shots
    # ---------------------------------------------------------

    def _normalize_tracked_shots(
        self,
        shots,
    ):

        if not shots:

            return []


        #
        # Work on a copy.
        #

        cleaned = list(
            shots
        )


        #
        # Remove tracked putts.
        #
        # Putting is already stored
        # separately in the hole data.
        #

        cleaned = [

            shot

            for shot in cleaned

            if shot.club != "Putter"

        ]


        if len(cleaned) < 2:

            return cleaned


        #
        # Occasionally tracking starts
        # after the tee shot.
        #
        # Example:
        #
        # Driver   12 m
        # Driver 237 m
        #
        # Remove the short artefact.
        #

        first = cleaned[0]

        second = cleaned[1]

        if (
            first.distance < 20
            and second.distance > first.distance
        ):

            cleaned = cleaned[1:]


        return cleaned
