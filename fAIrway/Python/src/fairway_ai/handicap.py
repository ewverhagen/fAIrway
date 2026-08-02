"""
Handicap Index estimation.

Computes an unofficial, WHS-inspired Handicap Index estimate from the
player's round history, using real course rating/slope data for the
courses they've actually played (see COURSE_RATINGS below).

This is NOT an official USGA/R&A/EGA/NGF Handicap Index. It exists
because Golf4Watch itself doesn't expose course rating/slope anywhere
in the pages this app scrapes, and the app previously just hardcoded a
made-up number in three different, disagreeing places (0.0 in this
dashboard endpoint, 20.9 in the AI insight prompts, 21 in one prompt's
prose) — none of which were ever computed from anything.

Formula (World Handicap System):

    Differential = (113 / Slope Rating) x (Adjusted Gross Score - Course Rating)

Handicap Index = average of the best N of the most recent 20
differentials, where N and a small adjustment depend on how many rounds
are available — see `_ROUNDS_TABLE`, mirroring WHS Rule 5.1's table for
players with fewer than 20 scores.

Simplifications from the full WHS spec, clearly noted:
- "Adjusted Gross Score" here caps each hole at double bogey
  (par + 2). The official WHS "Net Double Bogey" cap also factors in
  handicap strokes received per hole, via that hole's stroke index —
  this app's data doesn't currently store a stroke index per hole, so
  this is a slightly more generous cap for higher-handicap players than
  the official rule would allow.
- No Playing Conditions Calculation (PCC) adjustment.
- Each course's rating/slope was sourced from public course databases
  and scorecards (GolfPass, LeadingCourses, 18Birdies, Wikipedia,
  club/federation sites) rather than an official ratings database —
  see the `note` on each `CourseRating` entry for its source and
  confidence. Treat these as good-faith estimates; if precision
  matters, verify against the club's current official scorecard.
- Rounds at courses not present in `COURSE_RATINGS` are skipped
  entirely, since a differential can't be computed without a real
  rating and slope for that course.
- Course ratings are stored per the hole-count they were sourced for
  (`rating_basis_holes`) and linearly scaled to the number of holes
  actually played in a given round. Several of these clubs are 9-hole
  courses whose official rating is quoted as an 18-hole-equivalent
  (playing the loop twice) — scaling handles both a 9-hole and an
  18-hole round at the same course consistently, but is still an
  approximation, not the official 9-hole-to-18-hole conversion method.
"""

from __future__ import annotations

from dataclasses import dataclass

from fairway_ai.repository import Repository


@dataclass(frozen=True)
class CourseRating:
    """
    Course Rating and Slope Rating for one course, at the hole count
    (`rating_basis_holes`) the numbers below were actually sourced for.
    """

    course_rating: float
    slope_rating: int
    rating_basis_holes: int
    note: str = ""


# Keyed by the exact course name string as scraped from Golf4Watch (see
# `RoundSummary.course`, i.e. the `rounds.course` column) — must match
# exactly, including quirks like "zonder hazards", for a round to be
# picked up here at all.
COURSE_RATINGS: dict[str, CourseRating] = {

    "Amelisweerd": CourseRating(
        course_rating=70.0,
        slope_rating=129,
        rating_basis_holes=18,
        note=(
            "Slope confirmed for the 18-hole main course (GolfPass). "
            "Course rating is a rough estimate — not directly confirmed "
            "from a public source; verify against the club's current "
            "scorecard if precision matters."
        ),
    ),

    "Krommerijn": CourseRating(
        course_rating=69.7,
        slope_rating=125,
        rating_basis_holes=18,
        note=(
            "Men's yellow tees (Wikipedia / BunnikSamen); this club's "
            "official rating is quoted for the 9-hole loop played "
            "twice (par 70 total). GolfPass separately lists slope as "
            "130 for this course — small discrepancies like this "
            "happen when ratings are re-certified over time."
        ),
    ),

    "Nieuwegeinse Golfclub zonder hazards": CourseRating(
        course_rating=69.4,
        slope_rating=136,
        rating_basis_holes=18,
        note=(
            "Course now trades as 'De Utrechtse'. Rating/slope from "
            "GolfPass, men's tees, for the 9-hole loop played twice "
            "(quoted there as a par-70 'Championship Course'). The "
            "'zonder hazards' (without hazards) variant actually played "
            "here has no official rating of its own, so the standard "
            "course's numbers are used as the closest available match — "
            "expect this to slightly overstate difficulty, since hazards "
            "were presumably removed to make it easier."
        ),
    ),

    "De Hoge Dijk Holendrechtbaan": CourseRating(
        course_rating=35.4,
        slope_rating=129,
        rating_basis_holes=9,
        note=(
            "Men's yellow tees, Holendrecht nine specifically (18Birdies) "
            "— this club has multiple nines (Bullewijk, Holendrecht, "
            "Abcoude) with different ratings; make sure this stays "
            "matched to the right one if that ever changes."
        ),
    ),

    "Golfpark Wilnis": CourseRating(
        course_rating=71.3,
        slope_rating=128,
        rating_basis_holes=18,
        note=(
            "Yellow tees, men (18Birdies). White/championship tees rate "
            "higher (72.3-73.1 / 133-144 depending on source) — adjust "
            "here if these rounds were actually played from further "
            "back."
        ),
    ),

    "Schaerweijde Golf": CourseRating(
        course_rating=27.0,
        slope_rating=103,
        rating_basis_holes=9,
        note=(
            "Slope confirmed (GolfPass). Course rating is a rough "
            "estimate for this short, mostly-par-3 9-hole course (8 "
            "par-3s, 1 par-4) — not directly confirmed from a public "
            "source."
        ),
    ),

    "Boschbaan": CourseRating(
        course_rating=32.6,
        slope_rating=122,
        rating_basis_holes=9,
        note="Golfpark Spanderbosch, 9-hole course (GolfPass).",
    ),

}


