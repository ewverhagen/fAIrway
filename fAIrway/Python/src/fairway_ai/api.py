"""
Public API for Fairway AI.

Stable interface between:
- Repository
- Database schema
- Analytics engine
- HTML parser
- bridge.py
- Swift application
"""

from __future__ import annotations


from statistics import mean


from .repository import Repository
from .schema import create_schema

from .club import ClubAnalyzer
from .handicap import HandicapAnalyzer
from .html_round import HTMLRoundParser

from .performance import PerformanceAnalyzer
from fairway_ai.insights import InsightsAnalyzer as ExecutiveInsightsAnalyzer
from fairway_ai.insights2 import InsightsAnalyzer as CoachingInsightsAnalyzer
from fairway_ai.performance_index import PerformanceIndexAnalyzer

from .api_models import (
    Dashboard,
    Round,
    Rounds,
    Club,
    Clubs,
    ClubDetail,
    Performance,
    PerformanceIndex,
)



class API:


    def __init__(
        self,
        repository: Repository,
    ):


        self.repository = repository


        # Ensure database schema exists
        create_schema(
            self.repository.db
        )


        self.club_analyzer = ClubAnalyzer(
            repository
        )

        self.handicap_analyzer = HandicapAnalyzer(
            repository
        )


        self.html_parser = HTMLRoundParser()



    # ---------------------------------------------------------
    # Dashboard
    # ---------------------------------------------------------

    def dashboard(
        self,
    ) -> Dashboard:


        rounds = (
            self.repository
            .get_rounds()
        )


        latest = None


        if rounds:

            latest = sorted(
                rounds,
                key=lambda r: str(r.played_at)
            )[-1]



        driver_shots = (
            self.repository
            .get_driver_shots()
        )


        driver_average = None


        if driver_shots:

            driver_average = mean(

                shot.distance

                for shot in driver_shots

            )



        return Dashboard(

            handicap=self.handicap_analyzer.analyze().index,

            rounds_played=len(
                rounds
            ),

            total_shots=self.repository.shot_count(),


            average_score=(

                mean(
                    r.score
                    for r in rounds
                )

                if rounds

                else 0.0

            ),


            best_score=(

                min(
                    r.score
                    for r in rounds
                )

                if rounds

                else 0

            ),


            worst_score=(

                max(
                    r.score
                    for r in rounds
                )

                if rounds

                else 0

            ),


            last_round_score=(

                latest.score

                if latest

                else None

            ),


            last_course=(

                latest.course

                if latest

                else None

            ),


            driver_average=driver_average,


            ai_insight=""

        )

    # ---------------------------------------------------------
    # Rounds
    # ---------------------------------------------------------

    def rounds(
        self,
    ) -> Rounds:


        rounds = (
            self.repository
            .get_rounds()
        )


        shots = (
            self.repository
            .get_shots_with_rounds()
        )


        driver_distances = {}


        for shot in shots:


            if shot.club != "Driver":

                continue


            driver_distances.setdefault(

                shot.round_id,

                []

            ).append(

                shot.distance

            )


        items = []


        for item in rounds:


            distances = driver_distances.get(

                item.id,

                []

            )


            driving_distance = (

                mean(distances)

                if distances

                else 0

            )


            date = (

                item.played_at.isoformat()

                if hasattr(
                    item.played_at,
                    "isoformat"
                )

                else str(
                    item.played_at
                )

            )


            #
            # Determine whether this was
            # a 9- or 18-hole round.
            #

            detail = self.html_parser.parse(

                f"data/html/{item.id}.html"

            )


            holes_played = (

                len(detail.holes)

                if detail is not None

                else 0

            )


            items.append(

                Round(

                    id=str(
                        item.id
                    ),

                    course=item.course,

                    date=date,

                    score=item.score,

                    stableford=0,

                    fairways=0.0,

                    gir=0.0,

                    putts=0,

                    driving_distance=driving_distance,

                    holes_played=holes_played,

                )

            )


        return Rounds(
            items=items
        )



    # ---------------------------------------------------------
    # Round Detail
    # ---------------------------------------------------------

    def round_detail(
        self,
        round_id: str,
    ):


        filename = (

            f"data/html/{round_id}.html"

        )


        detail = (

            self.html_parser
            .parse(
                filename
            )

        )



        return {


            "summary": {


                "score":
                    detail.score,


                "par":
                    detail.par,


                "putts":
                    detail.putts

            },



            "holes": [


                {


                    "hole":
                        hole.hole,


                    "par":
                        hole.par,


                    "score":
                        hole.score,


                    "putts":
                        hole.putts

                }


                for hole in detail.holes


            ],



            "shots":
                detail.shots

        }

    # ---------------------------------------------------------
    # Performance
    # ---------------------------------------------------------

    def performance(
        self,
    ):


        analyzer = PerformanceAnalyzer(

            self.repository

        )


        stats = analyzer.analyze()


        return {


            # -------------------------------------------------
            # Lifetime
            # -------------------------------------------------

            "average_score":

                stats.average_score,


            "average_vs_par":

                stats.average_vs_par,


            "par3_average":

                stats.par3_average,


            "par4_average":

                stats.par4_average,


            "par5_average":

                stats.par5_average,


            "gir":

                stats.gir,


            "green_reached":

                stats.green_reached,


            "driver_distance":

                stats.driver_distance,


            "putts_per_hole":

                stats.putts_per_hole,


            # -------------------------------------------------
            # Last Round
            # -------------------------------------------------

            "last_round_gir":

                stats.last_round_gir,


            "last_round_green_reached":

                stats.last_round_green_reached,


            "last_round_driver_distance":

                stats.last_round_driver_distance,


            "last_round_putts":

                stats.last_round_putts,


            # -------------------------------------------------
            # Current Form
            # -------------------------------------------------

            "recent_score":

                stats.recent_score,


            "recent_gir":

                stats.recent_gir,


            "recent_putts_per_hole":

                stats.recent_putts_per_hole,


            "recent_driver_distance":

                stats.recent_driver_distance,
                
            "recent_green_reached":
                stats.recent_green_reached,


            # -------------------------------------------------
            # Trends
            # -------------------------------------------------

            "score_trend":

                stats.score_trend,


            "gir_trend":

                stats.gir_trend,


            "green_reached_trend":

                stats.green_reached_trend,


            "driver_trend":

                stats.driver_trend,


            "putts_per_hole_trend":

                stats.putts_per_hole_trend,
                
            "ten_round_score":
                stats.ten_round_score,

            "ten_round_gir":
                stats.ten_round_gir,

            "ten_round_green_reached":
                stats.ten_round_green_reached,

            "ten_round_driver_distance":
                stats.ten_round_driver_distance,

            "ten_round_putts_per_hole":
                stats.ten_round_putts_per_hole,
                
                

        }

    # ---------------------------------------------------------
    # Performance Index
    # ---------------------------------------------------------

    def performance_index(
        self,
    ) -> PerformanceIndex:

        performance = PerformanceAnalyzer(

            self.repository

        ).analyze()


        analyzer = PerformanceIndexAnalyzer(

            performance

        )


        return analyzer.analyze()

    # ---------------------------------------------------------
    # Clubs
    # ---------------------------------------------------------

    def clubs(
        self,
    ) -> Clubs:


        shots = (

            self.repository
            .get_all_shots()

        )


        clubs = set()



        for shot in shots:


            if shot.club:

                clubs.add(
                    shot.club
                )



        items = []



        for index, name in enumerate(
            sorted(clubs)
        ):


            try:


                stats = (

                    self.club_analyzer
                    .analyze(
                        name
                    )

                )


                items.append(

                    Club(

                        id=str(
                            index + 1
                        ),

                        name=name,

                        average_distance=
                            stats.p50_forward,

                        longest_distance=
                            stats.p95_forward,

                        shortest_distance=
                            stats.p01_forward,

                        average_offline=
                            stats.average_lateral,

                        shots_recorded=
                            stats.shots

                    )

                )


            except ValueError:

                continue



        return Clubs(
            items=items
        )



    # ---------------------------------------------------------
    # Club Detail
    # ---------------------------------------------------------

    def club_detail(
        self,
        club: str,
    ) -> ClubDetail:


        stats = self.club_analyzer.analyze(
            club
        )


        shots = (

            self.repository
            .get_shots(
                club=club
            )

        )


        distances = [

            shot.distance

            for shot in shots

        ]



        return ClubDetail(

            name=club,

            shots_recorded=stats.shots,

            average_distance=stats.p50_forward,

            longest_distance=max(
                distances
            ),

            shortest_distance=min(
                distances
            ),

            average_forward=stats.average_forward,

            average_lateral=stats.average_lateral,

            std_forward=stats.std_forward,

            std_lateral=stats.std_lateral,

            p50_forward=stats.p50_forward,

            p50_lateral=stats.p50_lateral,

            p95_forward=stats.p95_forward,
    
            p95_lateral=stats.p95_lateral,

            correlation_forward_lateral=stats.correlation_forward_lateral

        )



    # ---------------------------------------------------------
    # Performance placeholder compatibility
    # ---------------------------------------------------------

    def performance_old(
        self,
    ) -> Performance:


        dashboard = self.dashboard()



        return Performance(

            handicap=dashboard.handicap,

            average_score=dashboard.average_score,

            average_putts=0,

            fairways_hit=0,

            greens_in_regulation=0,

            driving_distance=(
                dashboard.driver_average or 0
            )

        )
    # ---------------------------------------------------------
    # Insights
    # ---------------------------------------------------------
    def insight(self):

        analyzer = ExecutiveInsightsAnalyzer(
            self.repository
        
        )

        return analyzer.analyze()
    
    def insights(
        self,
    ):


        analyzer = CoachingInsightsAnalyzer(
            self.repository
        )

        report = analyzer.analyze()


        return {

            "tee_game": {

                "status":
                    report.tee_game.status,

                "assessment":
                    report.tee_game.assessment,

                "strength":
                    report.tee_game.strength,

                "opportunity":
                    report.tee_game.opportunity,

                "practice":
                    report.tee_game.practice,

            },


            "approach": {

                "status":
                    report.approach.status,

                "assessment":
                    report.approach.assessment,

                "strength":
                    report.approach.strength,

                "opportunity":
                    report.approach.opportunity,

                "practice":
                    report.approach.practice,

            },


            "putting": {

                "status":
                    report.putting.status,

                "assessment":
                    report.putting.assessment,

                "strength":
                    report.putting.strength,

                "opportunity":
                    report.putting.opportunity,

                "practice":
                    report.putting.practice,

            },

        }


