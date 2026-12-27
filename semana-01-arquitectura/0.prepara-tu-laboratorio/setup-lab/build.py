"""Genera el script autónomo de KubeCafé con la biblioteca estándar."""
import argparse
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

SOURCE = Path(__file__).resolve().parent
OUTPUT = SOURCE.parent / "setup-lab.sh"
# El orden importa. Algunos módulos inicializan variables o procesan argumentos.
MODULES = (
    "inicio", "interfaz", "entorno", "catalogo", "stacks", "ayuda", "preferencias", "cli", "menu", "menu-v12",
    "perfiles", "cluster", "salud", "guias", "informe", "semanas", "componentes",
    "components/*",
    "limpieza", "acciones", "aprovisionamiento",
)


def catalog():
    """Valida el manifiesto y ordena las dependencias antes de generar Bash."""
    products = {}
    environment = (SOURCE / "entorno.bash").read_text()
    for number, line in enumerate((SOURCE / "catalogo.txt").read_text().splitlines(), 1):
        fields = line.split("#", 1)[0].split()
        if not fields:
            continue
        if len(fields) != 7 or not all(re.fullmatch(r"[a-zA-Z0-9_,-]+", f) for f in fields):
            sys.exit(f"catalogo.txt línea {number} inválida")
        name, kind, ns, version, cni, deps, owner = fields
        if not re.fullmatch(r"[a-z][a-z0-9-]*", name) or name in products:
            sys.exit(f"Producto inválido o duplicado: {name}")
        if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", ns):
            sys.exit(f"Namespace inválido: {ns}")
        if kind not in ("base", "red", "extra", "cloud") or cni not in ("-", "calico", "cilium", "kindnet"):
            sys.exit(f"Tipo o CNI inválido: {name}")
        if not re.fullmatch(r"[A-Z_]+_VERSION", version) or not re.search(
                rf"^{version}=", environment, re.M):
            sys.exit(f"Versión desconocida: {version}")
        module = SOURCE / "components" / (name + ".bash")
        if not module.exists():
            sys.exit(f"Falta el módulo de {name}")
        operations = ["healthy", "installed", "install"]
        if kind != "red":
            operations.append("uninstall")
        body = module.read_text()
        for op in operations:
            if f"{op}_{name.replace('-', '_')}() {{" not in body:
                sys.exit(f"Falta {op} en {name}")
        products[name] = (kind, ns, version, cni, deps, owner)

    def visit(name, path, plan):
        if name in path:
            sys.exit("Dependencia circular: " + " -> ".join(path + [name]))
        if name not in products:
            sys.exit(f"Dependencia desconocida: {name}")
        if name in plan:
            return
        deps = products[name][4]
        if deps != "-":
            for dep in deps.split(","):
                visit(dep, path + [name], plan)
        plan.append(name)

    plans = {}
    rows = []
    for name, (kind, ns, version, cni, deps, owner) in products.items():
        if owner not in products or products[owner][-1] != owner or products[owner][:5] != products[name][:5]:
            sys.exit(f"Instalación compartida incompatible: {name}")
        plan = []
        visit(name, [], plan)
        plans[name] = plan
        networks = {products[p][3] for p in plan} - {"-"}
        if len(networks) > 1:
            sys.exit(f"Dependencias con CNI incompatibles: {name}")
        cni = next(iter(networks), "-")
        rows.append(f"register_product {name} {kind} {ns} {version} {cni} {owner} '{' '.join(plan[:-1])}'")
    return products, plans, "\n".join(rows)


def stack_plans(products, plans):
    data = json.loads((SOURCE / "stacks.json").read_text())
    costs = data["estimaciones_mcpu_mib"]
    rows = []
    for name, members in data["stacks"].items():
        if not re.fullmatch(r"[a-z][a-z0-9-]*", name) or not isinstance(members, list) or not members:
            sys.exit(f"Stack inválido: {name}")
        owners = []
        networks = set()
        for product in members:
            if product not in plans:
                sys.exit(f"Producto desconocido en {name}: {product}")
            for item in plans[product]:
                networks.add(products[item][3])
                owner = products[item][-1]
                if owner not in owners:
                    owners.append(owner)
        if len(networks - {"-"}) > 1:
            sys.exit(f"CNI incompatibles en {name}")
        for owner in owners:
            cost = costs.get(owner)
            if not isinstance(cost, list) or len(cost) != 2 or not all(type(n) is int and n > 0 for n in cost):
                sys.exit(f"Falta estimación válida para {owner}")
        label = ", ".join(p for o in owners for p in products if products[p][-1] == o)
        cpu, memory = (" ".join(str(costs[o][i]) for o in owners) for i in range(2))
        rows.append(f"{name}) STACK_LABEL='{label}'\n"
                    f"      STACK_PLAN=({' '.join(owners)})\n"
                    f"      STACK_CPU=({cpu})\n      STACK_MEM=({memory}) ;;")
    return " ".join(data["stacks"]), "\n    ".join(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir")
    args = parser.parse_args()
    products, plans, registration = catalog()
    names, stacks = stack_plans(products, plans)
    files = []
    for name in MODULES:
        if name == "components/*":
            files.extend(SOURCE / "components" / (p + ".bash") for p in products)
        else:
            files.append(SOURCE / (name + ".bash"))
    extra = set(SOURCE.rglob("*.bash")) - set(files)
    if extra:
        sys.exit("Módulos sin registrar en MODULES: " + ", ".join(sorted(p.name for p in extra)))
    content = b"\n".join(path.read_bytes() for path in files)
    content = content.replace(b"# @PRODUCTS@", registration.encode())
    content = content.replace(b"@PRODUCT_NAMES@", " ".join(products).encode())
    content = content.replace(b"@STACK_NAMES@", names.encode())
    content = content.replace(b"# @STACK_PLANS@", stacks.encode())
    model = (SOURCE / "recursos.py").read_bytes()
    compile(model, "recursos.py", "exec")
    content = content.replace(b"# @RESOURCE_MODEL@", model.rstrip())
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
