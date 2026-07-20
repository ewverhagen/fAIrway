"""
AI Insights

Uses a large language model to analyse the
player's performance and generate personalised
golf coaching.

The module does not calculate statistics.

Instead, it consumes the existing
PerformanceAnalyzer, builds a structured
performance context, submits it to the AI
coach, and converts the response into an
InsightReport.
"""

from __future__ import annotations
from openai import OpenAI

from dataclasses import dataclass
from typing import Any

import json

from fairway_ai.performance import PerformanceAnalyzer
from fairway_ai.repository import Repository


# ---------------------------------------------------------
# Report
# ---------------------------------------------------------


@dataclass
class InsightSection:

    status: str

    assessment: str

    strength: str

    opportunity: str

    practice: list[str]


@dataclass
class InsightReport:

    tee_game: InsightSection

    approach: InsightSection

    putting: InsightSection


# ---------------------------------------------------------
# Analyzer
# ---------------------------------------------------------


class InsightsAnalyzer:


    def __init__(

        self,

        repository: Repository,

    ):

        self._performance = PerformanceAnalyzer(

            repository

        )

        self._client = OpenAI()
    # ---------------------------------------------------------
    # Analyze
    # ---------------------------------------------------------

    def analyze(

        self,

    ) -> InsightReport:
        """
        Analyse the player's performance.

        Workflow:

        1. Collect performance statistics.
        2. Build an AI coaching context.
        3. Construct a prompt.
        4. Submit the prompt to the language model.
        5. Parse the JSON response into an
           InsightReport.
        """

        performance = (

            self._performance.analyze()

        )


        context = (

            self._build_context(

                performance

            )

        )


        prompt = (

            self._build_prompt(

                context

            )

        )


        response = (

            self._call_llm(

                prompt

            )

        )


        return (

            self._parse_response(

                response

            )

        )


    # ---------------------------------------------------------
    # Build Context
    # ---------------------------------------------------------

    def _build_context(

        self,

        performance,

    ) -> dict[str, Any]:
        """
        Build the performance context that will be
        supplied to the language model.

        The context intentionally contains only
        statistics that help the AI identify
        strengths, weaknesses and trends.
        """

        return {

        "player": {

            "handicap": 20.9,

        },

        "lifetime": {

            "average_score": performance.average_score,

            "average_vs_par": performance.average_vs_par,

            "gir": performance.gir,

            "greens_reached": performance.green_reached,

            "driver_distance": performance.driver_distance,

            "putts_per_hole": performance.putts_per_hole,

            "par3_average": performance.par3_average,

            "par4_average": performance.par4_average,

            "par5_average": performance.par5_average,

        },

        "last_round": {

            "gir": performance.last_round_gir,

            "greens_reached": performance.last_round_green_reached,

            "driver_distance": performance.last_round_driver_distance,

            "putts_per_hole": performance.last_round_putts,

        },

        "last_five": {

            "average_score": performance.recent_score,

            "gir": performance.recent_gir,

            "greens_reached": performance.recent_green_reached,

            "driver_distance": performance.recent_driver_distance,

            "putts_per_hole": performance.recent_putts_per_hole,

        },

        "last_ten": {

            "average_score": performance.ten_round_score,

            "gir": performance.ten_round_gir,

            "greens_reached": performance.ten_round_green_reached,

            "driver_distance": performance.ten_round_driver_distance,

            "putts_per_hole": performance.ten_round_putts_per_hole,

        },

        "trends": {

            "score": performance.score_trend,

            "gir": performance.gir_trend,

            "greens_reached": performance.green_reached_trend,

            "driver_distance": performance.driver_trend,

            "putts_per_hole": performance.putts_per_hole_trend,

        }

    }

    # ---------------------------------------------------------
    # Build Prompt
    # ---------------------------------------------------------

    def _build_prompt(

        self,

        context: dict[str, Any],

    ) -> str:
        """
        Build the prompt that will be submitted
        to the language model.
        """

        statistics = json.dumps(

            context,

            indent=4,

        )

        return f"""
You are an experienced PGA golf coach providing a performance review for an amateur golfer.

Analyse ONLY the supplied player statistics.

Do not invent, estimate or assume statistics that are not provided.

Your goal is not to describe every number. Your goal is to explain what the statistics mean for the player's game.

Use the available statistics to identify:

- what is improving
- what is stable
- what is declining
- the single biggest opportunity to lower scores

Consider the player's:

- Last round
- Last five rounds
- Last ten rounds
- Overall trends

Evaluate the following three areas independently:

1. Tee Game
2. Approach Play
3. Putting

For EACH section:

• Assign one of these statuses:
  - "excellent"
  - "good"
  - "average"
  - "needs_work"

• Write a concise assessment of 2–4 sentences (maximum 80 words).

• Explain the story behind the statistics instead of listing them.

• Only mention numerical values when they are important to support a conclusion.

• Use natural coaching language such as:
  - improving
  - stable
  - trending upward
  - trending downward
  - becoming a strength
  - needs more consistency

• Identify the player's biggest strength in that area.

• Identify the single biggest opportunity for improvement.

• Recommend exactly three practical practice drills.

Each practice drill should:

- directly address the identified opportunity
- be specific enough to perform on a driving range or practice green
- include a brief explanation of its purpose
- be realistic for an amateur golfer

Write as though you are speaking directly to the player after reviewing their recent performances.

Be constructive, encouraging and confident.

Avoid sounding like a statistics report.

Do not repeat the same advice across multiple sections unless it is genuinely the player's biggest issue.

Return ONLY valid JSON.

Do not include markdown.

Do not wrap the response in ```json.

Do not include any text before or after the JSON.

The JSON MUST have exactly this structure:

{{
    "tee_game": {{
        "status": "",
        "assessment": "",
        "strength": "",
        "opportunity": "",
        "practice": [
            "",
            "",
            ""
        ]
    }},
    "approach": {{
        "status": "",
        "assessment": "",
        "strength": "",
        "opportunity": "",
        "practice": [
            "",
            "",
            ""
        ]
    }},
    "putting": {{
        "status": "",
        "assessment": "",
        "strength": "",
        "opportunity": "",
        "practice": [
            "",
            "",
            ""
        ]
    }}
}}

Player statistics:

{statistics}
"""


    # ---------------------------------------------------------
    # Call LLM
    # ---------------------------------------------------------

    def _call_llm(

        self,

        prompt: str,

    ) -> str:
        """
        Submit the prompt to the language model.

        Returns the raw JSON response.
        """

        response = self._client.responses.create(

            model="gpt-5.4-nano",

            input=prompt,

        )

        return response.output_text
        
    # ---------------------------------------------------------
    # Parse Response
    # ---------------------------------------------------------

    def _parse_response(

        self,

        response: str,

    ) -> InsightReport:
        """
        Convert the JSON returned by the language
        model into an InsightReport.
        """

        try:

            data = json.loads(

                response

            )

        except json.JSONDecodeError:

            return self._fallback_report(

                "The AI returned an invalid response."

            )


        try:

            return InsightReport(

                tee_game=self._parse_section(

                    data,

                    "tee_game",

                ),

                approach=self._parse_section(

                    data,

                    "approach",

                ),

                putting=self._parse_section(

                    data,

                    "putting",

                ),

            )

        except Exception as error:

            return self._fallback_report(

                str(

                    error

                )

            )


    # ---------------------------------------------------------
    # Parse Section
    # ---------------------------------------------------------

    def _parse_section(

        self,

        data: dict[str, Any],

        name: str,

    ) -> InsightSection:

        section = data.get(name)

        if section is None:
            raise KeyError(f"Missing section: {name}")

        return InsightSection(

            status=section["status"],

            assessment=section["assessment"],

            strength=section["strength"],

            opportunity=section["opportunity"],

            practice=list(

                section["practice"]

            ),

        )


    # ---------------------------------------------------------
    # Fallback
    # ---------------------------------------------------------

    def _fallback_report(

        self,

        message: str,

    ) -> InsightReport:

        section = InsightSection(

            status="unavailable",

            assessment=message,

            strength="",

            opportunity="",

            practice=[],

        )

        return InsightReport(

            tee_game=section,

            approach=section,

            putting=section,

        )
