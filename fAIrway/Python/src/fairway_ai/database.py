from __future__ import annotations

from contextlib import contextmanager
from pathlib import Path
import sqlite3


class Database:

    def __init__(
        self,
        path: str | None = None
    ) -> None:

        if path is None:

            app_support = (
                Path.home()
                / "Library"
                / "Application Support"
                / "fAIrway"
            )

            app_support.mkdir(
                parents=True,
                exist_ok=True
            )

            path = (
                app_support
                / "fairway.db"
            )

        self.path = Path(path)

        self.connection = sqlite3.connect(
            self.path
        )


    def execute(
        self,
        sql: str,
        parameters=()
    ):

        return self.connection.execute(
            sql,
            parameters
        )


    def commit(self) -> None:

        self.connection.commit()


    @contextmanager
    def transaction(self):

        try:

            yield

            self.connection.commit()

        except Exception:

            self.connection.rollback()

            raise


    def close(self):

        self.connection.close()
