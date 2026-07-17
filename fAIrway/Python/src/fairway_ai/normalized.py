"""
Shot normalization.

Normalizes golf shots so that every hole in every round points in the
same direction.

After normalization:

    forward > 0  = along the target line
    lateral > 0  = right of target
    lateral < 0  = left of target
"""

from __future__ import annotations

from dataclasses import dataclass
from statistics import mean

from fairway_ai.geometry import (
    cross,
    dot,
    unit_vector,
)
from fairway_ai.vector import ShotVector


@dataclass
class NormalizedShot:
    """
    A shot expressed relative to its target line.
    """

    shot_id: int

    round_id: int

    club: str
    hole: int

    forward: float
    lateral: float

    good: bool


# ---------------------------------------------------------
# Normalization
# ---------------------------------------------------------

def normalize(
    vectors: list[ShotVector],
) -> list[NormalizedShot]:
    """
    Normalize a collection of ShotVectors.

    Shots are grouped by (round_id, hole). Each group is projected onto
    its average direction so that all holes become directly comparable.
    """

    if not vectors:
        return []

    #
    # Group by round and hole.
    #
    groups: dict[tuple[int, int], list[ShotVector]] = {}

    for vector in vectors:

        key = (
            vector.round_id,
            vector.hole,
        )

        groups.setdefault(
            key,
            [],
        ).append(vector)

    normalized: list[NormalizedShot] = []

    #
    # Normalize each hole independently.
    #
    for group in groups.values():

        mean_x = mean(
            shot.x
            for shot in group
        )

        mean_y = mean(
            shot.y
            for shot in group
        )

        ux, uy = unit_vector(
            mean_x,
            mean_y,
        )

        for shot in group:

            forward = dot(
                shot.x,
                shot.y,
                ux,
                uy,
            )

            lateral = cross(
                ux,
                uy,
                shot.x,
                shot.y,
            )

            normalized.append(
                NormalizedShot(
                    shot_id=shot.shot_id,
                    round_id=shot.round_id,

                    club=shot.club,
                    hole=shot.hole,

                    forward=forward,
                    lateral=lateral,

                    good=shot.good,
                )
            )

    return normalized