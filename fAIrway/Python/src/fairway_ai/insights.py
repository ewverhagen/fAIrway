"""
AI insights.

Produces coaching recommendations based on
the player's long-term performance.

This module does not calculate statistics.
Instead, it consumes the existing analyzers,
evaluates the player's performance against
defined benchmarks, and translates those
results into actionable coaching advice.
"""

from __future__ import annotations

from dataclasses import dataclass

from fairway_ai.benchmarks import BENCHMARKS
from fairway_ai.performance import PerformanceAnalyzer
from fairway_ai.repository import Repository


# ---------------------------------------------------------
# Report
# ---------------------------------------------------------


@dataclass
class InsightSection:

    status: str

    assessment: str

    strength: str

    opportunity: str

    practice: list[str]


@dataclass
class InsightReport:

    tee_game: InsightSection

    approach: InsightSection

    putting: InsightSection


# ---------------------------------------------------------
# Snapshot
# ---------------------------------------------------------
    """
    Snapshot of the player's current form.

    The snapshot is calculated from the
    five most recent rounds and is used
    by the coaching engine to compare
    performance against the benchmark
    profile.
    """

@dataclass
class PlayerSnapshot:

    score: float

    score_trend: float

    gir: float

    gir_trend: float

    recent_putts: float

    driver_distance: float


# ---------------------------------------------------------
# Analyzer
# ---------------------------------------------------------


class InsightsAnalyzer:


    def __init__(

        self,

        repository: Repository,

    ):

        self._performance = PerformanceAnalyzer(

            repository

        )

    # ---------------------------------------------------------
    # Analyze
    # ---------------------------------------------------------

    def analyze(

        self,

    ) -> InsightReport:


        performance = (

            self._performance.analyze()

        )


        #
        # Snapshot of the player's current form.
        # Built from the most recent five rounds.
        #

        snapshot = PlayerSnapshot(

            score=
                performance.recent_score,

            score_trend=
                performance.score_trend,

            gir=
                performance.recent_gir,

            gir_trend=
                performance.gir_trend,

            recent_putts=
                round(
                    performance.recent_putts_per_hole * 18,
                ),
                
            driver_distance=
                performance.recent_driver_distance,

        )


        return InsightReport(

            tee_game=

                self._tee_game(

                    snapshot

                ),

            approach=

                self._approach(

                    snapshot

                ),

            putting=

                self._putting(

                    snapshot

                ),

        )
    # ---------------------------------------------------------
    # Tee Game
    # ---------------------------------------------------------

    def _tee_game(

        self,

        snapshot: PlayerSnapshot,

    ) -> InsightSection:


        benchmark = (
            BENCHMARKS.tee_game
        )


        if snapshot.driver_distance >= benchmark.driver_distance:

            status = "strong"

            assessment = (

                "Your tee game provides a strong foundation for the rest of your game."

            )

            strength = (

                f"Average driver distance is {snapshot.driver_distance:.1f} metres."

            )

            opportunity = (

                "Maintain your driving accuracy while gradually increasing distance."

            )

        else:

            status = "focus"

            assessment = (

                "Increasing driving distance will leave shorter approach shots and create more scoring opportunities."

            )

            strength = (

                f"Average driver distance is {snapshot.driver_distance:.1f} metres."

            )

            opportunity = (

                f"Work towards an average driving distance of {benchmark.driver_distance:.0f} metres."

            )


        practice = [

            "15 drivers focusing on centre-face contact.",

            "10 drivers prioritising fairway accuracy.",

            "Finish every swing in balance.",

        ]


        return InsightSection(

            status=status,

            assessment=assessment,

            strength=strength,

            opportunity=opportunity,

            practice=practice,

        )
        
    # ---------------------------------------------------------
    # Approach
    # ---------------------------------------------------------

    def _approach(

        self,

        snapshot: PlayerSnapshot,

    ) -> InsightSection:


        benchmark = (
            BENCHMARKS.approach
        )


        if snapshot.gir >= benchmark.gir:

            status = "strong"

            assessment = (

                "Your approach play consistently creates scoring opportunities."

            )

            strength = (

                f"Greens in regulation average {snapshot.gir:.1f}%."

            )

            opportunity = (

                "Convert more birdie opportunities through consistent distance control."

            )

        else:

            status = "focus"

            assessment = (

                "Approach play offers the greatest opportunity to lower your scores."

            )

            strength = (

                f"Greens in regulation average {snapshot.gir:.1f}%."

            )

            if snapshot.gir_trend > 0:

                opportunity = (

                    f"Continue building towards {benchmark.gir:.0f}% greens in regulation."

                )

            else:

                opportunity = (

                    f"Increase greens in regulation towards {benchmark.gir:.0f}%."

                )


        practice = [

            "20 shots with your 7 iron.",

            "20 shots with your 8 iron.",

            "20 shots with your pitching wedge.",

            "Aim for the centre of the green before attacking flags.",

        ]


        return InsightSection(

            status=status,

            assessment=assessment,

            strength=strength,

            opportunity=opportunity,

            practice=practice,

        )


    # ---------------------------------------------------------
    # Putting
    # ---------------------------------------------------------

    def _putting(

        self,

        snapshot: PlayerSnapshot,

    ) -> InsightSection:


        benchmark = (
            BENCHMARKS.putting
        )


        if snapshot.recent_putts <= benchmark.putts:

            status = "strong"

            assessment = (

                "Putting continues to support your scoring."

            )

            strength = (

                f"You average {snapshot.putts:.0f} putts per round."

            )

            opportunity = (

                "Maintain your distance control and short-putt consistency."

            )

        else:

            status = "focus"

            assessment = (

                "Reducing putts per round offers a good opportunity to lower your scores."

            )

            strength = (

                f"You average {snapshot.recent_putts:.1f} putts per round."

            )

            opportunity = (

                f"Work towards an average of {benchmark.putts:.0f} putts per round."

            )


        practice = [

            "10 long putts focusing on pace.",

            "20 putts from 2 metres.",

            "Finish every session with 10 consecutive holed short putts.",

        ]


        return InsightSection(

            status=status,

            assessment=assessment,

            strength=strength,

            opportunity=opportunity,

            practice=practice,

        )
