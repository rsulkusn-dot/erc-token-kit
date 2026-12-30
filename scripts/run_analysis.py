"""Static analysis runner (Slither, slither-check-erc) for the token kit.

Usage (from project root, with the Python venv that has slither installed):
    python scripts/run_analysis.py [out_dir] [contract ...]

For each contract it runs Slither with OpenZeppelin sources filtered out and
stores the JSON report plus a short summary; then runs slither-check-erc.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

REMAP = "@openzeppelin/=node_modules/@openzeppelin/"
CONTRACTS = {
    "ProjectToken": "erc20",
    "AssetCertificate": "erc721",
}


# solc-select ищет компиляторы в $VIRTUAL_ENV\.solc-select, только если переменная задана
# (то есть окружение активировано). Если сценарий запущен интерпретатором окружения без
# активации, переменная задается для дочерних процессов, чтобы использовался тот же каталог.
ENV = dict(os.environ)
if sys.prefix != sys.base_prefix and not ENV.get("VIRTUAL_ENV"):
    ENV["VIRTUAL_ENV"] = sys.prefix
# Вывод дочерних процессов – в UTF-8 независимо от кодовой страницы консоли, чтобы протоколы
# не зависели от того, в каком окне запущен сценарий.
ENV["PYTHONUTF8"] = "1"
ENV["PYTHONIOENCODING"] = "utf-8"


def run(cmd):
    p = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", env=ENV)
    return p.returncode, p.stdout, p.stderr


def slither(contract, out_dir: Path, src_dir="contracts"):
    json_path = out_dir / f"slither_{contract}.json"
    if json_path.exists():
        json_path.unlink()
    cmd = ["slither", f"{src_dir}/{contract}.sol", "--solc-remaps", REMAP,
           "--filter-paths", "node_modules", "--json", str(json_path)]
    code, out, err = run(cmd)
    (out_dir / f"slither_{contract}.txt").write_text(err + out, encoding="utf-8")
    findings = []
    # Если компиляция не удалась, отчет пустой: считаем это ошибкой, а не «0 замечаний».
    if not json_path.exists() or not json.loads(json_path.read_text(encoding="utf-8")).get("success"):
        raise SystemExit(f"Slither: анализ {contract} не выполнен, см. slither_{contract}.txt")
    if json_path.exists():
        data = json.loads(json_path.read_text(encoding="utf-8"))
        for d in (data.get("results") or {}).get("detectors", []):
            findings.append({
                "check": d["check"],
                "impact": d["impact"],
                "confidence": d["confidence"],
                "description": d["description"].strip().splitlines()[0],
            })
    return findings


def check_erc(contract, erc, out_dir: Path, src_dir="contracts"):
    cmd = ["slither-check-erc", f"{src_dir}/{contract}.sol", contract, "--erc", erc,
           "--solc-remaps", REMAP]
    code, out, err = run(cmd)
    text = err + out
    (out_dir / f"check-erc_{contract}.txt").write_text(text, encoding="utf-8")
    if code != 0 or "Traceback" in text:
        raise SystemExit(f"slither-check-erc: проверка {contract} не выполнена, см. check-erc_{contract}.txt")
    missing = [l for l in text.splitlines() if "[ ]" in l]
    return {"exit": code, "unchecked_items": missing}


def main():
    out_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "reports/analysis")
    out_dir.mkdir(parents=True, exist_ok=True)
    names = sys.argv[2:] or list(CONTRACTS)
    summary = {}
    for c in names:
        f = slither(c, out_dir)
        e = check_erc(c, CONTRACTS[c], out_dir)
        summary[c] = {"slither": f, "check_erc": e}
        print(f"== {c}: slither findings={len(f)}; check-erc unchecked={len(e['unchecked_items'])}")
        for x in f:
            print(f"   [{x['impact']}/{x['confidence']}] {x['check']}: {x['description']}")
        for m in e["unchecked_items"]:
            print("   check-erc:", m.strip())
    (out_dir / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2),
                                          encoding="utf-8")


if __name__ == "__main__":
    main()
