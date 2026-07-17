"""
Performance benchmarks used throughout Fairway AI.

The static benchmark values are used by the
Dashboard, Performance and Trends views.

The Strokes Gained benchmark engine builds
dynamic expected values from the player's own
historical rounds.
"""

from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass
from dataclasses import field

from .strokes import HoleAnalysis


# ---------------------------------------------------------
# Dashboard
# ---------------------------------------------------------

@dataclass(frozen=True)
class DashboardBenchmarks:

    target_handicap: float = 18.0


# ---------------------------------------------------------
# Tee Game
# ---------------------------------------------------------

@dataclass(frozen=True)
class TeeGameBenchmarks:

    driver_distance: float = 210.0

    fairways_hit: float = 55.0


# ---------------------------------------------------------
# Approach
# ---------------------------------------------------------

@dataclass(frozen=True)
class ApproachBenchmarks:

    gir: float = 20.0

    green_reached: float = 55.0


# ---------------------------------------------------------
# Putting
# ---------------------------------------------------------

@dataclass(frozen=True)
class PuttingBenchmarks:

    putts: float = 36.0

    three_putts: float = 2.0


# ---------------------------------------------------------
# Scoring
# ---------------------------------------------------------

@dataclass(frozen=True)
class ScoringBenchmarks:

    average_score: float = 90.0

    average_vs_par: float = 18.0

    par3_average: float = 3.7

    par4_average: float = 4.9

    par5_average: float = 5.7


# ---------------------------------------------------------
# Trends
# ---------------------------------------------------------

@dataclass(frozen=True)
class TrendBenchmarks:

    improving: float = 0.0


# ---------------------------------------------------------
# Strokes Gained
# ---------------------------------------------------------

@dataclass(frozen=True)
class TeeBenchmark:

    club: str

    min_distance: int

    max_distance: int

    expected_remaining: float

    samples: int


@dataclass(frozen=True)
class ApproachBenchmark:

    club: str

    min_distance: int

    max_distance: int

    expected_remaining: float

    samples: int


class StrokesGainedBenchmarks:


    #
    # Ignore obvious tracking errors
    #

    MIN_DRIVER_DISTANCE = 150

    MIN_SAMPLE_SIZE = 3

    DISTANCE_BUCKET = 20


    def __init__(self):

        self.tee: list[TeeBenchmark] = []

        self.approach: list[ApproachBenchmark] = []


    # ---------------------------------------------------------
    # Helpers
    # ---------------------------------------------------------

    def _bucket(
        self,
        distance: float,
    ) -> int:

        return (

            int(distance)

            // self.DISTANCE_BUCKET

        ) * self.DISTANCE_BUCKET


    def _valid_tee_shot(
        self,
        club: str,
        distance: float,
    ) -> bool:

        if (

            club == "Driver"

            and

            distance < self.MIN_DRIVER_DISTANCE

        ):

            return False

        return True

    # ---------------------------------------------------------
    # Build
    # ---------------------------------------------------------

    def build(
        self,
        holes: list[HoleAnalysis],
    ) -> None:

        tee_buckets = defaultdict(
            list
        )

        approach_buckets = defaultdict(
            list
        )

        for hole in holes:

            if not hole.usable:

                continue

            #
            # Tee shot
            #

            tee = hole.tee_shot

            if tee is not None:

                if self._valid_tee_shot(

                    tee.club,

                    tee.distance,

                ):

                    bucket = (

                        tee.club,

                        self._bucket(
                            tee.distance
                        ),

                    )

                    remaining = (

                        len(
                            hole.approach_shots
                        )

                        + hole.putts

                    )

                    tee_buckets[
                        bucket
                    ].append(
                        remaining
                    )

            #
            # Approach shots
            #

            total = len(
                hole.approach_shots
            )

            for index, shot in enumerate(

                hole.approach_shots

            ):

                bucket = (

                    shot.club,

                    self._bucket(
                        shot.distance
                    ),

                )

                remaining = (

                    total

                    - index

                    - 1

                    + hole.putts

                )

                approach_buckets[
                    bucket
                ].append(
                    remaining
                )

        #
        # Tee benchmarks
        #

        self.tee.clear()

        for (

            club,

            start,

        ), values in sorted(

            tee_buckets.items()

        ):

            if (

                len(values)

                < self.MIN_SAMPLE_SIZE

            ):

                continue

            self.tee.append(

                TeeBenchmark(

                    club=club,

                    min_distance=start,

                    max_distance=(
                        start
                        + self.DISTANCE_BUCKET
                        - 1
                    ),

                    expected_remaining=(

                        sum(values)

                        / len(values)

                    ),

                    samples=len(values),

                )

            )

        #
        # Approach benchmarks
        #

        self.approach.clear()

        for (

            club,

            start,

        ), values in sorted(

            approach_buckets.items()

        ):

            if (

                len(values)

                < self.MIN_SAMPLE_SIZE

            ):

                continue

            self.approach.append(

                ApproachBenchmark(

                    club=club,

                    min_distance=start,

                    max_distance=(

                        start
                        + self.DISTANCE_BUCKET
                        - 1

                    ),

                    expected_remaining=(

                        sum(values)

                        / len(values)

                    ),

                    samples=len(values),

                )

            )

        
    # ---------------------------------------------------------
    # Lookup Tee
    # ---------------------------------------------------------

    def expected_tee(
        self,
        club: str,
        distance: float,
    ) -> float | None:

        candidates = [

            benchmark

            for benchmark in self.tee

            if benchmark.club == club

        ]

        if not candidates:

            return None

        #
        # Exact bucket
        #

        for benchmark in candidates:

            if (

                benchmark.min_distance

                <= distance

                <= benchmark.max_distance

            ):

                return benchmark.expected_remaining

        #
        # Nearest bucket
        #

        target = self._bucket(
            distance
        )

        nearest = min(

            candidates,

            key=lambda benchmark: abs(

                benchmark.min_distance

                - target

            ),

        )

        return nearest.expected_remaining


    # ---------------------------------------------------------
    # Lookup Approach
    # ---------------------------------------------------------

    def expected_approach(
        self,
        club: str,
        distance: float,
    ) -> float | None:

        candidates = [

            benchmark

            for benchmark in self.approach

            if benchmark.club == club

        ]

        if not candidates:

            return None

        #
        # Exact bucket
        #

        for benchmark in candidates:

            if (

                benchmark.min_distance

                <= distance

                <= benchmark.max_distance

            ):

                return benchmark.expected_remaining

        #
        # Nearest bucket
        #

        target = self._bucket(
            distance
        )

        nearest = min(

            candidates,

            key=lambda benchmark: abs(

                benchmark.min_distance

                - target

            ),

        )

        return nearest.expected_remaining

# ---------------------------------------------------------
# Benchmarks
# ---------------------------------------------------------

@dataclass
class Benchmarks:

    dashboard: DashboardBenchmarks = DashboardBenchmarks()

    tee_game: TeeGameBenchmarks = TeeGameBenchmarks()

    approach: ApproachBenchmarks = ApproachBenchmarks()

    putting: PuttingBenchmarks = PuttingBenchmarks()

    scoring: ScoringBenchmarks = ScoringBenchmarks()

    trends: TrendBenchmarks = TrendBenchmarks()

    strokes_gained: StrokesGainedBenchmarks = field(
        default_factory=StrokesGainedBenchmarks
    )


BENCHMARKS = Benchmarks()
