"""Presupuesto orientativo de CPU y memoria para un laboratorio Kind."""
import json
import math
import re
import subprocess
import sys

MIB = 1024 ** 2


def quantity(value, cpu=False):
    """Normaliza cantidades Kubernetes y unidades de docker stats a mCPU o MiB."""
    match = re.fullmatch(r"(\d+(?:\.\d+)?(?:[Ee][+-]?\d+)?)([a-zA-Z]*)", str(value))
    if not match:
        raise ValueError(f"Cantidad no válida: {value}")
    number, unit = match.groups()
    factors = {"": 1, "n": 1e-9, "u": 1e-6, "m": 0.001, "k": 1000}
    for power, prefix in enumerate("KMGTPE", 1):
        factors[prefix] = 1000 ** power
        factors[prefix + "i"] = 1024 ** power
    factor = factors[unit.rstrip("B")]
    return float(number) * factor * (1000 if cpu else 1 / MIB)


def request(spec, key):
    def amount(container):
        requests = container.get("resources", {}).get("requests", {})
        return quantity(requests.get(key, 0), key == "cpu")

    # Los init containers reiniciables siguen activos durante la aplicación.
    sidecars = peak = 0
    for init in spec.get("initContainers", []):
        current = amount(init)
        peak = max(peak, sidecars + current)
        if init.get("restartPolicy") == "Always":
            sidecars += current
    running = sidecars + sum(amount(c) for c in spec.get("containers", []))
    return max(peak, running, amount(spec)) + quantity(spec.get("overhead", {}).get(key, 0), key == "cpu")


def budget(cpu, ram, stats, nodes, pods):
    used_cpu = used_ram = 0
    if not stats.strip():
        raise ValueError("Docker no informó consumo de contenedores")
    for line in stats.splitlines():
        percent, memory = line.split()[:2]
        used_cpu += float(percent.rstrip("%")) * 10
        used_ram += quantity(memory)
    available = {}
    for node in nodes:
        if node["spec"].get("unschedulable") or not any(
            c["type"] == "Ready" and c["status"] == "True" for c in node["status"]["conditions"]
        ):
            continue
        alloc = node["status"]["allocatable"]
        available[node["metadata"]["name"]] = [quantity(alloc["cpu"], True), quantity(alloc["memory"])]
    if not available:
        raise ValueError("No hay nodos Ready disponibles")
    reserved = [0, 0]
    waiting = [0, 0]
    for pod in pods:
        spec = pod["spec"]
        name = spec.get("nodeName")
        if pod["status"].get("phase") in ("Succeeded", "Failed"):
            continue
        for index, key in enumerate(("cpu", "memory")):
            amount = request(spec, key)
            reserved[index] += amount
            if name in available:
                available[name][index] -= amount
            elif not name:
                waiting[index] += amount
    # Los nodos Kind comparten el mismo motor. No sumar capacidades de Docker por nodo.
    totals = [cpu * 1000, ram / MIB]
    result = []
    for i, used in enumerate((used_cpu, used_ram)):
        node_free = sum(max(0, node[i]) for node in available.values()) - waiting[i]
        free = max(0, min(node_free, totals[i] - reserved[i]))
        margin = math.ceil(totals[i] * 0.10)
        usable = max(0, math.floor(min(totals[i] - used, free) - margin))
        result.append((int(totals[i]), math.ceil(used), int(free), margin, usable))
    return result


def measure(args):
    cpu, ram, need_cpu, need_ram = map(int, args)
    stats = subprocess.check_output(["docker", "stats", "--no-stream", "--format",
                                     "{{.CPUPerc}} {{.MemUsage}}"], text=True, timeout=20)

    def items(resource):
        output = subprocess.check_output(["kubectl", "get", resource, "-A", "-o", "json",
                                          "--request-timeout=15s"], timeout=30)
        return json.loads(output)["items"]

    values = budget(cpu, ram, stats, items("nodes"), items("pods"))
    print("  Recurso       Docker    En uso   K8s libre   Reserva   Utilizable   Adicional")
    enough = True
    for label, row, need in zip(("CPU (m)", "RAM (MiB)"), values, (need_cpu, need_ram)):
        total, used, free, margin, usable = row
        print(f"  {label:<11}{total:>9}{used:>10}{free:>12}{margin:>10}{usable:>13}{need:>12}")
        if need > usable:
            print(f"  Insuficiente {label}. Faltan {need - usable} para el presupuesto estimado.")
            enough = False
    return 0 if enough else 2


if __name__ == "__main__":
    try:
        sys.exit(measure(sys.argv[1:]))
    except (ValueError, KeyError, OSError, subprocess.SubprocessError, IndexError) as error:
        sys.exit(f"No se pudo medir la capacidad: {error}")
