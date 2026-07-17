"""
Synchronize Golf4Watch rounds to the local HTML cache.
"""

from __future__ import annotations

from pathlib import Path

from fairway_ai.client import Golf4WatchClient
from fairway_ai.parser import parse_rounds


class SyncEngine:
    """Downloads Golf4Watch rounds and stores them locally."""

    def __init__(self, client: Golf4WatchClient):
        self.client = client

    def download_all_rounds(
        self,
        output_dir: str = "data/html",
        overwrite: bool = False,
    ) -> None:
        """
        Download every round and save the HTML locally.
        """

        output = Path(output_dir)
        output.mkdir(parents=True, exist_ok=True)

        print("Downloading rounds list...")

        summaries = []

        for html in self.client.get_all_rounds_pages():
            summaries.extend(parse_rounds(html))

        print(f"Found {len(summaries)} rounds.\n")

        total = len(summaries)

        for index, summary in enumerate(summaries, start=1):

            filename = output / f"{summary.id}.html"

            if filename.exists() and not overwrite:
                print(f"[{index:02}/{total}] Skipping {summary.id}")
                continue

            print(
                f"[{index:02}/{total}] "
                f"Downloading {summary.course} ({summary.id})..."
            )

            html = self.client.get_round_page(summary.id)

            filename.write_text(
                html,
                encoding="utf-8",
            )

        print("\nSynchronization complete.")
        
        return summaries
