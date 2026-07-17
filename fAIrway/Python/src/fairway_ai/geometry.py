"""
Geometry utilities for Fairway AI.

This module converts GPS coordinates into local metric coordinates and
provides common geometric calculations used throughout the application.
"""

from __future__ import annotations

import math

EARTH_RADIUS = 6_371_000.0  # metres


# ----------------------------------------------------------------------
# Coordinate conversion
# ----------------------------------------------------------------------

def latlon_to_xy(
    lat0: float,
    lon0: float,
    lat1: float,
    lon1: float,
) -> tuple[float, float]:
    """
    Convert two GPS coordinates to local X/Y coordinates in metres.

    The origin is the first coordinate.

    Returns:
        (x, y)

    where:
        x = East (+)
        y = North (+)

    Uses the equirectangular approximation, which is accurate to within
    a few centimetres over golf-shot distances.
    """

    lat0_rad = math.radians(lat0)
    lat1_rad = math.radians(lat1)

    lon0_rad = math.radians(lon0)
    lon1_rad = math.radians(lon1)

    x = (
        (lon1_rad - lon0_rad)
        * math.cos((lat0_rad + lat1_rad) / 2)
        * EARTH_RADIUS
    )

    y = (
        lat1_rad - lat0_rad
    ) * EARTH_RADIUS

    return x, y


# ----------------------------------------------------------------------
# Distance
# ----------------------------------------------------------------------

def distance(
    x: float,
    y: float,
) -> float:
    """
    Euclidean distance from the origin.
    """

    return math.hypot(x, y)


# ----------------------------------------------------------------------
# Bearing
# ----------------------------------------------------------------------

def bearing(
    x: float,
    y: float,
) -> float:
    """
    Bearing in degrees.

    0°   = North
    90°  = East
    180° = South
    270° = West
    """

    angle = math.degrees(
        math.atan2(x, y)
    )

    return (angle + 360.0) % 360.0


# ----------------------------------------------------------------------
# Vector helpers
# ----------------------------------------------------------------------

def unit_vector(
    x: float,
    y: float,
) -> tuple[float, float]:
    """
    Return the unit vector.

    If the vector has zero length,
    (0.0, 0.0) is returned.
    """

    length = distance(x, y)

    if length == 0:
        return 0.0, 0.0

    return x / length, y / length


def dot(
    ax: float,
    ay: float,
    bx: float,
    by: float,
) -> float:
    """
    Dot product.
    """

    return ax * bx + ay * by


def cross(
    ax: float,
    ay: float,
    bx: float,
    by: float,
) -> float:
    """
    2D cross product.

    Positive = B is left of A
    Negative = B is right of A
    """

    return ax * by - ay * bx


# ----------------------------------------------------------------------
# Rotation
# ----------------------------------------------------------------------

def rotate(
    x: float,
    y: float,
    angle_degrees: float,
) -> tuple[float, float]:
    """
    Rotate a vector counter-clockwise around the origin.
    """

    angle = math.radians(angle_degrees)

    c = math.cos(angle)
    s = math.sin(angle)

    xr = x * c - y * s
    yr = x * s + y * c

    return xr, yr