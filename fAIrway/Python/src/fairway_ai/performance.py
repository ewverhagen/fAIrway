"""
Performance analytics engine.

Calculates:

- Scoring
- Approach
- Tee game
- Putting
- Recent form
- Trends
"""

from __future__ import annotations

import os

from dataclasses import dataclass
from statistics import mean

from .repository import Repository
from .html_round import HTMLRoundParser
from .club import ClubAnalyzer


@dataclass
class PerformanceStats:

    # ---------------------------------------------------------
    # Lifetime
    # ---------------------------------------------------------

    average_score: float

    average_vs_par: float

    par3_average: float

    par4_average: float

    par5_average: float

    gir: float

    green_reached: float

    driver_distance: float

    putts_per_hole: float


    # ---------------------------------------------------------
    # Last Round
    # ---------------------------------------------------------

    last_round_gir: float

    last_round_green_reached: float

    last_round_driver_distance: float

    last_round_putts: float


    # ---------------------------------------------------------
    # Current Form
    # ---------------------------------------------------------

    recent_score: float

    recent_gir: float

    recent_putts_per_hole: float

    recent_driver_distance: float

    recent_green_reached: float


    # ---------------------------------------------------------
    # Last 10 Rounds
    # ---------------------------------------------------------

    ten_round_score: float

    ten_round_gir: float

    ten_round_green_reached: float

    ten_round_driver_distance: float

    ten_round_putts_per_hole: float


    # ---------------------------------------------------------
    # Trends
    # ---------------------------------------------------------

    score_trend: float

    gir_trend: float

    green_reached_trend: float

    driver_trend: float

    putts_per_hole_trend: float

