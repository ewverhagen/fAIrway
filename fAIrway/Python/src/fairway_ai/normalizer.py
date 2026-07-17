"""
Normalize golf shot vectors.

A normalized shot is expressed in a local coordinate system:

    forward  -> direction of the shot
    lateral  -> left (-) / right (+)

This allows shots from different holes and courses to be
compared directly.
"""

from __future__ import annotations

import math

from fairway_ai.models import NormalizedShot
from fairway_ai.vector import ShotVector


def normalize(
    shot: ShotVector,
) -> NormalizedShot:
    """
    Rotate a shot vector into a local coordinate system.

    The forward axis is aligned with the shot direction.

    Parameters
    ----------
    shot
        Shot vector in global coordinates.

    Returns
    -------
    NormalizedShot
    """

    theta = math.radians(shot.bearing)

    #
    # Rotate the vector so the shot direction becomes "forward".
    #
    forward = (
        shot.x * math.sin(theta)
        + shot.y * math.cos(theta)
    )

    lateral = (
        shot.x * math.cos(theta)
        - shot.y * math.sin(theta)
    )

    return NormalizedShot(
        club=shot.club,
        forward=forward,
        lateral=lateral,
        distance=shot.vector_length,
        good=shot.good,
    )