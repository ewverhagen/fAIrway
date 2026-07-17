"""
Core domain models for Fairway AI.

Compatible with Python 3.9+
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime



@dataclass
class RoundSummary:

    id: int

    played_at: datetime

    course: str

    score: int

# ---------------------------------------------------------
# Hole
# ---------------------------------------------------------

@dataclass
class Hole:

    round_id: int

    hole: int

    par: int

    score: int

    putts: int

@dataclass
class Shot:

    id: int

    round_id: int

    hole: int

    club: str

    distance: int

    good: bool

    lat_start: float

    lon_start: float

    lat_end: float

    lon_end: float



@dataclass
class ShotWithRound:

    id: int

    round_id: int

    hole: int

    hole_index: int

    club: str

    distance: int

    good: bool

    lat_start: float

    lon_start: float

    lat_end: float

    lon_end: float

    played_at: datetime

    course: str

    score: int



@dataclass
class NormalizedShot:

    club: str

    forward: float

    lateral: float

    distance: float

    good: bool
