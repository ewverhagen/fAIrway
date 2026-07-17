"""
Vector representation of golf shots.
"""

from __future__ import annotations

from dataclasses import dataclass
from math import cos
from math import radians
from math import sin

from fairway_ai.geometry import (
    bearing,
    distance,
    latlon_to_xy,
)
from fairway_ai.models import (
    Shot,
    ShotWithRound,
)

# ---------------------------------------------------------------------------
# Raw vector
# ---------------------------------------------------------------------------


@dataclass
class ShotVector:
    """
    Golf shot represented as a 2D vector.
    """

    shot_id: int

    round_id: int

    club: str
    hole: int

    distance: int
    good: bool

    x: float
    y: float

    vector_length: float
    bearing: float

    @classmethod
    def from_shot(
        cls,
        shot: Shot,
    ) -> "ShotVector":

        x, y = latlon_to_xy(
            shot.lat_start,
            shot.lon_start,
            shot.lat_end,
            shot.lon_end,
        )

        return cls(
            shot_id=shot.id,
            round_id=-1,
            club=shot.club,
            hole=shot.hole,
            distance=shot.distance,
            good=shot.good,
            x=x,
            y=y,
            vector_length=distance(x, y),
            bearing=bearing(x, y),
        )

    @classmethod
    def from_shot_with_round(
        cls,
        shot: ShotWithRound,
    ) -> "ShotVector":

        x, y = latlon_to_xy(
            shot.lat_start,
            shot.lon_start,
            shot.lat_end,
            shot.lon_end,
        )

        return cls(
            shot_id=shot.id,
            round_id=shot.round_id,
            club=shot.club,
            hole=shot.hole,
            distance=shot.distance,
            good=shot.good,
            x=x,
            y=y,
            vector_length=distance(x, y),
            bearing=bearing(x, y),
        )

    def __str__(self) -> str:

        return (
            f"{self.club:<10}"
            f"{self.distance:>4} m   "
            f"R{self.round_id:<5}"
            f"H{self.hole:<2}   "
            f"x={self.x:7.1f}   "
            f"y={self.y:7.1f}"
        )


# ---------------------------------------------------------------------------
# Normalized vector
# ---------------------------------------------------------------------------


@dataclass
class NormalizedShot:
    """
    Shot expressed relative to the intended direction of play.

    forward > 0 = down the hole

    lateral > 0 = right of target line

    lateral < 0 = left of target line
    """

    shot_id: int

    round_id: int

    course: str
    hole: int

    club: str

    distance: int
    good: bool

    forward: float
    lateral: float

    @classmethod
    def from_vector(
        cls,
        vector: ShotVector,
        course: str,
        reference_bearing: float,
    ) -> "NormalizedShot | None":

        angle_deg = (
            (vector.bearing - reference_bearing + 180)
            % 360
        ) - 180

        #
        # Ignore shots travelling more than 90 degrees away
        # from the intended direction.
        #
        if abs(angle_deg) > 90:
            return None

        angle = radians(angle_deg)

        forward = vector.vector_length * cos(angle)
        lateral = vector.vector_length * sin(angle)

        return cls(
            shot_id=vector.shot_id,
            round_id=vector.round_id,
            course=course,
            hole=vector.hole,
            club=vector.club,
            distance=vector.distance,
            good=vector.good,
            forward=forward,
            lateral=lateral,
        )

    def __str__(self) -> str:

        return (
            f"{self.course:<35}"
            f"H{self.hole:<2}   "
            f"R{self.round_id:<6}"
            f"{self.club:<12}"
            f"F={self.forward:7.1}   "
            f"L={self.lateral:7.1f}"
        )