"""
Performance Index.

Converts PerformanceStats into a simple
3×3 performance grid.

Positive = better than your own average.
Negative = worse than your own average.
"""

from __future__ import annotations

from dataclasses import dataclass

from .performance import PerformanceStats


# ---------------------------------------------------------
# Models
# ---------------------------------------------------------

@dataclass(frozen=True)
class PerformanceRow:

    tee_game: float

    approach: float

    putting: float


@dataclass(frozen=True)
class PerformanceIndex:

    last_round: PerformanceRow

    recent: PerformanceRow

    overall: PerformanceRow


# ---------------------------------------------------------
# Analyzer
# ---------------------------------------------------------

class PerformanceIndexAnalyzer:


    def __init__(
        self,
        stats: PerformanceStats,
    ):

        self.stats = stats


    # ---------------------------------------------------------
    # Analyze
    # ---------------------------------------------------------

    def analyze(
        self,
    ) -> PerformanceIndex:


        #
        # Tee Game
        #

        last_tee = self._tee_game(

            self.stats.last_round_driver_distance,

            self.stats.driver_distance,

        )


        recent_tee = self._tee_game(

            self.stats.recent_driver_distance,

            self.stats.driver_distance,

        )


        #
        # Approach
        #

        last_approach = self._approach(

            self.stats.last_round_gir,

            self.stats.last_round_green_reached,

            self.stats.gir,

            self.stats.green_reached,

        )


        recent_approach = self._approach(

            self.stats.recent_gir,

            self.stats.recent_green_reached,

            self.stats.gir,

            self.stats.green_reached,

        )


        #
        # Putting
        #

        last_putting = self._putting(

            self.stats.last_round_putts,

            self.stats.putts_per_hole,

        )


        recent_putting = self._putting(

            self.stats.recent_putts_per_hole,

            self.stats.putts_per_hole,

        )


        return PerformanceIndex(

            last_round=PerformanceRow(

                tee_game=round(last_tee, 2),

                approach=round(last_approach, 2),

                putting=round(last_putting, 2),

            ),


            recent=PerformanceRow(

                tee_game=round(recent_tee, 2),

                approach=round(recent_approach, 2),

                putting=round(recent_putting, 2),

            ),


            overall=PerformanceRow(

                tee_game=round(

                    self._tee_game(

                        self.stats.ten_round_driver_distance,

                        self.stats.driver_distance,

                    ),

                    2

                ),


                approach=round(

                    self._approach(

                        self.stats.ten_round_gir,

                        self.stats.ten_round_green_reached,

                        self.stats.gir,

                        self.stats.green_reached,

                    ),

                    2

                ),


                putting=round(

                    self._putting(

                        self.stats.ten_round_putts_per_hole,

                        self.stats.putts_per_hole,

                    ),

                    2

                ),

            ),

        )


    # ---------------------------------------------------------
    # Tee Game
    # ---------------------------------------------------------

    def _tee_game(

        self,

        value: float,

        average: float,

    ) -> float:

        #
        # Every 10 metres ≈ 1 point.
        #

        return (

            value - average

        ) / 10.0


    # ---------------------------------------------------------
    # Approach
    # ---------------------------------------------------------

    def _approach(

        self,

        gir: float,

        green_reached: float,

        gir_average: float,

        green_average: float,

    ) -> float:

        gir_score = (

            gir - gir_average

        ) / 10.0


        green_score = (

            green_reached - green_average

        ) / 10.0


        return (

            gir_score

            + green_score

        ) / 2.0


    # ---------------------------------------------------------
    # Putting
    # ---------------------------------------------------------

    def _putting(

        self,

        value: float,

        average: float,

    ) -> float:

        #
        # Lower is better.
        #

        return (

            average - value

        )
