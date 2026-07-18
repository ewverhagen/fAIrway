"""
Synchronize Golf4Watch rounds to the local HTML cache.
"""

from __future__ import annotations

from pathlib import Path

from fairway_ai.client import Golf4WatchClient
from fairway_ai.parser import parse_rounds


class SyncEngine:
    """
    Downloads Golf4Watch rounds and stores them locally.
    """

    def __init__(
        self,
        client: Golf4WatchClient,
    ):
        self.client = client


    def download_all_rounds(
        self,
        output_dir: str = "data/html",
        overwrite: bool = False,
    ):

        output = Path(output_dir)

        output.mkdir(
            parents=True,
            exist_ok=True,
        )


        print("Downloading rounds list...")


        summaries = []


        for html in self.client.get_all_rounds_pages():

            summaries.extend(
                parse_rounds(html)
            )


        print(
            f"Found {len(summaries)} rounds.\n"
        )


        total = len(summaries)


        for index, summary in enumerate(
            summaries,
            start=1
        ):

            filename = output / f"{summary.id}.html"


            if filename.exists() and not overwrite:

                print(
                    f"[{index:02}/{total}] "
                    f"Skipping {summary.id}"
                )

                continue



            print(
                f"[{index:02}/{total}] "
                f"Downloading {summary.course} "
                f"({summary.id})..."
            )


            html = self.client.get_round_page(
                summary.id
            )


            if html is None or len(html) < 500:

                print(
                    f"Invalid HTML received for {summary.id}"
                )

                continue



            filename.write_text(
                html,
                encoding="utf-8",
            )


            print(
                f"Saved {filename}"
            )


        print(
            "\nSynchronization complete."
        )


        return summaries