class PerformanceAnalyzer:


    def __init__(
        self,
        repository: Repository,
    ):

        self.repository = repository

        self.html_parser = HTMLRoundParser()



    def analyze(self) -> PerformanceStats:


        rounds = self._load_rounds()


        if len(rounds) == 0:

            raise ValueError(
                "No valid rounds found"
            )


        #
        # Lifetime
        #

        scoring = self._scoring()

        approach = self._approach()

        putting = self._putting()

        driver = self._driver()


        #
        # Current form (last 5 rounds)
        #

        recent = self._recent_form(
            rounds
        )
        ten_round = self._ten_round_form(
            rounds
        )

    
        #
        # Last round
        #

        last_round = rounds[-1]

        last_approach = self._approach(
            [last_round[0].id]
        )

        last_driver = self._driver(
            round_id=last_round[0].id
        )
        
    

        return PerformanceStats(

            #
            # Lifetime
            #

            average_score=
                scoring["average_score"],

            average_vs_par=
                scoring["average_vs_par"],

            par3_average=
                scoring["par3_average"],

            par4_average=
                scoring["par4_average"],

            par5_average=
                scoring["par5_average"],

            gir=
                approach["gir"],

            green_reached=
                approach["green_reached"],

            driver_distance=
                driver,

            putts_per_hole=
                putting,


            #
            # Last round
            #

            last_round_gir=
                last_approach["gir"],

            last_round_green_reached=
                last_approach["green_reached"],

            last_round_driver_distance=
                last_driver,

            last_round_putts=
                last_round[1].putts / len(last_round[1].holes),


            #
            # Current form
            #

            recent_score=
                recent["score"],

            recent_gir=
                recent["gir"],

            recent_putts_per_hole=
                recent["putts"],

            recent_driver_distance=
                recent["driver_distance"],
                
            recent_green_reached=
                recent["green_reached"],

            #
            # Trends
            #

            score_trend=
                recent["score"]
                - scoring["average_score"],

            gir_trend=
                recent["gir"]
                - approach["gir"],

            green_reached_trend=
                recent["green_reached"]
                - approach["green_reached"],

            driver_trend=
                recent["driver_distance"]
                - driver,

            putts_per_hole_trend=
                recent["putts"]
                - putting,
                
            #
            # Last 10 rounds
            #

            ten_round_score=
                ten_round["score"],

            ten_round_gir=
                ten_round["gir"],

            ten_round_green_reached=
                ten_round["green_reached"],

            ten_round_driver_distance=
                ten_round["driver_distance"],

            ten_round_putts_per_hole=
                ten_round["putts"],

        )

    # ---------------------------------------------------------
    # Load only complete rounds
    # ---------------------------------------------------------

    def _load_rounds(self):


        result = []



        for r in self.repository.get_rounds():


            detail = self._load_round(
                r.id
            )


            if detail is None:

                continue



            if len(detail.holes) == 0:

                continue



            result.append(
                (
                    r,
                    detail
                )
            )
           

        return result

    # ---------------------------------------------------------
    # Holes by round
    # ---------------------------------------------------------

    def _holes_by_round(
        self,
    ):

        holes = self.repository.get_holes()

        grouped = {}

        for hole in holes:

            grouped.setdefault(
                hole.round_id,
                []
            ).append(
                hole
            )

        return grouped

    # ---------------------------------------------------------
    # Normalize score
    # ---------------------------------------------------------

    def _normalize_score(
        self,
        score: float,
        holes_played: int,
    ):

        if holes_played == 0:

            return score

        return score * (
            18 / holes_played
        )


    # ---------------------------------------------------------
    # Scoring
    # ---------------------------------------------------------

    def _scoring(
        self,
    ):

        rounds = self.repository.get_rounds()

        holes_by_round = self._holes_by_round()


        scores = []

        vs_par = []

        par3 = []

        par4 = []

        par5 = []


        for round_summary in rounds:

            holes = holes_by_round.get(

                round_summary.id,

                []

            )


            if not holes:

                continue


            holes_played = len(
                holes
            )


            total_par = sum(

                hole.par

                for hole in holes

            )


            normalized_score = self._normalize_score(

                round_summary.score,

                holes_played,

            )


            normalized_par = (

                total_par

                * (
                    18 / holes_played
                )

            )


            scores.append(
                normalized_score
                
            )


            vs_par.append(

                normalized_score

                - normalized_par

            )


            for hole in holes:


                if hole.par == 3:

                    par3.append(
                        hole.score
                    )


                elif hole.par == 4:

                    par4.append(
                        hole.score
                    )


                elif hole.par == 5:

                    par5.append(
                        hole.score
                    )
                    


        return {

            "average_score":

                mean(
                    scores
                ),

            "average_vs_par":

                mean(
                    vs_par
                ),

            "par3_average":

                mean(
                    par3
                ),

            "par4_average":

                mean(
                    par4
                ),

            "par5_average":

                mean(
                    par5
                ),

        }

    # ---------------------------------------------------------
    # Approach
    # ---------------------------------------------------------

    def _approach(
        self,
        round_ids: list[int] | None = None,
    ):

        holes = self.repository.get_holes()

        if round_ids is not None:

            holes = [

                hole

                for hole in holes

                if hole.round_id in round_ids

        ]

        total = len(holes)

        gir = 0

        green = 0


        for hole in holes:


            shots_to_green = (

                hole.score

                - hole.putts

            )


            if shots_to_green <= hole.par - 2:

                gir += 1


            if shots_to_green <= hole.par - 1:

                green += 1


        return {

            "gir":
                gir / total * 100,

            "green_reached":
                green / total * 100,

        }

    # ---------------------------------------------------------
    # Putting
    # ---------------------------------------------------------

    def _putting(
        self,
    ):

        holes = self.repository.get_holes()

        putts = [

            hole.putts

            for hole in holes

        ]

        return mean(
            putts
        )

    # ---------------------------------------------------------
    # Recent Form
    # ---------------------------------------------------------

    def _recent_form(
        self,
        rounds,
    ):


        recent = rounds[-5:]


        round_ids = [

            summary.id

            for summary, _ in recent

        ]


        approach = self._approach(
            round_ids=round_ids
        )


        driver = self._driver(
            round_ids=round_ids
        )


        return {

            "score":
                mean(
                    self._normalize_score(
                        detail.score,
                        len(detail.holes),
                    )
                    for _, detail in recent
                ),

            "gir":
                approach["gir"],

            "green_reached":
                approach["green_reached"],

            "putts":
                mean(
                    detail.putts / len(detail.holes)
                    for _, detail in recent
                ),

            "driver_distance":
                driver,

        }
        
        # ---------------------------------------------------------
    # Last 10 Rounds
    # ---------------------------------------------------------

    def _ten_round_form(
        self,
        rounds,
    ):

        recent = rounds[-10:]


        round_ids = [

            summary.id

            for summary, _ in recent

        ]


        approach = self._approach(
            round_ids=round_ids
        )


        driver = self._driver(
            round_ids=round_ids
        )


        return {

            "score":

                mean(

                    self._normalize_score(

                        detail.score,

                        len(detail.holes),

                    )

                    for _, detail in recent

                ),


            "gir":

                approach["gir"],


            "green_reached":

                approach["green_reached"],


            "putts":

                mean(

                    detail.putts / len(detail.holes)

                    for _, detail in recent

                ),


            "driver_distance":

                driver,

        }

    # ---------------------------------------------------------
    # Driver
    # ---------------------------------------------------------

    def _driver(
        self,
        round_id: str | None = None,
        round_ids: list[str] | None = None,
    ):


        shots = (
            self.repository
            .get_first_shots_with_rounds()
        )


        distances = []


        for shot in shots:


            if shot.club != "Driver":

                continue


            #
            # Ignore short tee shots.
            #

            if shot.distance < 190:

                continue


            #
            # Specific round?
            #

            if (
                round_id is not None
                and shot.round_id != round_id
            ):

                continue


            #
            # Specific group of rounds?
            #

            if (
                round_ids is not None
                and shot.round_id not in round_ids
            ):

                continue


            distances.append(
                shot.distance
            )


        return (

            mean(distances)

            if distances

            else 0

        )



    # ---------------------------------------------------------
    # HTML
    # ---------------------------------------------------------

    def _load_round(
        self,
        round_id,
    ):


        filename = os.path.join(

            "data",

            "html",

            f"{round_id}.html"

        )


        return self.html_parser.parse(
            filename
        )
