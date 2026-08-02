"""
Public models exposed by the Fairway AI API.

These models are the stable contract between the analytics engine
and applications such as the macOS app.

The internal analytics engine is free to evolve without affecting
applications, as long as these models remain stable.
"""

from __future__ import annotations

from dataclasses import dataclass, field


# ----------------------------------------------------------------------
# Dashboard
# ----------------------------------------------------------------------

@dataclass
class Dashboard:

    handicap: float | None

    rounds_played: int

    total_shots: int

    average_score: float

    best_score: int

    worst_score: int

    last_round_score: int | None = None

    last_course: str | None = None

    driver_average: float | None = None

    ai_insight: str = ""


# ----------------------------------------------------------------------
# Round
# ----------------------------------------------------------------------

@dataclass
class Round:

    id: str

    course: str

    date: str

    score: int
    
    holes_played: int

    stableford: int

    fairways: float

    gir: float

    putts: int

    driving_distance: float


# ----------------------------------------------------------------------
# Club
# ----------------------------------------------------------------------

@dataclass
class Club:

    id: str

    name: str

    average_distance: float

    longest_distance: float

    shortest_distance: float

    average_offline: float

    shots_recorded: int

# ----------------------------------------------------------------------
# Club Detail
# ----------------------------------------------------------------------

@dataclass
class ClubDetail:

    name: str

    shots_recorded: int

    average_distance: float

    longest_distance: float

    shortest_distance: float

    average_forward: float

    average_lateral: float

    std_forward: float

    std_lateral: float
    
    p50_forward: float
    
    p50_lateral: float

    p95_forward: float

    p95_lateral: float

    correlation_forward_lateral: float

# ----------------------------------------------------------------------
# Performance
# ----------------------------------------------------------------------

@dataclass
class Performance:

    handicap: float

    average_score: float

    average_putts: float

    fairways_hit: float

    greens_in_regulation: float

    driving_distance: float


# ---------------------------------------------------------
# Performance Index
# ---------------------------------------------------------

@dataclass
class PerformanceIndexRow:

    tee_game: float

    approach: float

    putting: float


@dataclass
class PerformanceIndex:

    last_round: PerformanceIndexRow

    recent: PerformanceIndexRow

    overall: PerformanceIndexRow


# ----------------------------------------------------------------------
# Collections
# ----------------------------------------------------------------------

@dataclass
class Rounds:

    items: list[Round] = field(default_factory=list)


@dataclass
class Clubs:

    items: list[Club] = field(default_factory=list)

