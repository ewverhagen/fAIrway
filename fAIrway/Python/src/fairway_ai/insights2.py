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

from fairway_ai.handicap import HandicapAnalyzer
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

        self._handicap = HandicapAnalyzer(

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

        handicap = (

            self._handicap.analyze()

        )


        context = (

            self._build_context(

                performance,

                handicap,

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

        handicap,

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

            # None when there isn't enough rated round history yet to
            # estimate one — see HandicapAnalyzer. Real, computed, and
            # unofficial (see handicap.py's module docstring), not the
            # hardcoded placeholder this used to be.
            "handicap": handicap.index,

        },

        "lifetime": {

            "average_score": performance.average_score,

            "average_vs_par": performance.average_vs_par,

            "gir": performance.gir,

            "greens_reached_within_one_shot_of_regulation": performance.green_reached,

            "driver_distance": performance.driver_distance,

            "putts_per_hole": performance.putts_per_hole,

            "par3_average": performance.par3_average,

            "par4_average": performance.par4_average,

            "par5_average": performance.par5_average,

        },

        "last_round": {

            "gir": performance.last_round_gir,

            "greens_reached_within_one_shot_of_regulation": performance.last_round_green_reached,

            "driver_distance": performance.last_round_driver_distance,

            "putts_per_hole": performance.last_round_putts,

        },

        "last_five": {

            "average_score": performance.recent_score,

            "gir": performance.recent_gir,

            "greens_reached_within_one_shot_of_regulation": performance.recent_green_reached,

            "driver_distance": performance.recent_driver_distance,

            "putts_per_hole": performance.recent_putts_per_hole,

        },

        "last_ten": {

            "average_score": performance.ten_round_score,

            "gir": performance.ten_round_gir,

            "greens_reached_within_one_shot_of_regulation": performance.ten_round_green_reached,

            "driver_distance": performance.ten_round_driver_distance,

            "putts_per_hole": performance.ten_round_putts_per_hole,

        },

        "trends": {

            "score": performance.score_trend,

            "gir": performance.gir_trend,

            "greens_reached_within_one_shot_of_regulation": performance.green_reached_trend,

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
Write as though you are giving feedback immediately after the player finishes a round.

Use confident, conversational coaching language rather than analytical reporting.

Lead with the conclusion.

Do not build toward the conclusion by explaining the statistics first.

Analyse ONLY the supplied player statistics.

Do not invent, estimate or assume statistics that are not provided.

Your goal is not to describe every number. Your goal is to explain what the statistics mean for the player's game.

Use the statistics to identify genuine trends.

Only describe something as improving or declining when the comparison between recent rounds and longer-term performance clearly supports that conclusion.

If no meaningful trend exists, describe the area as stable.

The assessment, strength and opportunity should complement each other.

Do not repeat the same sentence using different wording.

When a clear strength exists, acknowledge it before discussing improvements.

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

Write a concise coaching summary (maximum 70 words).

Begin with your overall conclusion for this area, explain the most important trend, and finish with the key coaching takeaway.

Combine multiple time periods into one coaching conclusion rather than describing each comparison separately.

Do not infer swing mechanics, equipment issues or technical faults unless they are directly supported by the data.

"gir" and "greens_reached_within_one_shot_of_regulation" are two different, genuinely different-sized numbers, not two ways of saying the same thing — the second one is always higher because it also counts greens reached one shot late. Never use the bare word "greens" to describe the second one, since a reader will assume you mean strict GIR. If you cite the looser number, say so explicitly (e.g. "reached the green, counting one shot over" or similar) — do not present it as if it were the GIR percentage.

If the statistics do not strongly support a conclusion, choose a balanced assessment rather than overstating the evidence.

• Explain the story behind the statistics instead of listing them.

• Only mention numerical values when they are important to support a conclusion.
  
Avoid hedging language.

Prefer confident coaching statements.

Instead of:
- appears to
- seems to
- likely
- could be

use:

- is
- has become
- remains
- needs
- continues to

• Identify the player's biggest strength in that area.

• Identify the single biggest opportunity for improvement.

• Recommend exactly three practical practice drills.

Each drill must:

- directly address the opportunity
- focus on a different skill
- be practical for an amateur golfer
- include a brief explanation of its purpose

Avoid recommending variations of the same drill.

Write as though you are speaking directly to the player after reviewing their recent performances.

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

        Returns the raw JSON response. The response shape is enforced
        by the API itself via `text.format` (a JSON Schema), not just
        by asking nicely in the prompt — this makes the malformed-JSON
        branch in `_parse_response` a defensive fallback for genuine
        API-level failures, rather than something to expect regularly
        from a small model.
        """

        section_schema = {

            "type": "object",

            "properties": {

                "status": {

                    "type": "string",

                    "enum": [
                        "excellent",
                        "good",
                        "average",
                        "needs_work",
                    ],

                },

                "assessment": {
                    "type": "string",
                },

                "strength": {
                    "type": "string",
                },

                "opportunity": {
                    "type": "string",
                },

                "practice": {

                    "type": "array",

                    "items": {
                        "type": "string",
                    },

                    # Not enforcing "exactly 3" here: OpenAI's strict
                    # structured-output mode only supports a limited
                    # subset of JSON Schema, and array minItems/maxItems
                    # aren't part of it. The prompt's own instruction
                    # ("Recommend exactly three practical practice
                    # drills") is what keeps this at three.

                },

            },

            "required": [
                "status",
                "assessment",
                "strength",
                "opportunity",
                "practice",
            ],

            "additionalProperties": False,

        }

        response = self._client.responses.create(

            model="gpt-5.4-nano",

            input=prompt,

            text={

                "format": {

                    "type": "json_schema",

                    "name": "coaching_insights",

                    "strict": True,

                    "schema": {

                        "type": "object",

                        "properties": {

                            "tee_game": section_schema,
                            "approach": section_schema,
                            "putting": section_schema,

                        },

                        "required": [
                            "tee_game",
                            "approach",
                            "putting",
                        ],

                        "additionalProperties": False,

                    },

                },

            },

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

            # Shouldn't happen in practice now that _call_llm enforces
            # the response shape via the API's own JSON Schema support —
            # this is a defensive fallback for a genuine API-level
            # failure, not the primary safeguard it used to be.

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

