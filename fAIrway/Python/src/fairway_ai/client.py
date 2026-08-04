"""
HTTP client for Golf4Watch.

Responsibilities:
- Authenticate with Golf4Watch
- Maintain an authenticated session
- Download authenticated pages

This module deliberately does NOT parse HTML.
"""

from __future__ import annotations

import requests
from bs4 import BeautifulSoup


class AuthenticationError(Exception):
    """Raised when Golf4Watch authentication fails."""


class Golf4WatchClient:
    """Client for interacting with the Golf4Watch website."""

    BASE_URL = "https://golf4watch.com"

    def __init__(self) -> None:
        self._session = requests.Session()
        self._logged_in = False

    @property
    def logged_in(self) -> bool:
        """Return True if the client is authenticated."""
        return self._logged_in

    def login(self, email: str, password: str) -> None:
        """
        Authenticate with Golf4Watch.
        """

        #
        # Download login page.
        #
        response = self._session.get(f"{self.BASE_URL}/login")
        response.raise_for_status()

        soup = BeautifulSoup(response.text, "html.parser")

        token = soup.find(
            "meta",
            attrs={"name": "csrf-token"},
        )

        if token is None:
            raise AuthenticationError(
                "Unable to locate CSRF token."
            )

        payload = {
            "_token": token["content"],
            "email": email,
            "password": password,
            "remember": "on",
        }

        headers = {
            "Referer": f"{self.BASE_URL}/login",
            "Origin": self.BASE_URL,
            "User-Agent": (
                "Mozilla/5.0 "
                "(Macintosh; Intel Mac OS X 10_15_7) "
                "AppleWebKit/537.36 "
                "(KHTML, like Gecko) "
                "Chrome/137.0 Safari/537.36"
            ),
        }

        response = self._session.post(
            f"{self.BASE_URL}/login",
            data=payload,
            headers=headers,
            allow_redirects=True,
        )

        response.raise_for_status()

        if response.url.endswith("/login"):
            raise AuthenticationError(
                "Invalid email or password."
            )

        self._logged_in = True

    def get(self, path: str) -> str:
        """
        Download an authenticated page.
        """

        if not self.logged_in:
            raise AuthenticationError("Not logged in.")

        response = self._session.get(
            f"{self.BASE_URL}{path}"
        )

        response.raise_for_status()

        return response.text

    def get_rounds_page(self, page: int = 1) -> str:
        """
        Download one page of the rounds overview.
        """

        if page == 1:
            return self.get("/rounds")

        return self.get(f"/rounds?page={page}")

    def get_all_rounds_pages(self) -> list[str]:
        """
        Download all pages of the rounds overview.
        """

        pages: list[str] = []

        page = 1

        while True:

            print(f"Downloading rounds page {page}")

            html = self.get_rounds_page(page)

            print(f"Page {page} length: {len(html)}")

            pages.append(html)

            if 'rel="next"' not in html:
                print(f"No next page after page {page}")
                break

            print("Next page found")

            page += 1

        return pages

    def get_round_page(self, round_id: int) -> str:
        """
        Download a single round.
        """

        return self.get(f"/rounds/{round_id}")

    def get_courses_page(self, query: str) -> str:
        """
        Search Golf4Watch's course directory by name or city — the
        same search box as `/courses` on their site. Results come back
        embedded in the page as a `searchResults` JS variable rather
        than a plain HTML list; parsing that is `course_search.py`'s
        job, not this module's (see the module docstring).
        """

        if not self.logged_in:
            raise AuthenticationError("Not logged in.")

        response = self._session.get(
            f"{self.BASE_URL}/courses",
            params={"q": query},
        )

        response.raise_for_status()

        return response.text

