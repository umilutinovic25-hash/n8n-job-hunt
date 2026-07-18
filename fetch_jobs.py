#!/usr/bin/env python3
"""Preuzmi oglase sa srpskih job board-ova (preko poslovi-mcp) i ispisi JSON na stdout.

Pokrece se iz n8n Execute Command node-a sa poslovi-mcp venv pythonom:

    ~/poslovi-mcp/.venv/bin/python fetch_jobs.py

Upiti se mogu pregaziti env promenljivom JOB_QUERIES (zapetom razdvojeni).
"""
import json
import os
import sys

sys.path.insert(0, os.path.expanduser("~/poslovi-mcp"))
from poslovi_mcp.boards import search_all  # noqa: E402

DEFAULT_QUERIES = "ai engineer,machine learning,python developer,llm engineer"


def main() -> None:
    queries = [
        q.strip()
        for q in os.environ.get("JOB_QUERIES", DEFAULT_QUERIES).split(",")
        if q.strip()
    ]
    jobs: dict[str, dict] = {}
    errors: list[str] = []
    for query in queries:
        try:
            for job in search_all(query):
                d = job.to_dict()
                d["query"] = query
                jobs.setdefault(d["url"], d)
        except Exception as exc:  # jedan neuspeo upit ne rusi ceo digest
            errors.append(f"{query}: {exc}")
    print(json.dumps({"jobs": list(jobs.values()), "errors": errors}, ensure_ascii=False))


if __name__ == "__main__":
    main()
