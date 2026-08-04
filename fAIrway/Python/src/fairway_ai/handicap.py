"""
Handicap Index estimation.

Computes an unofficial, WHS-inspired Handicap Index estimate from the
player's round history, using real course rating/slope data for the
courses they've actually played — stored in the `course_ratings` table
(see `schema.py`), editable from Settings.

This is NOT an official USGA/R&A/EGA/NGF Handicap Index. It exists
because Golf4Watch itself doesn't expose course rating/slope anywhere
in the pages this app scrapes, and the app previously just hardcoded a
made-up number in three different, disagreeing places (0.0 in this
dashboard endpoint, 20.9 in the AI insight prompts, 21 in one prompt's
prose) — none of which were ever computed from anything.

Formula (World Handicap System):

    Differential = (113 / Slope Rating) x (Adjusted Gross Score - Course Rating)

Handicap Index = average of the best N of the most recent 20
combined 18-hole-equivalent differentials, where N and a small
adjustment depend on how many are available — see `_ROUNDS_TABLE`,
mirroring WHS Rule 5.1's table for players with fewer than 20 scores.
9-hole rounds are paired chronologically and summed into one combined
differential each (WHS Rule 4.1) before entering that pool — see
`_differentials` — rather than each counting as its own full-weight
entry, which would badly overweight 9-hole rounds for a player who
plays a lot of them.

Simplifications from the full WHS spec, clearly noted:
- "Adjusted Gross Score" here caps each hole at double bogey
  (par + 2). The official WHS "Net Double Bogey" cap also factors in
  handicap strokes received per hole, via that hole's stroke index —
  this app's data doesn't currently store a stroke index per hole, so
  this is a slightly more generous cap for higher-handicap players than
  the official rule would allow.
- No Playing Conditions Calculation (PCC) adjustment.
- Each course's rating/slope was originally sourced from public course
  databases and scorecards (GolfPass, LeadingCourses, 18Birdies,
  Wikipedia, club/federation sites) rather than an official ratings
  database — see the `note` column on each `course_ratings` row for its
  source and confidence, editable from Settings. Treat these as
  good-faith estimates unless marked otherwise; if precision matters,
  verify against the club's current official scorecard.
- Rounds at courses with no entry in `course_ratings` are skipped
  entirely, since a differential can't be computed without a real
  rating and slope for that course.
- There's no way to tell a casual round from an official qualifying
  round here — Golf4Watch's pages don't expose that distinction, and
  `html_round.py` only ever extracts hole-by-hole par/score/putts. So
  every round at a known course counts toward this estimate, whether
  or not it was ever posted for handicap purposes. This is a real,
  accepted gap between this estimate and an official index (confirmed
  with the player, not something to try to work around further without
  a source for that flag).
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


def _isoformat(value) -> str:
    """
    Normalizes a date-like value to an ISO 8601 string (matching the
    convention `api.py` already uses when sending dates to Swift),
    whether `value` is a raw `datetime` from the database or already a
    string — needed because `up_to` in `_dated_differentials` can be
    either, depending on the caller (a real `datetime` from most
    callers, or an already-isoformatted string from `breakdown()`'s
    history, which calls `index_as_of()` with dates it got back from
    this same module). Comparing a plain `str(datetime)` against an
    isoformat string would silently compare inconsistent formats (a
    space separator vs. "T"), so both sides need to go through this
    first.
    """

    if hasattr(value, "isoformat"):
        return value.isoformat()

    return str(value)


@dataclass(frozen=True)
class CourseRating:
    """
    Course Rating and Slope Rating for one course, at the hole count
    (`rating_basis_holes`) the numbers were sourced for. Loaded from the
    `course_ratings` table (see `schema.py` / `Repository`) — previously
    a hardcoded dict here, moved to the database so Settings can let the
    player add or correct these themselves instead of needing a code
    change every time.
    """

    course_rating: float
    slope_rating: int
    rating_basis_holes: int
    note: str = ""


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


@dataclass
class DifferentialEntry:
    """One entry in the recent-differentials list — `counted` marks
    whether it's one of the "best N" actually feeding into the current
    index, versus just sitting in the pool unused."""

    date: str
    differential: float
    counted: bool


@dataclass
class HandicapHistoryPoint:
    """The index as it stood at one point in time — one of these per
    entry in the recent window, used to draw a trend line."""

    date: str
    index: float | None


@dataclass
class HandicapBreakdown:

    current_index: float | None
    rounds_used: int
    entries: list[DifferentialEntry]
    history: list[HandicapHistoryPoint]

    is_plausible: bool
    """A real Handicap Index essentially never goes negative for a
    recreational player — genuine plus-handicaps belong to elite,
    at-or-below-scratch golfers. This flags a negative index as worth a
    second look rather than silently trusting it, since a wrong course
    rating/slope is exactly the kind of mistake that produces one (see
    the Kromme Rijn 9-vs-18 mixup this was built after)."""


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

        self._course_ratings = self._load_course_ratings()

    def _load_course_ratings(self) -> dict[str, CourseRating]:

        return {

            row.course: CourseRating(
                course_rating=row.course_rating,
                slope_rating=row.slope_rating,
                rating_basis_holes=row.rating_basis_holes,
                note=row.note or "",
            )

            for row in self._repository.get_course_ratings()

        }

    def course_rating(
        self,
        course: str,
    ) -> CourseRating | None:
        """
        Public so StablefordCalculator (which already holds a
        HandicapAnalyzer for the index-as-of lookup) can reuse the same
        loaded ratings instead of hitting the database a second time.
        """

        return self._course_ratings.get(course)

    def analyze(self) -> HandicapResult:
        """
        The current Handicap Index, from all rated rounds played so far.
        """

        return self._result_from_differentials(
            self._differentials()
        )

    def breakdown(self) -> HandicapBreakdown:
        """
        The same current index as `analyze()`, plus the receipts: which
        of the last up-to-20 differentials are actually the "best N"
        counting toward it, and what the index looked like at each
        point along the way — backs the handicap card's chart and
        differentials list.
        """

        recent = self._dated_differentials()[-20:]

        count, _ = _ROUNDS_TABLE.get(
            len(recent),
            (8, 0.0),
        )

        # Indices into `recent`, ranked best (lowest) differential
        # first — using positions rather than matching on the float
        # values themselves avoids any floating-point equality
        # weirdness if two differentials happen to land very close
        # together.
        ranked_indices = sorted(
            range(len(recent)),
            key=lambda i: recent[i][1],
        )

        counted_indices = set(
            ranked_indices[:count]
        )

        entries = [

            DifferentialEntry(
                date=date,
                differential=round(value, 1),
                counted=(i in counted_indices),
            )

            for i, (date, value) in enumerate(recent)

        ]

        # Reuses analyze() rather than re-deriving the average +
        # adjustment here a second time, so this can never quietly
        # drift out of sync with the number actually shown elsewhere.
        current = self.analyze()

        history = [

            HandicapHistoryPoint(
                date=date,
                index=self.index_as_of(date).index,
            )

            for date, _ in recent

        ]

        return HandicapBreakdown(
            current_index=current.index,
            rounds_used=current.rounds_used,
            entries=entries,
            history=history,
            is_plausible=(
                current.index is None
                or current.index >= 0
            ),
        )

    def index_as_of(self, cutoff) -> HandicapResult:
        """
        The Handicap Index as it stood at a specific point in time —
        i.e. using only rounds played on or before `cutoff` (a
        `datetime`/`date`, or anything that compares correctly via
        `str(...)`, matching how `played_at` is already handled
        elsewhere in this file).

        This is what a specific round's actual Course Handicap should
        be based on — the player's index at the time they played, not
        whatever it's since become. Used by `stableford.py`.
        """

        return self._result_from_differentials(
            self._differentials(up_to=cutoff)
        )

    def _result_from_differentials(
        self,
        differentials: list[float],
    ) -> HandicapResult:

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

    def _dated_differentials(self, up_to=None) -> list[tuple[str, float]]:
        """
        One (date, differential) pair per *18-hole-equivalent* score,
        in chronological order (oldest first) so callers can take the
        most recent slice off the end.

        `up_to`, if given, excludes any round played after that date —
        this is what makes `index_as_of()` give a genuinely historical
        answer rather than just replaying today's full history.

        Crucially, this does NOT mean one differential per round. WHS
        doesn't let a 9-hole score stand as its own entry in the
        handicap pool — it has to be combined with another 9-hole score
        first (Rule 4.1). Skipping that step was a real bug, not just
        an approximation: this player's round history is mostly 9-hole
        rounds that tend to score much better relative to par than
        their 18-hole rounds do, and since the handicap is built from
        the *best* 8 of the last 20 (not the average), letting each
        9-hole round compete as its own full-weight entry let the
        pool fill up with their easiest rounds and all but ignored the
        harder full rounds — which is exactly the kind of thing that
        can cut a real handicap roughly in half.
        """

        rounds_by_id = {
            round_.id: round_
            for round_ in self._repository.get_rounds()
            if up_to is None or _isoformat(round_.played_at) <= _isoformat(up_to)
        }

        holes_by_round: dict[int, list] = {}

        for hole in self._repository.get_holes():

            holes_by_round.setdefault(
                hole.round_id,
                [],
            ).append(hole)

        dated_rounds = []

        for round_id, holes in holes_by_round.items():

            round_ = rounds_by_id.get(round_id)

            if round_ is None:
                continue

            rating = self.course_rating(round_.course)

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

            dated_rounds.append(
                (
                    round_.played_at,
                    differential,
                    holes_played,
                )
            )

        # Sorting by `str(...)` here to match the defensive pattern
        # already used elsewhere in api.py for this same field, since
        # `played_at` isn't guaranteed to compare cleanly as a raw
        # datetime depending on how the row was read back from SQLite.
        dated_rounds.sort(
            key=lambda item: str(item[0])
        )

        dated_differentials: list[tuple[str, float]] = []

        pending_nine: tuple[object, float] | None = None

        for played_at, differential, holes_played in dated_rounds:

            if holes_played >= 18:

                # A full round stands on its own regardless of how
                # many 9-hole rounds are still waiting to be paired —
                # those remain pending for the next 9 that comes along.
                dated_differentials.append(
                    (_isoformat(played_at), differential)
                )

                continue

            # Anything under 18 holes is treated as a 9 to be paired,
            # matching how this app's round data actually shows up
            # (full 18s or single 9-hole loops) — see the module
            # docstring's notes on rating_basis_holes for the courses
            # this assumes.
            if pending_nine is None:

                pending_nine = (played_at, differential)

            else:

                _, pending_value = pending_nine

                # The later of the two paired rounds' dates — that's
                # when this combined score actually became complete.
                dated_differentials.append(
                    (_isoformat(played_at), pending_value + differential)
                )

                pending_nine = None

        # Any leftover unpaired 9-hole round is deliberately left out
        # here — it isn't a usable score yet, exactly as WHS itself
        # would treat it, rather than something to force into the pool
        # some other way.

        return dated_differentials

    def _differentials(self, up_to=None) -> list[float]:
        """
        Same as `_dated_differentials`, without the dates — what
        `analyze()`/`index_as_of()` actually need.
        """

        return [
            value
            for _, value in self._dated_differentials(up_to)
        ]