@dataclass
class HandicapResult:

    index: float | None
    """None when there isn't enough rated round history yet — WHS
    requires at least 3 scores before an index can be estimated at
    all."""

    rounds_used: int

    is_estimate: bool = True
    """Always True today — see the module docstring for why. Kept as a
    field so a future, more rigorous implementation could flip this
    without changing the shape callers depend on."""


# Number of best differentials to average, and the adjustment applied
# afterwards, by how many rated rounds are available — mirrors WHS's
# own table for players with fewer than 20 scores (Rules of
# Handicapping, Rule 5.1).
_ROUNDS_TABLE: dict[int, tuple[int, float]] = {
    3: (1, -2.0),
    4: (1, -1.0),
    5: (1, 0.0),
    6: (2, -1.0),
    7: (2, -1.0),
    8: (2, -1.0),
    9: (3, -0.5),
    10: (3, -0.5),
    11: (3, -0.5),
    12: (4, 0.0),
    13: (4, 0.0),
    14: (4, 0.0),
    15: (5, 0.0),
    16: (5, 0.0),
    17: (6, 0.0),
    18: (7, 0.0),
    19: (8, 0.0),
    20: (8, 0.0),
}


class HandicapAnalyzer:
    """
    Estimates a Handicap Index from the player's round history.
    """

    def __init__(self, repository: Repository):

        self._repository = repository

    def analyze(self) -> HandicapResult:

        differentials = self._differentials()

        if len(differentials) < 3:

            return HandicapResult(
                index=None,
                rounds_used=len(differentials),
            )

        # Most recent 20 differentials only.
        recent = differentials[-20:]

        count, adjustment = _ROUNDS_TABLE.get(
            len(recent),
            (8, 0.0),
        )

        best = sorted(recent)[:count]

        average = sum(best) / len(best)

        index = round(average + adjustment, 1)

        return HandicapResult(
            index=index,
            rounds_used=len(recent),
        )

    def _differentials(self) -> list[float]:
        """
        One differential per round played at a known course, in
        chronological order (oldest first) so `analyze()` can take the
        most recent slice off the end.
        """

        rounds_by_id = {
            round_.id: round_
            for round_ in self._repository.get_rounds()
        }

        holes_by_round: dict[int, list] = {}

        for hole in self._repository.get_holes():

            holes_by_round.setdefault(
                hole.round_id,
                [],
            ).append(hole)

        dated_differentials = []

        for round_id, holes in holes_by_round.items():

            round_ = rounds_by_id.get(round_id)

            if round_ is None:
                continue

            rating = COURSE_RATINGS.get(round_.course)

            if rating is None:
                continue

            holes_played = len(holes)

            scale = holes_played / rating.rating_basis_holes

            scaled_course_rating = rating.course_rating * scale

            adjusted_gross_score = sum(
                min(hole.score, hole.par + 2)
                for hole in holes
            )

            differential = (
                (113 / rating.slope_rating)
                * (adjusted_gross_score - scaled_course_rating)
            )

            dated_differentials.append(
                (round_.played_at, differential)
            )

        # Sorting by `str(...)` here to match the defensive pattern
        # already used elsewhere in api.py for this same field, since
        # `played_at` isn't guaranteed to compare cleanly as a raw
        # datetime depending on how the row was read back from SQLite.
        dated_differentials.sort(
            key=lambda item: str(item[0])
        )

        return [
            value
            for _, value in dated_differentials
        ]
