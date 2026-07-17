"""
Dispersion analysis.

Calculates shot dispersion from normalized golf shots.
"""

from __future__ import annotations

from dataclasses import dataclass
from statistics import mean
from statistics import stdev

from fairway_ai.reference import ReferenceAnalyzer
from fairway_ai.repository import Repository
from fairway_ai.vector import (
    NormalizedShot,
    ShotVector,
)


@dataclass
class Dispersion:
    """
    Dispersion statistics for a collection of shots.
    """

    club: str

    shots: int

    average_forward: float
    average_lateral: float

    std_forward: float
    std_lateral: float

    min_forward: float
    max_forward: float

    max_left: float
    max_right: float

    width_95: float
    depth_95: float


class DispersionAnalyzer:
    """
    Analyse shot dispersion for a club.

    All calculations are performed in normalized
    (forward / lateral) coordinates.
    """

    def __init__(
        self,
        repository: Repository,
    ):
        self._repository = repository
        self._reference = ReferenceAnalyzer(repository)

    def analyze(
        self,
        club: str,
        good: bool | None = None,
    ) -> Dispersion:

        shots = self._repository.get_shots_with_rounds()

        normalized: list[NormalizedShot] = []

        for shot in shots:

            if shot.club != club:
                continue

            if good is not None and shot.good != good:
                continue

            vector = ShotVector.from_shot_with_round(
                shot
            )

            reference = self._reference.bearing(
                shot.course,
                shot.hole,
            )

            normalized.append(
                NormalizedShot.from_vector(
                    vector=vector,
                    course=shot.course,
                    reference_bearing=reference,
                )
            )

        if not normalized:
            raise ValueError(
                f"No shots found for {club}"
            )

        forward = [
            shot.forward
            for shot in normalized
        ]

        lateral = [
            shot.lateral
            for shot in normalized
        ]

        std_forward = (
            stdev(forward)
            if len(forward) > 1
            else 0.0
        )

        std_lateral = (
            stdev(lateral)
            if len(lateral) > 1
            else 0.0
        )

        return Dispersion(
            club=club,

            shots=len(normalized),

            average_forward=mean(forward),
            average_lateral=mean(lateral),

            std_forward=std_forward,
            std_lateral=std_lateral,

            min_forward=min(forward),
            max_forward=max(forward),

            max_left=min(lateral),
            max_right=max(lateral),

            # Approximate 95% spread
            width_95=4 * std_lateral,
            depth_95=4 * std_forward,
        )