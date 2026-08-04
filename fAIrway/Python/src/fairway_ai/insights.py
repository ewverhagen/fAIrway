"""
AI Round Insight

Uses a language model to generate a concise
executive summary for the Home dashboard.

The module does not calculate statistics.

Instead, it consumes the existing
PerformanceAnalyzer, builds a performance
context, submits it to the AI, and converts
the response into an InsightReport.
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
class InsightReport:

    headline: str

    summary: str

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
        2. Build the performance context.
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

                context,

                handicap,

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

}

    # ---------------------------------------------------------
    # Build Prompt
    # ---------------------------------------------------------

    def _build_prompt(

        self,

        context: dict[str, Any],

        handicap,

    ) -> str:
        """
        Build the prompt that will be submitted
        to the language model.
        """

        statistics = json.dumps(

            context,

            indent=4,

        )

        handicap_phrase = (

            f"a {handicap.index} handicap"
            if handicap.index is not None
            else "an as-yet-unestablished handicap"

        )

        return f"""
Write like a PGA professional talking to a golfer with {handicap_phrase} after the round.

Use the language you would hear on a driving range or in the clubhouse.

Keep sentences short.

Prefer ordinary golf terms over descriptive or corporate language.

If a touring professional wouldn't say it out loud, don't write it.

Your job is not to explain everything.
State the performance clearly and let the player draw confidence from the improvement itself.

Your job is to decide what matters most.

Use the language golfers actually use.

Do not infer unmeasured events such as scrambling, recovery shots, birdie chances, par saves, club selection, or swing quality.

"gir" and "greens_reached_within_one_shot_of_regulation" are two different, genuinely different-sized numbers, not two ways of saying the same thing — the second one is always higher because it also counts greens reached one shot late. Never use the bare word "greens" to describe the second one, since a reader will assume you mean strict GIR. If you cite the looser number, say so explicitly (e.g. "reached the green, counting one shot over" or similar) — do not present it as if it were the GIR percentage.

Prefer:

• create scoring opportunities
• convert chances
• lower scores
• hit more greens
• miss fewer greens
• find more fairways
• tighten dispersion off the tee
• hole more putts
• two-putt more often
• build on the trend
• steady
• improving
• consistent

Avoid:

• evidence
• separation
• right spots
• scoring territory
• playable surfaces
• momentum
• rhythm
• collapse
• pathway
• leverage
• efficiency
• conversion rate

Choose the one insight the player is most likely to remember tomorrow and build the entire briefing around it.

The closing focus must be driven by whichever specific number in the player statistics below most explains this round's result — tee game, approach, or putting, whichever one actually stands out. Do not default to greens in regulation as a reflex closing line; only close on greens if the statistics genuinely point there this time.

Mention at most one or two statistics, but only if they strengthen your point.

Every sentence should move the story forward. Remove anything that repeats or weakens the main message.

Explain why the performance matters, not how it happened.

Headline:
• 6–12 words
• state the dominant observation.

Summary:
coach's takeaway
Writing style: Apple
• Maximum 120 words.
No fluff.
No invented mechanics.
No unnecessary numbers.
• Read as one continuous narrative.
End with one performance focus stated in one short sentence, chosen from whichever part of the game the statistics actually point to this round — not a generic closer.
Avoid motivational language.
follow this pattern: Observation → Impact → Focus
Prefer simple golf language over descriptive language.
Do not explain improvements by attributing them to other parts of the game unless those are directly measured.

Return ONLY valid JSON.

Do not include markdown.

Do not wrap the response in ```json.

Do not include any text before or after the JSON.

The JSON MUST have exactly this structure:

{{
    "headline": "",
    "summary": ""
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

        response = self._client.responses.create(

            model="gpt-5.4-nano",

            input=prompt,

            text={

                "format": {

                    "type": "json_schema",

                    "name": "round_insight",

                    "strict": True,

                    "schema": {

                        "type": "object",

                        "properties": {

                            "headline": {
                                "type": "string",
                            },

                            "summary": {
                                "type": "string",
                            },

                        },

                        "required": [
                            "headline",
                            "summary",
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

                headline=data["headline"],

                summary=data["summary"],

            )

        except Exception as error:

            return self._fallback_report(

                str(

                    error

                )

            )

    # ---------------------------------------------------------
    # Fallback
    # ---------------------------------------------------------

    def _fallback_report(
        self,
        message: str,
    ) -> InsightReport:

        return InsightReport(

            headline="Insight unavailable",

            summary=message,

    )

