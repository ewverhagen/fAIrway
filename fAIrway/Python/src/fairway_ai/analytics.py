"""
Analytics engine for Fairway AI.
"""

from __future__ import annotations

from dataclasses import dataclass
from statistics import mean, median

from fairway_ai.models import Shot
from fairway_ai.repository import Repository


@dataclass
class ShotStatistics:
    shots: int
    average: float
    median: float
    shortest: int
    longest: int
    good_shots: int
    good_percentage: float


class CareerAnalytics:

    def __init__(self, repository: Repository):
        self.repo = repository

    # ---------------------------------------------------------
    # Career
    # ---------------------------------------------------------

    def career_summary(self):

        rounds = self.repo.get_rounds()

        scores = [r.score for r in rounds]

        return {
            "rounds": len(rounds),
            "shots": self.repo.shot_count(),
            "average_score": mean(scores),
            "best_score": min(scores),
            "worst_score": max(scores),
        }

    # ---------------------------------------------------------
    # Statistics engine
    # ---------------------------------------------------------

    def statistics(
        self,
        club: str | None = None,
        minimum_distance: int | None = None,
        maximum_distance: int | None = None,
        good: bool | None = None,
    ) -> ShotStatistics:

        shots = self.repo.get_shots(
            club=club,
            minimum_distance=minimum_distance,
            maximum_distance=maximum_distance,
            good=good,
        )

        if not shots:
            raise ValueError("No matching shots.")

        distances = [s.distance for s in shots]

        good_shots = sum(s.good for s in shots)

        return ShotStatistics(
            shots=len(shots),
            average=mean(distances),
            median=median(distances),
            shortest=min(distances),
            longest=max(distances),
            good_shots=good_shots,
            good_percentage=good_shots / len(shots) * 100,
        )

    # ---------------------------------------------------------
    # Helpers
    # ---------------------------------------------------------

    def clubs(self):

        clubs = {
            shot.club
            for shot in self.repo.get_all_shots()
        }

        return sorted(clubs)

    def longest_shots(
        self,
        club: str | None = None,
        count: int = 10,
    ) -> list[Shot]:

        shots = self.repo.get_shots(club=club)

        return sorted(
            shots,
            key=lambda s: s.distance,
            reverse=True,
        )[:count]