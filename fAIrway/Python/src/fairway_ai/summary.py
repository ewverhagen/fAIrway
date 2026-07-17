"""
Career summary for Fairway AI.
"""

from __future__ import annotations

from fairway_ai.analytics import CareerAnalytics


class SummaryReport:
    """
    Generate a text summary of a golfer's career.
    """

    def __init__(self, analytics: CareerAnalytics):
        self.analytics = analytics

    def print(self) -> None:

        summary = self.analytics.career_summary()

        print()
        print("=" * 42)
        print("         FAIRWAY AI CAREER SUMMARY")
        print("=" * 42)
        print()

        print(f"Rounds Played : {summary.rounds}")
        print(f"Shots Played  : {summary.total_shots}")
        print()

        print(f"Average Score : {summary.average_score:.1f}")
        print(f"Best Score    : {summary.best_score}")
        print(f"Worst Score   : {summary.worst_score}")
        print()

        print("-" * 42)

        for club in self.analytics.clubs():

            stats = self.analytics.club_statistics(club)

            print(
                f"{club:<15}"
                f"{stats.average_distance:>6.1f} m   "
                f"{stats.good_percentage:>5.1f}%   "
                f"{stats.shots:>3} shots"
            )

        print()