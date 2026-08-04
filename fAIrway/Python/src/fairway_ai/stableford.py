"""
Stableford points estimation.

Computes Stableford points for a round, using the standard WHS scoring
table applied to each hole's *net* score (gross score adjusted for
handicap strokes received on that hole):

    net double bogey or worse -> 0 points
    net bogey                 -> 1 point
    net par                   -> 2 points
    net birdie                -> 3 points
    net eagle                 -> 4 points
    net albatross             -> 5 points
    (and so on — uncapped on the low-score end)

Course Handicap for the round (how many strokes the player receives in
total) uses the standard WHS formula:

    Course Handicap = Handicap Index x (Slope Rating / 113)
                       + (Course Rating - Par)

...using the player's Handicap Index *as it stood at the time of that
round* (see `HandicapAnalyzer.index_as_of`), not today's value.

The one piece this can't get right without more data: which holes the
extra strokes actually land on. The real rule allocates them by each
hole's Stroke Index (a 1-18 difficulty ranking published on the
scorecard) — this app doesn't store that anywhere, and Golf4Watch's own
pages weren't confirmed to expose it either (see handicap.py's notes on
the general shape of this problem). So strokes here are spread as
evenly as possible across the holes actually played, in hole-number
order, rather than weighted toward the hardest holes. This is flagged
explicitly on every result (`StablefordResult.is_estimate`) rather than
presented as if it were exact.
"""

from __future__ import annotations

from dataclasses import dataclass

from fairway_ai.handicap import HandicapAnalyzer


@dataclass
class StablefordResult:

    total: int

    per_hole: list[int]
    """Points per hole, in the same order as the holes passed in."""

    is_estimate: bool = True
    """Always True today — stroke allocation isn't from a real stroke
    index (see module docstring). Kept as a field so a future version
    with real stroke-index data could flip this without changing the
    shape callers depend on."""


class StablefordCalculator:

    def __init__(
        self,
        repository,
    ):

        self._repository = repository

        self._handicap = HandicapAnalyzer(repository)

    def for_round(
        self,
        course: str,
        played_at,
        holes: list,
    ) -> StablefordResult | None:
        """
        `holes` is any sequence of objects with `.par` and `.score`
        (e.g. the `Hole` objects `HTMLRoundParser` already produces) —
        in hole-played order.

        Returns None when Stableford can't be estimated at all: the
        course has no entry in `course_ratings` (see Settings), or
        there isn't yet enough round history before this date to have
        a Handicap Index.
        """

        rating = self._handicap.course_rating(course)

        if rating is None:
            return None

        handicap = self._handicap.index_as_of(played_at)

        if handicap.index is None:
            return None

        holes_played = len(holes)

        if holes_played == 0:
            return None

        total_par = sum(hole.par for hole in holes)

        scale = holes_played / rating.rating_basis_holes

        scaled_course_rating = rating.course_rating * scale

        course_handicap = round(

            handicap.index * (rating.slope_rating / 113)
            + (scaled_course_rating - total_par)

        )

        strokes_per_hole = self._allocate_strokes(
            course_handicap,
            holes_played,
        )

        per_hole_points = [

            self._points(
                net_score=hole.score - strokes,
                par=hole.par,
            )

            for hole, strokes in zip(holes, strokes_per_hole)

        ]

        return StablefordResult(
            total=sum(per_hole_points),
            per_hole=per_hole_points,
        )

    @staticmethod
    def _allocate_strokes(
        course_handicap: int,
        holes_played: int,
    ) -> list[int]:
        """
        Spreads `course_handicap` strokes as evenly as possible across
        `holes_played` holes, in hole order — see the module docstring
        for why this isn't the real per-hole allocation (no stroke
        index data available). Handles a negative course handicap (a
        plus-handicap player, giving strokes back) the same way, just
        in the other direction.
        """

        sign = 1 if course_handicap >= 0 else -1

        magnitude = abs(course_handicap)

        base = magnitude // holes_played

        remainder = magnitude % holes_played

        return [

            sign * (
                base + (1 if hole_index < remainder else 0)
            )

            for hole_index in range(holes_played)

        ]

    @staticmethod
    def _points(
        net_score: int,
        par: int,
    ) -> int:

        return max(
            0,
            2 - (net_score - par),
        )

