"""
Golf4Watch HTML round parser.

Extracts:
- hole scores
- putts
- shot data
"""

from __future__ import annotations

from dataclasses import dataclass

import json
import os
import re

from bs4 import BeautifulSoup



# ---------------------------------------------------------
# Models
# ---------------------------------------------------------

@dataclass
class HoleDetail:

    hole: int
    par: int
    score: int
    putts: int



@dataclass
class RoundDetailData:

    holes: list[HoleDetail]

    shots: list[dict]


    @property
    def score(self) -> int:

        return sum(
            hole.score
            for hole in self.holes
        )


    @property
    def putts(self) -> int:

        return sum(
            hole.putts
            for hole in self.holes
        )


    @property
    def par(self) -> int:

        return sum(
            hole.par
            for hole in self.holes
        )



# ---------------------------------------------------------
# Parser
# ---------------------------------------------------------

class HTMLRoundParser:



    def parse(
        self,
        filename: str,
    ) -> RoundDetailData:


        filename = self._resolve_path(
            filename
        )


        with open(
            filename,
            "r",
            encoding="utf-8"
        ) as file:

            html = file.read()



        soup = BeautifulSoup(
            html,
            "html.parser"
        )



        return RoundDetailData(

            holes =
                self._parse_scorecard(
                    soup
                ),


            shots =
                self._parse_shots(
                    html
                )

        )



    # ---------------------------------------------------------
    # Path handling
    # ---------------------------------------------------------

    def _resolve_path(
        self,
        filename: str,
    ) -> str:


        if os.path.isabs(filename):

            return filename



        current = os.getcwd()


        candidate = os.path.join(
            current,
            filename
        )


        if os.path.exists(candidate):

            return candidate



        project_root = os.path.dirname(
            os.path.dirname(
                os.path.dirname(
                    os.path.abspath(__file__)
                )
            )
        )


        return os.path.join(
            project_root,
            filename
        )



    # ---------------------------------------------------------
    # Scorecard
    # ---------------------------------------------------------

    def _parse_scorecard(
        self,
        soup: BeautifulSoup,
    ) -> list[HoleDetail]:


        holes = []



        table = None



        for heading in soup.find_all(
            "h2"
        ):


            if "Scorecard" in heading.text:


                table = heading.find_next(
                    "table"
                )

                break



        if table is None:

            return holes



        rows = table.find_all(
            "tr"
        )



        for row in rows:


            cells = [

                cell.text.strip()

                for cell in row.find_all(
                    ["td", "th"]
                )

            ]



            if len(cells) < 4:

                continue



            if not cells[0].isdigit():

                continue



            try:


                hole = int(
                    cells[0]
                )


                par = int(
                    cells[1]
                )


                score = int(
                    cells[2]
                )


                putts = int(
                    cells[3]
                )


            except ValueError:

                continue



            holes.append(

                HoleDetail(

                    hole =
                        hole,

                    par =
                        par,

                    score =
                        score,

                    putts =
                        putts

                )

            )



        return holes



    # ---------------------------------------------------------
    # Shots
    # ---------------------------------------------------------

    def _parse_shots(
        self,
        html: str,
    ) -> list[dict]:


        match = re.search(

            r"var shots\s*=\s*(\[.*?\]);",

            html,

            re.DOTALL

        )



        if match is None:

            return []



        try:

            return json.loads(
                match.group(1)
            )


        except json.JSONDecodeError:

            return []
