"""
Golf4Watch course search results parser.

Golf4Watch's `/courses?q=...` search page doesn't return a plain HTML
list of results — it embeds them as a `searchResults` JS variable used
to populate a map (`<script>var searchResults = [...]</script>`). This
is the exact same "JSON embedded in a script tag" pattern
`html_round.py` already relies on for shot data (`var shots = [...]`),
so this module follows the same approach: extract the variable with a
regex, then `json.loads` it.

This module deliberately does NOT know how to log in or fetch pages —
that's `client.py`'s job (see its own docstring for why that split
exists).
"""

from __future__ import annotations

import json
import re

from dataclasses import dataclass


@dataclass
class Golf4WatchCourseResult:

    uuid: str
    name: str
    hole_count: int
    city: str
    country: str
    lat: float
    lon: float


_SEARCH_RESULTS_PATTERN = re.compile(
    r"var\s+searchResults\s*=\s*(\[.*?\])\s*(?:;|</script>)",
    re.DOTALL,
)


def parse_course_search(
    html: str,
) -> list[Golf4WatchCourseResult]:
    """
    Returns an empty list — rather than raising — if the page doesn't
    contain a `searchResults` variable at all (e.g. Golf4Watch changes
    the page, or a search genuinely returns nothing), since a course
    search coming back empty is a normal, expected outcome for this
    feature, not something that should crash Settings.
    """

    match = _SEARCH_RESULTS_PATTERN.search(html)

    if match is None:
        return []

    try:

        raw_results = json.loads(
            match.group(1)
        )

    except json.JSONDecodeError:

        return []

    results = []

    for item in raw_results:

        try:

            hole_count = int(
                item.get("holeCount", 0)
            )

        except (TypeError, ValueError):

            hole_count = 0

        try:

            lat = float(
                item.get("lat", 0.0)
            )

            lon = float(
                item.get("lon", 0.0)
            )

        except (TypeError, ValueError):

            lat = 0.0
            lon = 0.0

        results.append(

            Golf4WatchCourseResult(
                uuid=item.get("uuid", ""),
                name=item.get("name", ""),
                hole_count=hole_count,
                city=item.get("city", ""),
                country=item.get("country", ""),
                lat=lat,
                lon=lon,
            )

        )

    return results
