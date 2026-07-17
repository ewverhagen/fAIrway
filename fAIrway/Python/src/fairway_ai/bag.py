"""
Represents the golfer's bag.

A Bag is built from historical shot data and contains one
ClubProfile for every club the golfer has used.
"""

from __future__ import annotations

from dataclasses import dataclass

from fairway_ai.analytics import CareerAnalytics


@dataclass
class ClubProfile:
    """
    Statistics describing a single club.
    """

    club: str

    shots: int

    average_distance: float
    median_distance: float

    average_full_swing: float
    median_full_swing: float

    shortest_distance: int
    longest_distance: int

    good_percentage: float

    full_swing_threshold: int

    full_swing_shots: int


class Bag:
    """
    Represents the player's complete golf bag.
    """

    def __init__(
        self,
        analytics: CareerAnalytics,
    ):

        self.analytics = analytics

        self._clubs: dict[str, ClubProfile] = {}

        self._build()

    # ---------------------------------------------------------
    # Build bag
    # ---------------------------------------------------------

    def _build(self) -> None:

        for club in self.analytics.clubs():

            stats = self.analytics.statistics(
                club=club,
            )

            threshold = int(stats.median * 0.70)

            full = self.analytics.statistics(
                club=club,
                minimum_distance=threshold,
            )

            profile = ClubProfile(
                club=club,

                shots=stats.shots,

                average_distance=stats.average,
                median_distance=stats.median,

                average_full_swing=full.average,
                median_full_swing=full.median,

                shortest_distance=stats.shortest,
                longest_distance=stats.longest,

                good_percentage=stats.good_percentage,

                full_swing_threshold=threshold,

                full_swing_shots=full.shots,
            )

            self._clubs[club] = profile

    # ---------------------------------------------------------
    # Access
    # ---------------------------------------------------------

    def club(
        self,
        name: str,
    ) -> ClubProfile:

        return self._clubs[name]

    def clubs(self) -> list[ClubProfile]:

        return sorted(
            self._clubs.values(),
            key=lambda c: c.median_full_swing,
            reverse=True,
        )

    def __getitem__(
        self,
        name: str,
    ) -> ClubProfile:

        return self.club(name)

    def __len__(self) -> int:

        return len(self._clubs)

    # ---------------------------------------------------------
    # Printing
    # ---------------------------------------------------------

    def print(self) -> None:

        print()
        print("=" * 66)
        print("MY GOLF BAG")
        print("=" * 66)
        print()

        print(
            f"{'Club':<18}"
            f"{'Typical':>10}"
            f"{'Longest':>12}"
            f"{'Good %':>10}"
        )

        print("-" * 66)

        for club in self.clubs():

            print(
                f"{club.club:<18}"
                f"{club.median_full_swing:>7.0f} m"
                f"{club.longest_distance:>10} m"
                f"{club.good_percentage:>9.1f}%"
            )

        print()

        print("-" * 66)

        driver = self["Driver"]

        print("Driver Summary")
        print()

        print(f"Typical Drive : {driver.median_full_swing:.0f} m")
        print(f"Longest Drive : {driver.longest_distance} m")
        print(f"Good Drives   : {driver.good_percentage:.1f}%")

        print()