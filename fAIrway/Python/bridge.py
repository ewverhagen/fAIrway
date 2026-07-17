#!/usr/bin/env python3

"""
Bridge between Swift and Fairway AI.

Commands:

python3 bridge.py dashboard
python3 bridge.py rounds
python3 bridge.py round-detail <id>
python3 bridge.py clubs
python3 bridge.py club <name>
python3 bridge.py performance
python3 bridge.py performance-index
python3 bridge.py insights
python3 bridge.py sync <email> <password>
"""

from __future__ import annotations

import json
import os
import sys

from dataclasses import (
    asdict,
    is_dataclass,
)


# ---------------------------------------------------------
# Make package available
# ---------------------------------------------------------

BASE_DIR = os.path.dirname(
    os.path.abspath(__file__)
)


sys.path.insert(

    0,

    os.path.join(

        BASE_DIR,

        "src",

    ),

)


from fairway_ai.api import API
from fairway_ai.database import Database
from fairway_ai.repository import Repository
from fairway_ai.settings import load_settings


# ---------------------------------------------------------
# Serialization
# ---------------------------------------------------------

def serialize(

    data,

):

    if is_dataclass(
        data
    ):

        return {

            key: serialize(
                value
            )

            for key, value in asdict(
                data
            ).items()

        }


    if isinstance(
        data,
        list,
    ):

        return [

            serialize(
                item
            )

            for item in data

        ]


    if isinstance(
        data,
        dict,
    ):

        return {

            key: serialize(
                value
            )

            for key, value in data.items()

        }


    return data


def output(

    data,

):

    print(

        json.dumps(

            serialize(
                data
            ),

            indent=2,

            default=str,

        )

    )


# ---------------------------------------------------------
# Golf4Watch Sync
# ---------------------------------------------------------

def sync_golf4watch(

    email,

    password,

):

    from fairway_ai.client import Golf4WatchClient
    from fairway_ai.importer import Importer
    from fairway_ai.schema import create_schema
    from fairway_ai.sync import SyncEngine


    client = Golf4WatchClient()

    client.login(

        email,

        password,

    )


    html_folder = os.path.join(

        BASE_DIR,

        "data",

        "html",

    )


    sync = SyncEngine(
        client
    )

    summaries = sync.download_all_rounds(
        output_dir=html_folder,
    )

    database = Database()

    create_schema(
        database
    )

    importer = Importer(
        database
    )

    importer.import_directory(
        summaries
    )

    print("Import completed.")

    database.close()


    return {

        "status":
            "success",

        "message":
            "Golf4Watch sync and import completed",

    }


# ---------------------------------------------------------
# Main
# ---------------------------------------------------------

def main():


    if len(sys.argv) < 2:

        output(

            {

                "error":
                    "Missing command",

            }

        )

        sys.exit(1)


    command = sys.argv[1]


    # -----------------------------------------------------
    # Sync
    # -----------------------------------------------------

    if command == "sync":


        if len(sys.argv) < 4:

            output(

                {

                    "error":
                        "Missing email or password",

                }

            )

            sys.exit(1)


        output(

            sync_golf4watch(

                sys.argv[2],

                sys.argv[3],

            )

        )

        return


    # -----------------------------------------------------
    # API
    # -----------------------------------------------------

    database = Database()

    repository = Repository(
        database
    )

    api = API(
        repository
    )


    if command == "dashboard":

        output(
            api.dashboard()
        )


    elif command == "rounds":

        output(
            api.rounds()
        )


    elif command == "round-detail":


        if len(sys.argv) < 3:

            output(

                {

                    "error":
                        "Missing round id",

                }

            )

            sys.exit(1)


        output(

            api.round_detail(

                sys.argv[2],

            )

        )


    elif command == "clubs":

        output(
            api.clubs()
        )


    elif command == "club":


        if len(sys.argv) < 3:

            output(

                {

                    "error":
                        "Missing club name",

                }

            )

            sys.exit(1)


        output(

            api.club_detail(

                " ".join(
                    sys.argv[2:]
                )

            )

        )


    elif command == "performance":

        output(
            api.performance()
        )
        
    elif command == "settings":

        output(
            load_settings()
        )

    elif command == "performance-index":

        output(
            api.performance_index()
        )

    elif command == "insights":

        output(
            api.insights()
        )


    else:

        output(

            {

                "error":
                    f"Unknown command: {command}",

            }

        )

        sys.exit(1)


if __name__ == "__main__":

    main()
