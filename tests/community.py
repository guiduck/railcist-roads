"""Teste HTTP isolado entre dois clientes Godot e um banco temporário."""
from pathlib import Path
import subprocess
import sys
import os
import tempfile
import threading
from http.server import ThreadingHTTPServer

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "tools"))
from choices_server import Handler, lookup, tally

with tempfile.TemporaryDirectory() as tmp, ThreadingHTTPServer(("127.0.0.1", 0), Handler) as server:
    server.db = str(Path(tmp) / "test.db")
    sample = dict(id="a"*32, scene="b"*64, n=2, lane=0, wait=0, fault=False, lost=[0], profile={"nation":"BR"})
    tally(server.db, sample)
    assert tally(server.db, sample)[0] == 1
    assert not lookup(server.db, sample["scene"])["groups"]
    for invalid in ({"nation":"Brasil"}, {"age":25}, {"gender":"invalid"}, {"name":"person"}):
        try:
            tally(server.db, dict(sample, profile=invalid))
        except ValueError:
            continue
        raise AssertionError("Perfil inválido aceito")
    threading.Thread(target=server.serve_forever, daemon=True).start()
    result = subprocess.run([sys.argv[1], "--headless", "--path", str(root), "--script", "tests/choices.gd", "--quit-after", "1200"], env=dict(os.environ, TEST_CHOICES_URL=f"http://127.0.0.1:{server.server_port}"), capture_output=True, timeout=30)
    server.shutdown()
    print(result.stdout.decode("utf8"))
    print(result.stderr.decode("utf8"))
    assert result.returncode == 0 and b"OK: dois clientes" in result.stdout and b"ERROR" not in result.stderr
