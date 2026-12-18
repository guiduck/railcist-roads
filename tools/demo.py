"""Gera a demo de Windows com o preset do projeto e testa o ZIP extraído."""
import argparse
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "DEMO-ATUAL"


def run(command, directory, timeout=180):
    result = subprocess.run(
        command, cwd=directory, timeout=timeout, text=True, encoding="utf-8",
        errors="replace", stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
    )
    if result.returncode or "ERROR:" in result.stdout:
        raise SystemExit(result.stdout[-3000:] or f"Falha em {command[0]}")
    return result.stdout


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot", type=Path, help="Godot 4.6.1 com templates Windows")
    godot = parser.parse_args().godot.resolve(strict=True)
    if not run([godot, "--version"], ROOT).startswith("4.6.1."):
        raise SystemExit("Use o Godot 4.6.1 com os templates da mesma versão.")
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    version = re.search(r'^config/version="(\d+\.\d+\.\d+)"$', project, re.M)[1]
    name = f"Railcist-Roads-Demo-v{version}-Windows-x64.zip"
    exe = f"Railcist Roads Demo v{version}.exe"
    OUT.mkdir(exist_ok=True)
    if any(p.name != ".gdignore" for p in OUT.iterdir()):
        raise SystemExit("Guarde a demo anterior em build/historico antes de gerar a nova.")
    with tempfile.TemporaryDirectory(prefix="railcist-") as folder:
        temp = Path(folder)
        source = temp / "projeto"
        source.mkdir()
        for item in ["project.godot", "export_presets.cfg"]:
            shutil.copy2(ROOT / item, source)
        for item in ["game", "assets"]:
            shutil.copytree(ROOT / item, source / item)
        (source / "tests").mkdir()
        shutil.copy2(ROOT / "tests/credits.gd", source / "tests")
        print(f"Importando e exportando a demo v{version} em pasta limpa...", flush=True)
        base = [godot, "--headless", "--path", source]
        run(base + ["--import"], source)
        run(base + ["--export-release", "Windows", temp / exe], source)
        credits = temp / "LICENCAS-GODOT.txt"
        run(base + ["--script", "tests/credits.gd", "--", credits], source)
        if "Godot Engine" not in credits.read_text(encoding="utf-8"):
            raise SystemExit("Avisos do Godot ausentes.")
        intro = (ROOT / "tools/LEIA-ME.txt").read_text(encoding="utf-8")
        (temp / "LEIA-ME.txt").write_text(intro.format(version=version), encoding="utf-8-sig")
        with zipfile.ZipFile(temp / name, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as package:
            for item in [exe, "LEIA-ME.txt", credits.name]:
                package.write(temp / item, item)
        print("Extraindo e abrindo a cópia de teste...", flush=True)
        check = temp / "teste"
        with zipfile.ZipFile(temp / name) as package:
            package.extractall(check)
        log = temp / "abertura.log"
        run([check / exe, "--headless", "--log-file", log,
             "--", "--no-save", "--smoke-demo"], check, timeout=60)
        content = log.read_text(encoding="utf-8")
        if "ERROR:" in content or "DEMO_READY" not in content:
            raise SystemExit(content or "Log de teste vazio.")
        digest = hashlib.sha256((temp / name).read_bytes()).hexdigest()
        (temp / "SHA256.txt").write_text(f"{digest}  {name}\n", encoding="ascii")
        for item in [name, "SHA256.txt"]:
            shutil.copy2(temp / item, OUT)
        shutil.copytree(check, OUT / "JOGAR")
        print(OUT / name, digest)


if __name__ == "__main__":
    main()
