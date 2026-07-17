"""
Progress reports.
"""

from fairway_ai.analytics import CareerAnalytics


class ClubProgressReport:

    def __init__(
        self,
        analytics: CareerAnalytics,
        club: str,
    ):
        self.analytics = analytics
        self.club = club

    def print(self):

        all_stats = self.analytics.statistics(
            club=self.club,
        )

        playable = self.analytics.statistics(
            club=self.club,
            minimum_distance=150,
        )

        good = self.analytics.statistics(
            club=self.club,
            good=True,
        )

        print()
        print("=" * 55)
        print(f"{self.club.upper()} PROGRESS")
        print("=" * 55)
        print()

        print("All shots")
        print("------------------------------")
        print(f"Shots     : {all_stats.shots}")
        print(f"Average   : {all_stats.average:.1f} m")
        print(f"Median    : {all_stats.median:.1f} m")
        print(f"Longest   : {all_stats.longest} m")
        print(f"Shortest  : {all_stats.shortest} m")
        print(f"Good %    : {all_stats.good_percentage:.1f}%")

        print()

        print("Playable shots (>150m)")
        print("------------------------------")
        print(f"Shots     : {playable.shots}")
        print(f"Average   : {playable.average:.1f} m")
        print(f"Median    : {playable.median:.1f} m")
        print(f"Longest   : {playable.longest} m")

        print()

        print("Good shots")
        print("------------------------------")
        print(f"Shots     : {good.shots}")
        print(f"Average   : {good.average:.1f} m")
        print(f"Median    : {good.median:.1f} m")
        print(f"Longest   : {good.longest} m")

        print()

        print("Top 10 longest")

        print("------------------------------")

        for shot in self.analytics.longest_shots(
            self.club,
            10,
        ):

            print(
                f"{shot.distance:>3} m   "
                f"Hole {shot.hole:>2}   "
                f"{'✓' if shot.good else '✗'}"
            )