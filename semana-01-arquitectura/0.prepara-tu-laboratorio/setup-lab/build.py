"""Genera el script autónomo de KubeCafé con la biblioteca estándar."""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile

SOURCE = Path(__file__).resolve().parent
OUTPUT = SOURCE.parent / "setup-lab.sh"
# El orden importa. Algunos módulos inicializan variables o procesan argumentos.
MODULES = (
    "inicio", "interfaz", "entorno", "ayuda", "preferencias", "cli", "menu", "menu-v12",
    "perfiles", "cluster", "salud", "guias", "informe", "semanas", "componentes",
    "components/cilium",
    "components/calico",
    "components/loadbalancer",
    "components/metrics-server",
    "components/headlamp",
    "components/prometheus",
    "components/grafana",
    "components/argocd",
    "components/harbor",
    "components/trivy",
    "limpieza", "acciones", "aprovisionamiento",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir")
    args = parser.parse_args()
    files = [SOURCE / (name + ".bash") for name in MODULES]
    extra = set(SOURCE.rglob("*.bash")) - set(files)
    if extra:
        sys.exit("Módulos sin registrar en MODULES: " + ", ".join(sorted(p.name for p in extra)))
    content = b"\n".join(path.read_bytes() for path in files)
    subprocess.run(["bash", "-n"], input=content, check=True)
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_bytes() != content:
            sys.exit("setup-lab.sh desactualizado. Ejecuta python3 setup-lab/build.py desde el laboratorio.")
        return

    # Reemplazo atómico para que una ejecución en curso conserve su archivo.
    with tempfile.TemporaryDirectory(dir=OUTPUT.parent) as directory:
        path = Path(directory) / OUTPUT.name
        path.write_bytes(content)
        path.chmod(0o755)
        path.replace(OUTPUT)


if __name__ == "__main__":
    main()
