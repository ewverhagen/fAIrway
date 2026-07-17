"""
Club statistics.

Builds statistical profiles for golf clubs.

Driver analysis:
    • Uses only first shots on each hole.
    • Ignores short driver shots.

Other clubs:
    • Uses all recorded shots.

All shots are normalized once during initialization
and grouped by club. Subsequent analysis reuses the
cached normalized shots.
"""

from __future__ import annotations

from dataclasses import dataclass
from statistics import mean
from statistics import quantiles
from statistics import stdev

from fairway_ai.reference import ReferenceAnalyzer
from fairway_ai.repository import Repository
from fairway_ai.vector import (
    NormalizedShot,
    ShotVector,
)


@dataclass
class ClubStats:
    """
    Statistical profile of a golf club.
    """

    club: str

    shots: int

    average_forward: float
    average_lateral: float

    std_forward: float
    std_lateral: float

    p01_forward: float
    p05_forward: float
    p50_forward: float
    p95_forward: float
    p99_forward: float

    p01_lateral: float
    p05_lateral: float
    p50_lateral: float
    p95_lateral: float
    p99_lateral: float


class ClubAnalyzer:
    """
    Calculates club statistics from normalized shots.

    All shots are normalized once during initialization
    and grouped by club. Subsequent calls to analyze()
    reuse the cached normalized shots.
    """


    def __init__(
        self,
        repository: Repository,
    ):

        self._repository = repository

        self._reference = ReferenceAnalyzer(
            repository
        )

        self._normalized_by_club: dict[
            str,
            list[NormalizedShot]
        ] = {}

        self._build_cache()



    # ---------------------------------------------------------
    # Cache
    # ---------------------------------------------------------

    def _build_cache(
        self,
    ):

        #
        # Driver:
        # First shots only.
        #

        for shot in (
            self._repository
            .get_first_shots_with_rounds()
        ):

            self._add_shot(

                shot=shot,

                minimum_distance=180,

                require_good=True,

            )


        #
        # Other clubs:
        # All shots.
        #

        for shot in (
            self._repository
            .get_shots_with_rounds()
        ):

            if shot.club == "Driver":

                continue

            self._add_shot(

                shot=shot,

                minimum_distance=0,

                require_good=True,

            )



    # ---------------------------------------------------------
    # Normalize one shot
    # ---------------------------------------------------------

    def _add_shot(

        self,

        shot,

        minimum_distance: float,

        require_good: bool,

    ):

        if not shot.club:

            return

        if shot.distance < minimum_distance:

            return

        if require_good and not shot.good:

            return

        try:

            reference = (

                self._reference

                .bearing(

                    shot.course,

                    shot.hole,

                )

            )

        except ValueError:

            return


        vector = (

            ShotVector

            .from_shot_with_round(

                shot

            )

        )


        normalized = (

            NormalizedShot

            .from_vector(

                vector=vector,

                course=shot.course,

                reference_bearing=reference,

            )

        )


        if normalized is None:

            return


        self._normalized_by_club.setdefault(

            shot.club,

            []

        ).append(

            normalized

        )
    # ---------------------------------------------------------
    # Analyze
    # ---------------------------------------------------------

    def analyze(
        self,
        club: str,
        good: bool = True,
    ) -> ClubStats:

        #
        # Shots have already been filtered
        # and normalized during initialization.
        #

        normalized = self._normalized_by_club.get(
            club,
            []
        )

        if not normalized:

            raise ValueError(
                f"No normalized shots found for {club}"
            )


        forward = [

            shot.forward

            for shot in normalized

        ]


        lateral = [

            shot.lateral

            for shot in normalized

        ]


        #
        # Percentiles require at least two values.
        #

        if len(normalized) >= 2:

            q_forward = quantiles(
                forward,
                n=100,
            )

            q_lateral = quantiles(
                lateral,
                n=100,
            )

            std_forward = stdev(
                forward
            )

            std_lateral = stdev(
                lateral
            )

        else:

            q_forward = [
                forward[0]
            ] * 100

            q_lateral = [
                lateral[0]
            ] * 100

            std_forward = 0

            std_lateral = 0


        return ClubStats(

            club=club,

            shots=len(
                normalized
            ),

            average_forward=mean(
                forward
            ),

            average_lateral=mean(
                lateral
            ),

            std_forward=std_forward,

            std_lateral=std_lateral,

            p01_forward=q_forward[0],

            p05_forward=q_forward[4],

            p50_forward=q_forward[49],

            p95_forward=q_forward[94],

            p99_forward=q_forward[98],

            p01_lateral=q_lateral[0],

            p05_lateral=q_lateral[4],

            p50_lateral=q_lateral[49],

            p95_lateral=q_lateral[94],

            p99_lateral=q_lateral[98],

        )
