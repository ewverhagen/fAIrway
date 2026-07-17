"""
Fairway AI Settings

Loads the active handicap profile and exposes
resolved analytics benchmarks.

Custom overrides will be added later.
"""

from __future__ import annotations

from dataclasses import dataclass, asdict

from fairway_ai.settings_profiles import PROFILES


# ---------------------------------------------------------
# Active profile
# ---------------------------------------------------------

ACTIVE_PROFILE = "11-15"


# ---------------------------------------------------------
# Settings model
# ---------------------------------------------------------

@dataclass
class Settings:

    profile: str

    recent_rounds: int

    driver_filter: int

    minimum_club_samples: int

    strokes_gained_bucket: int

    driver_distance: int

    gir: int

    putts: int



# ---------------------------------------------------------
# Load profile
# ---------------------------------------------------------

def load_settings() -> Settings:

    profile = PROFILES[ACTIVE_PROFILE]

    return Settings(

        profile=ACTIVE_PROFILE,

        recent_rounds=
            profile["recent_rounds"],

        driver_filter=
            profile["driver_filter"],

        minimum_club_samples=
            profile["minimum_club_samples"],

        strokes_gained_bucket=
            profile["strokes_gained_bucket"],

        driver_distance=
            profile["driver_distance"],

        gir=
            profile["gir"],

        putts=
            profile["putts"],

    )


# ---------------------------------------------------------
# Dictionary export
# ---------------------------------------------------------

def settings_dict() -> dict:

    return asdict(
        load_settings()
    )
