"""Empacotamento local. Rode depois de gerar, instalar o exemplo e construir o wheel."""

import hashlib, json, tomllib, zipfile, re
from pathlib import Path

base = Path(__file__).resolve().parent
version = json.loads((base / "php/composer.json").read_text())["version"]
assert (
    tomllib.loads((base / "python/pyproject.toml").read_text())["project"]["version"]
    == version
)
wheel = "dist/argws_banking-" + version + "-py3-none-any.whl"
out = base / "dist"
assert (base / wheel).is_file()
for file in (base / "php/src").iterdir():
    assert (
        file.read_bytes()
        == (base / "examples/php/vendor/argws/banking/src" / file.name).read_bytes()
    ), "Atualize o vendor do exemplo"
with zipfile.ZipFile(base / wheel) as w:
    for file in (base / "python/argws_banking").iterdir():
        if file.is_file():
            assert (
                w.read("argws_banking/" + file.name) == file.read_bytes()
            ), "Atualize o wheel"

common = [
    "docs/OPERACOES.md",
    "docs/CONFIGURACAO.md",
    "docs/MULTIBANCO.md",
    "docs/JORNADAS.md",
    "docs/INSTALACAO.md",
    "examples/operacoes.json", "examples/accounts.demo.json",
    "examples/profile.example.json",
    "examples/connect.js",
]
php = [
    "php/composer.json",
    "php/src/*",
    "examples/php/vendor/**/*",
    "examples/php/demo.php", "examples/php/contas.php",
    "examples/php/composer.*",
    "examples/BankingServiceProvider.php",
    "tests/sdk.php",
]
installer = f"dist/ARGWS-Banking-Delphi-Setup-{version}.exe"
assert (base / installer).read_bytes()[:2] == b"MZ"
pas = ["delphi/*", "installer/*.ps1", "installer/*.nsi", installer]
full = [
    "README.md",
    ".gitignore", ".gitattributes", "VERSION", "composer.json", "Dockerfile",
    ".github/workflows/*.yml", ".github/releases/*", "scripts/*",
    "contract/*.py", "contract/*.json",
    "generate.py",
    "package.py",
    "requirements-dev.txt",
    "python/argws_banking/*",
    "python/pyproject.toml",
    "examples/demo.py", "examples/contas.py",
    "tests/*",
    "docs/*",
    wheel,
]


def bundle(label, patterns):
    name = "ARGWS-Banking" + label + "-" + version
    target = out / (name + ".zip")
    files = set()
    for pattern in patterns:
        files.update(p for p in base.glob(pattern) if p.is_file())
    hashes = []
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for p in sorted(files):
            rel = p.relative_to(base)
            if p.is_symlink() or rel.suffix not in (
                ".exe", ".ps1", ".sh", ".nsi", ".yml",
                ".pas", ".dfm", ".dcr",
                ".dpk",
                ".inc",
                ".dpr",
                ".json",
                ".md",
                ".py",
                ".js",
                ".toml",
                ".whl",
                ".php",
                ".txt",
                ".lock",
                "",
            ):
                continue
            if rel.suffix == ".exe" and rel.as_posix() != installer:
                continue
            if rel.suffix == "" and p.name not in ("LICENSE", ".gitignore", ".gitattributes", "Dockerfile", "VERSION"):
                continue
            buf = p.read_bytes()
            if rel.suffix in (".pas", ".dfm", ".dpr", ".inc", ".dpk"):
                buf = buf.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")
            assert (
                b"-----BEGIN " + b"PRIVATE KEY" not in buf
                and b"/workspace/" + b"scratch/" not in buf
            )
            rel = rel.as_posix()
            hashes.append(hashlib.sha256(buf).hexdigest() + "  " + rel)
            z.writestr(name + "/" + rel, buf)
        if label:
            start = (
                "php examples/php/demo.php"
                if label == "-PHP"
                else "DemoBanking.dpr na pasta delphi"
            )
            z.writestr(
                name + "/README.md",
                f"# {name}\n\nComece com {start}. Leia docs/INSTALACAO.md para integrar ao ERP. O modo demo é local e não movimenta dinheiro. O Delphi requer validação no RAD Studio. A homologação bancária está pendente.\n",
            )
        z.writestr(name + "/SHA256SUMS", "\n".join(hashes) + "\n")
    if label in ("", "-Delphi"):
        with zipfile.ZipFile(target) as check:
            resource = "delphi/ArgwsPalette.dcr"
            assert check.read(name + "/" + resource) == (base / resource).read_bytes()
    print(target.name, len(files), target.stat().st_size)


bundle("-PHP", common + php)
bundle("-Delphi", common + pas)
bundle("", common + php + pas + full)
