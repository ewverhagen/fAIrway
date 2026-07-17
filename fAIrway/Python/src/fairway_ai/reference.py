"""
Reference directions for golf holes.

Calculates and caches the average target bearing
for every hole using good first shots.
"""

from __future__ import annotations

import math

from fairway_ai.geometry import (
    bearing,
    latlon_to_xy,
)

from fairway_ai.repository import Repository


class ReferenceAnalyzer:
    """
    Calculates the reference direction for each hole.

    The bearings are calculated once during
    initialization and then cached.
    """


    def __init__(
        self,
        repository: Repository,
    ):

        self._repository = repository

        self._bearings: dict[
            tuple[str, int],
            float,
        ] = {}

        self._build_cache()



    # ---------------------------------------------------------
    # Cache
    # ---------------------------------------------------------

    def _build_cache(
        self,
    ):

        grouped: dict[
            tuple[str, int],
            list[float],
        ] = {}

        for shot in (
            self._repository
            .get_first_shots_with_rounds()
        ):

            if not shot.good:

                continue

            x, y = latlon_to_xy(

                shot.lat_start,
                shot.lon_start,

                shot.lat_end,
                shot.lon_end,

            )

            shot_bearing = math.radians(

                bearing(
                    x,
                    y,
                )

            )

            key = (
                shot.course,
                shot.hole,
            )

            grouped.setdefault(
                key,
                []
            ).append(
                shot_bearing
            )



        for key, values in grouped.items():

            x = sum(

                math.cos(angle)

                for angle in values

            )

            y = sum(

                math.sin(angle)

                for angle in values

            )

            angle = math.degrees(

                math.atan2(
                    y,
                    x,
                )

            )

            if angle < 0:

                angle += 360

            self._bearings[
                key
            ] = angle



    # ---------------------------------------------------------
    # Public
    # ---------------------------------------------------------

    def bearing(
        self,
        course: str,
        hole: int,
    ) -> float:

        key = (
            course,
            hole,
        )

        if key not in self._bearings:

            raise ValueError(
                f"No good first shots for {course} hole {hole}"
            )

        return self._bearings[
            key
        ]
