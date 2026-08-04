#!/usr/bin/env python3

"""
Bridge between Swift and Fairway AI.

Commands:

python3 bridge.py dashboard
python3 bridge.py rounds
python3 bridge.py round-detail <id>
python3 bridge.py clubs
python3 bridge.py club <name>
python3 bridge.py performance-bundle
python3 bridge.py handicap-breakdown
python3 bridge.py insight
python3 bridge.py insights
python3 bridge.py course-ratings
python3 bridge.py save-course-rating <course> <rating> <slope> <holes> [note]
python3 bridge.py delete-course-rating <course>
python3 bridge.py sync <email> <password>
python3 bridge.py search-courses <query> <email> <password>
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
# Golf4Watch Course Search
# ---------------------------------------------------------

def search_golf4watch_courses(

    query,

    email,

    password,

):

    from fairway_ai.client import Golf4WatchClient
    from fairway_ai.course_search import parse_course_search


    client = Golf4WatchClient()

    client.login(

        email,

        password,

    )


    html = client.get_courses_page(
        query
    )

    results = parse_course_search(
        html
    )


    return {

        "items": [

            {

                "name":
                    result.name,

                "hole_count":
                    result.hole_count,

                "city":
                    result.city,

                "country":
                    result.country,

            }

            for result in results

        ]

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
    # Golf4Watch Course Search
    # -----------------------------------------------------

    if command == "search-courses":

        if len(sys.argv) < 5:

            output(

                {

                    "error":
                        "Usage: search-courses <query> <email> <password>",

                }

            )

            sys.exit(1)


        output(

            search_golf4watch_courses(

                sys.argv[2],

                sys.argv[3],

                sys.argv[4],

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


    elif command == "performance-bundle":

        output(
            api.performance_bundle()
        )

    elif command == "handicap-breakdown":

        output(
            api.handicap_breakdown()
        )

    elif command == "insight":

        output(
            api.insight()
        )

    elif command == "insights":

        output(
            api.insights()
        )

    elif command == "course-ratings":

        output(
            api.course_ratings()
        )

    elif command == "save-course-rating":

        if len(sys.argv) < 6:

            output(

                {

                    "error":
                        "Usage: save-course-rating <course> <rating> "
                        "<slope> <holes> [note]",

                }

            )

            sys.exit(1)

        output(

            api.save_course_rating(

                course=sys.argv[2],

                course_rating=float(sys.argv[3]),

                slope_rating=int(sys.argv[4]),

                rating_basis_holes=int(sys.argv[5]),

                note=sys.argv[6] if len(sys.argv) > 6 else None,

            )

        )

    elif command == "delete-course-rating":

        if len(sys.argv) < 3:

            output(

                {

                    "error":
                        "Missing course name",

                }

            )

            sys.exit(1)

        output(

            api.delete_course_rating(
                sys.argv[2]
            )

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

