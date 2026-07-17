"""
Default benchmark profiles.

These values define the expected performance for each handicap range.

User settings may override any individual benchmark by selecting
"Custom" instead of "Auto".
"""

from __future__ import annotations


PROFILES = {

    "30+": {

        "name": "30+",

        "driver_distance": 175,
        "gir": 8,
        "putts": 38,

        "recent_rounds": 5,
        "driver_filter": 170,

        "minimum_club_samples": 20,
        "strokes_gained_bucket": 20,

    },

    "21-30": {

        "name": "21-30",

        "driver_distance": 190,
        "gir": 12,
        "putts": 37,

        "recent_rounds": 5,
        "driver_filter": 180,

        "minimum_club_samples": 25,
        "strokes_gained_bucket": 20,

    },

    "16-20": {

        "name": "16-20",

        "driver_distance": 205,
        "gir": 18,
        "putts": 36,

        "recent_rounds": 5,
        "driver_filter": 190,

        "minimum_club_samples": 30,
        "strokes_gained_bucket": 20,

    },

    "11-15": {

        "name": "11-15",

        "driver_distance": 220,
        "gir": 25,
        "putts": 34,

        "recent_rounds": 8,
        "driver_filter": 200,

        "minimum_club_samples": 35,
        "strokes_gained_bucket": 20,

    },

    "6-10": {

        "name": "6-10",

        "driver_distance": 235,
        "gir": 35,
        "putts": 33,

        "recent_rounds": 10,
        "driver_filter": 210,

        "minimum_club_samples": 40,
        "strokes_gained_bucket": 20,

    },

    "Scratch": {

        "name": "Scratch",

        "driver_distance": 250,
        "gir": 50,
        "putts": 31,

        "recent_rounds": 12,
        "driver_filter": 220,

        "minimum_club_samples": 50,
        "strokes_gained_bucket": 20,

    },

}
