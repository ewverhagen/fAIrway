"""
AI Coach

Stage 2

Build a prompt for the language model.

The prompt combines the player's performance
statistics with clear instructions describing
how the AI should analyse the data and the
JSON structure it must return.
"""

from __future__ import annotations

import json

from .performance import PerformanceAnalyzer
from .repository import Repository


class Coach:


    def __init__(

        self,

        repository: Repository,

    ):

        self._performance = PerformanceAnalyzer(

            repository

        )


    # ---------------------------------------------------------
    # Analyse
    # ---------------------------------------------------------

    def analyse(

        self,

    ) -> str:


        performance = (

            self._performance.analyze()

        )


        context = (

            self._build_context(

                performance

            )

        )


        return (

            self._build_prompt(

                context

            )

        )


    # ---------------------------------------------------------
    # Build Context
    # ---------------------------------------------------------

    def _build_context(

        self,

        performance,

    ) -> dict:


        return {

            "last_round": {

                "gir":
                    performance.last_round_gir,

                "greens_reached":
                    performance.last_round_green_reached,

                "putts":
                    performance.last_round_putts,

                "driver_distance":
                    performance.last_round_driver_distance,

            },


            "last_five": {

                "score":
                    performance.recent_score,

                "gir":
                    performance.recent_gir,

                "greens_reached":
                    performance.recent_green_reached,

                "putts":
                    performance.recent_putts_per_hole,

                "driver_distance":
                    performance.recent_driver_distance,

            },


            "last_ten": {

                "score":
                    performance.ten_round_score,

                "gir":
                    performance.ten_round_gir,

                "greens_reached":
                    performance.ten_round_green_reached,

                "putts":
                    performance.ten_round_putts_per_hole,

                "driver_distance":
                    performance.ten_round_driver_distance,

            },


            "trends": {

                "score":
                    performance.score_trend,

                "gir":
                    performance.gir_trend,

                "greens_reached":
                    performance.green_reached_trend,

                "putts":
                    performance.putts_per_hole_trend,

                "driver_distance":
                    performance.driver_trend,

            },

        }


    # ---------------------------------------------------------
    # Build Prompt
    # ---------------------------------------------------------

    def _build_prompt(

        self,

        context: dict,

    ) -> str:


        statistics = json.dumps(

            context,

            indent=4,

        )


        return f"""
You are an experienced PGA golf coach.

Analyse the golfer's performance using ONLY the
statistics supplied below.

Your objectives are:

• Compare the last round with the recent average.
• Compare the recent average with the ten-round average.
• Use the trends to determine whether performance is improving or declining.
• Identify the player's biggest strength.
• Identify the single highest-priority area for improvement.
• Explain your reasoning using the statistics.
• Recommend three practical practice drills.

Keep the tone positive, professional and encouraging.

Do not invent statistics.

Respond ONLY with valid JSON.

JSON format:

{{
    "headline": "",
    "summary": "",
    "strength": "",
    "priority": "",
    "practice": [
        "",
        "",
        ""
    ]
}}

Player statistics:

{statistics}
"""
