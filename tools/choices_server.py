"""Servidor opcional para comparar viagens. Execute atrás de um proxy HTTPS."""
import argparse
import json
import re
import sqlite3
from contextlib import closing
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


MIN_GROUP = 5
FIELDS = {"gender": r"woman|man|nonbinary|other", "age": r"under18|18-24|25-34|35-44|45-54|55-64|65\+", "nation": r"[A-Z]{2}"}


def initialize(conn):
    conn.execute("CREATE TABLE IF NOT EXISTS events (id TEXT PRIMARY KEY)")
    conn.execute("CREATE TABLE IF NOT EXISTS totals (scene TEXT PRIMARY KEY, counts TEXT)")
    conn.execute("""CREATE TABLE IF NOT EXISTS cohorts (
        scene TEXT, field TEXT, bucket TEXT, counts TEXT,
        PRIMARY KEY (scene, field, bucket))""")


def lookup(db, scene):
    if not re.fullmatch("[a-f0-9]{64}", scene):
        raise ValueError
    with closing(sqlite3.connect(db)) as conn, conn:
        initialize(conn)
        row = conn.execute("SELECT counts FROM totals WHERE scene=?", (scene,)).fetchone()
        groups = {}
        for field, bucket, raw in conn.execute("SELECT field, bucket, counts FROM cohorts WHERE scene=?", (scene,)):
            counts = json.loads(raw)
            if counts[0] >= MIN_GROUP:
                groups.setdefault(field, {})[bucket] = counts
        return {"counts": json.loads(row[0]) if row else [], "groups": groups}


def tally(db, vote):
    if type(vote) is not dict or set(vote) - {"profile"} != {"id", "scene", "n", "lane", "wait", "fault", "lost"}:
        raise ValueError
    profile = vote.get("profile", {})
    if type(profile) is not dict or any(
        field not in FIELDS or not isinstance(value, str) or not re.fullmatch(FIELDS[field], value)
        for field, value in profile.items()
    ):
        raise ValueError
    scene, key, n = vote["scene"], vote["id"], vote["n"]
    lane, wait, fault, lost = vote["lane"], vote["wait"], vote["fault"], vote["lost"]
    if not re.fullmatch("[a-f0-9]{64}", scene) or not re.fullmatch("[a-f0-9]{32}", key):
        raise ValueError
    if any(type(v) is not int for v in (n, lane, wait)):
        raise ValueError
    if not (2 <= n <= 128 and 0 <= lane <= 2 and 0 <= wait <= 3 and type(fault) is bool):
        raise ValueError
    if type(lost) is not list or any(type(i) is not int or not 0 <= i < n for i in lost):
        raise ValueError
    if len(set(lost)) != len(lost) or (wait and (wait == 3) != bool(lost)):
        raise ValueError
    if (fault and lane) or (lane == 2 and lost):
        raise ValueError
    with closing(sqlite3.connect(db)) as conn, conn:
        conn.execute("BEGIN IMMEDIATE")
        initialize(conn)
        row = conn.execute("SELECT counts FROM totals WHERE scene=?", (scene,)).fetchone()
        values = json.loads(row[0]) if row else [0] * (9 + n)
        if len(values) != 9 + n:
            raise ValueError
        if conn.execute("INSERT OR IGNORE INTO events VALUES (?)", (key,)).rowcount:
            values[0] += 1
            values[lane + 1] += 1
            if wait:
                values[wait + 3] += 1
            values[7] += int(fault)
            values[8] += int(not lost)
            for i in lost:
                values[9+i] += 1
            conn.execute("INSERT OR REPLACE INTO totals VALUES (?,?)", (scene, json.dumps(values)))
            # Um contador independente por atributo. Nunca guarde perfis individuais.
            for field, bucket in profile.items():
                params = (scene, field, bucket)
                existing = conn.execute("SELECT counts FROM cohorts WHERE scene=? AND field=? AND bucket=?", params).fetchone()
                counts = json.loads(existing[0]) if existing else [0] * (n + 1)
                counts[0] += 1
                for i in lost:
                    counts[i + 1] += 1
                conn.execute("INSERT OR REPLACE INTO cohorts VALUES (?,?,?,?)", (*params, json.dumps(counts)))
        return values


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        if not self.path.startswith("/v1/choices/"):
            return self.send_error(404)
        try:
            body = json.dumps(lookup(self.server.db, self.path.split("/v1/choices/", 1)[1])).encode()
        except ValueError:
            return self.send_error(400)
        except sqlite3.Error:
            return self.send_error(503)
        self.reply(body)

    def do_POST(self):
        if self.path != "/v1/choices":
            return self.send_error(404)
        try:
            self.connection.settimeout(5)
            length = int(self.headers.get("Content-Length", 0))
            if not 0 < length <= 2048:
                return self.send_error(413)
            data = json.loads(self.rfile.read(length))
            body = json.dumps(tally(self.server.db, data)).encode()
        except (TypeError, ValueError, RecursionError):
            return self.send_error(400)
        except sqlite3.Error:
            return self.send_error(503)
        self.reply(body)

    def reply(self, body):
        self.send_response(200)
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            self.wfile.write(body)
        except ConnectionError:
            pass  # O cliente já mudou de trecho.


if __name__ == "__main__":
    cli = argparse.ArgumentParser()
    cli.add_argument("--port", type=int, default=8751)
    cli.add_argument("--db", default="choices.sqlite3")
    opts = cli.parse_args()
    with ThreadingHTTPServer(("127.0.0.1", opts.port), Handler) as httpd:
        httpd.db = opts.db
        httpd.serve_forever()
