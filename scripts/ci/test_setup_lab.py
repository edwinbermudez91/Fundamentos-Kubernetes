"""Pruebas de la CLI sin acceso al Docker ni al kubeconfig del usuario."""
import json
import os
import pty
import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / "semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh"


class Distribucion(unittest.TestCase):
    def test_script_sincronizado(self):
        build = SCRIPT.parent / "setup-lab" / "build.py"
        subprocess.run([sys.executable, str(build), "--check"], check=True)

    def test_contrato_productos(self):
        catalog = SCRIPT.parent / "setup-lab" / "catalogo.txt"
        products = [line.split()[0] for line in catalog.read_text().splitlines()
                    if line.strip() and not line.startswith("#")]
        for product in products:
            with self.subTest(product=product):
                module = SCRIPT.parent / "setup-lab" / "components" / (product + ".bash")
                operations = ["install", "healthy", "installed"]
                if product not in ("cilium", "calico", "loadbalancer"):
                    operations.append("uninstall")
                functions = [op + "_" + product.replace("-", "_") for op in operations]
                subprocess.run(["bash", "-ec", 'source "$1"; shift; for f; do declare -F "$f" >/dev/null; done',
                                "test", str(module), *functions], check=True)

    def test_webhook_metallb(self):
        module = SCRIPT.parent / "setup-lab/components/metallb.bash"
        for mode, code, attempts in [("startup", 0, 2), ("invalid", 1, 1), ("down", 1, 10)]:
            with self.subTest(mode=mode), tempfile.TemporaryDirectory() as tmp:
                result = subprocess.run(["bash", "-ec", """
                    source "$1"
                    cloud_install() { :; }
                    sleep() { :; }
                    kubectl() {
                        if [[ $1 == -n ]]; then echo pool; return 0; fi
                        test -s "$3" || return 2
                        echo apply >> "$WORK/calls"
                        if [[ $MODE == invalid ]]; then echo "denied the request"; return 1; fi
                        if [[ $MODE == startup && $(wc -l < "$WORK/calls") -gt 1 ]]; then return 0; fi
                        echo "failed calling webhook pool.metallb.io: connection refused" >&2
                        return 1
                    }
                    install_metallb
                """, "test", str(module)], capture_output=True,
                    env={**os.environ, "WORK": tmp, "MODE": mode, "METALLB_VERSION": "test"})
                self.assertEqual(result.returncode, code, result.stderr)
                self.assertEqual(len((Path(tmp) / "calls").read_text().splitlines()), attempts)

    def test_desinstalar_comprueba_helm(self):
        module = SCRIPT.parent / "setup-lab" / "componentes.bash"
        for state in ("absent", "remaining", "error"):
            with self.subTest(state=state):
                result = subprocess.run(["bash", "-ec", """
                    source "$1"
                    comp_namespace() { echo loki; }
                    fail() { exit 12; }
                    helm() {
                        if [[ $1 == list ]]; then
                            case "$STATE" in
                                remaining) echo loki ;;
                                error) return 13 ;;
                            esac
                        fi
                    }
                    cloud_remove loki
                """, "test", str(module)], env={**os.environ, "STATE": state})
                self.assertEqual(result.returncode, {"absent": 0, "remaining": 12, "error": 13}[state])

    def test_matriz_kind_cubre_catalogo_cloud(self):
        import yaml
        workflow = SCRIPT.parents[2] / ".github/workflows/setup-lab-kind.yml"
        jobs = yaml.safe_load(workflow.read_text())["jobs"]
        matrix = jobs["productos"]["strategy"]["matrix"]["include"]
        products = [name for group in matrix for name in group["productos"].split()]
        lines = (SCRIPT.parent / "setup-lab/catalogo.txt").read_text().splitlines()
        expected = [row[0] for row in map(str.split, lines) if len(row) > 1 and row[1] == "cloud"]
        self.assertCountEqual(products, expected)

    def test_grafana_comparte_release_con_prometheus(self):
        modules = SCRIPT.parent / "setup-lab"
        for lb, service in (("S", "LoadBalancer"), ("N", "NodePort")):
            with self.subTest(lb=lb):
                result = subprocess.run(["bash", "-euc", """
                    source componentes.bash
                    source components/prometheus.bash
                    source components/grafana.bash
                    ensure_namespace() { :; }
                    helm() { echo "$*"; }
                    PROMETHEUS_NS=monitoring PROMETHEUS_RELEASE=demo PROMETHEUS_VERSION=1.0
                    INSTALL_LB=$1 good='' reset='' GRAFANA_PASSWORD=dummy
                    install_grafana
                """, "test", lb], cwd=modules, text=True, capture_output=True, check=True)
                self.assertEqual(result.stdout.count("upgrade --install demo "), 1)
                self.assertIn("grafana.service.type=" + service, result.stdout)

    def test_script_independiente(self):
        with tempfile.TemporaryDirectory() as directory:
            script = Path(directory) / SCRIPT.name
            script.write_bytes(SCRIPT.read_bytes())
            result = subprocess.run(["bash", str(script), "--help"], cwd=directory,
                                    env=dict(os.environ, HOME=directory, KUBECAFE_NO_UPDATE_CHECK="1"),
                                    text=True, capture_output=True, check=True, timeout=10)
            self.assertIn("doctor", result.stdout)


class SetupLab(unittest.TestCase):
    script = SCRIPT

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for cmd in ("kind", "kubectl", "docker", "helm"):
            stub = self.root / cmd
            stub.write_text("""#!/bin/bash
echo "${0##*/} $*" >> "$HOME/calls"
case "${0##*/} $1" in
  "docker stats") if [[ -e "$HOME/stats" ]]; then cat "$HOME/stats"; else echo '3.5% 1GiB / 8GiB'; fi ;;
  "docker info") echo "4 8200000000" ;;
  "kind get") echo "using docker due to KIND_EXPERIMENTAL_PROVIDER" >&2; echo "demo" ;;
  "kubectl --request-timeout=10s"|"kubectl run"|"kubectl logs"|"kubectl delete") exit 0 ;;
  "kubectl -n")
    case "$*" in
      *kubecafe-lab*) echo '0|N|N|N|S|||kindnet' ;;
      *deployment/*) echo '1 1' ;;
      *headlamp*) exit 0 ;;
      *) exit 42 ;;
    esac ;;
  "kubectl get")
    case "$2" in
      nodes)
        if [[ "$*" == *"-o json "* ]]; then
          echo '{"items":[{"metadata":{"name":"n"},"spec":{},"status":{"allocatable":{"cpu":"4","memory":"8Gi"},"conditions":[{"type":"Ready","status":"True"}]}}]}'
        else
          printf 'True '
        fi ;;
      pods) echo '{"items":[]}' ;;
      sc) echo false ;;
      *) exit 42 ;;
    esac ;;
  "kubectl wait") exit 1 ;;
  "kind delete") exit 0 ;;
  "kind version"|"helm version"|"kubectl version") echo "test" ;;
  *) exit 42 ;;
esac
""")
            stub.chmod(0o700)

    def cli(self, *args, stdin="", ok=True, cols=80):
        env = {"COLUMNS": str(cols), "HOME": str(self.root), "PATH": f"{self.root}:{os.environ['PATH']}"}
        result = subprocess.run(["bash", str(self.script), *args], input=stdin, env=env,
                                text=True, capture_output=True, timeout=10)
        self.assertEqual(result.returncode, 0 if ok else 1, result.stdout + result.stderr)
        return result.stdout + result.stderr

    def test_dns_fallido_aunque_haya_logs(self):
        out = self.cli("verify", "--name", "demo", "--week", "01", ok=False)
        self.assertIn("✗  Resolución DNS desde Pod", out)
        self.assertIn("kubectl delete pod kc-dns-", (self.root / "calls").read_text())

    def test_sin_storageclass_por_defecto(self):
        out = self.cli("verify", "--name", "demo", "--week", "04", ok=False)
        self.assertIn("✗  StorageClass por defecto", out)
        self.assertNotIn("kubectl create", (self.root / "calls").read_text())

    def test_limpieza_con_kubeconfig_temporal(self):
        out = self.cli("clean", "--name", "demo", "--week", "04")
        self.assertIn("Recursos temporales", out)
        self.assertIn("kind get kubeconfig --name demo", (self.root / "calls").read_text())

    def test_menu_v12(self):
        for cols in (40, 80):
            menu = self.cli("menu-v1.2", stdin="0\n", cols=cols)
            self.assertIn("[8] Eliminar clúster", menu)
            self.assertIn("[9] Verificar DNS", menu)
            row = next(line for line in menu.splitlines() if "[1]" in line)
            self.assertEqual("[2]" in row, cols == 80)
        out = self.cli("menu-v1.2", stdin="8\ndemo\nELIMINAR otro\n")
        self.assertIn("cancelada", out)
        self.assertNotIn("kind delete", (self.root / "calls").read_text())

    def test_catalogo_sin_docker(self):
        out = self.cli("catalog")
        self.assertIn("loadbalancer", out)
        self.assertIn("junto con prometheus", out)
        self.assertFalse((self.root / "calls").exists())
        self.assertRegex(self.cli("catalog", "--name", "demo"), r"loadbalancer.*bloqueado")
        self.assertIn("prometheus grafana", self.cli(
            "uninstall", "--component", "grafana", "--name", "demo", "--dry-run"))

    def test_catalogo_rechaza_cni_incompatible(self):
        out = self.cli("install", "--name", "demo", "--component", "loadbalancer", ok=False)
        self.assertIn("no es compatible", out)
        self.assertNotIn("kubectl apply", (self.root / "calls").read_text())

    def test_dependencias_catalogo(self):
        src = shutil.copytree(SCRIPT.parent / "setup-lab", self.root / "setup-lab")
        manifest = src / "catalogo.txt"
        original = manifest.read_text()
        for name in ("uno", "dos", "tres"):
            (src / "components" / (name + ".bash")).write_text(f"""
healthy_{name}() {{ test -e "$HOME/{name}"; }}
installed_{name}() {{ healthy_{name}; }}
install_{name}() {{ echo {name} >> "$HOME/order"; touch "$HOME/{name}"; }}
uninstall_{name}() {{ echo unexpected >> "$HOME/order"; }}
""")
        build = [sys.executable, str(src / "build.py")]
        for dependency, expected in (("ausente", "desconocida"), ("dos", "circular"), ("-", "")):
            manifest.write_text(original +
                                f"uno extra default TRIVY_VERSION - {dependency} uno\n"
                                "dos extra default TRIVY_VERSION - uno dos\n"
                                "tres extra default TRIVY_VERSION - dos,uno tres\n")
            result = subprocess.run(build, capture_output=True, text=True)
            if expected:
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(expected, result.stderr)
            else:
                self.assertEqual(result.returncode, 0, result.stderr)
        self.script = self.root / "setup-lab.sh"
        self.assertIn("tres", self.cli("catalog"))
        for shell in ("bash", "zsh"):
            self.assertIn("tres", self.cli("completion", shell))
        for _ in range(2):
            self.cli("install", "--component", "tres", "--name", "demo")
        out = self.cli("uninstall", "--component", "uno", "--name", "demo", ok=False)
        self.assertIn("Retira primero dos", out)
        self.assertEqual((self.root / "order").read_text().splitlines(), ["uno", "dos", "tres"])

    def test_stacks_offline_y_argumentos(self):
        result = self.cli("stacks")
        self.assertIn("observabilidad", result)
        self.assertIn("prometheus, grafana", result)
        self.assertFalse((self.root / "calls").exists())
        for args in (("install", "--stack", "otro"),
                     ("install", "--stack", "gitops", "--component", "harbor"),
                     ("verify", "--stack", "final", "--week", "03"),
                     ("delete", "--stack", "operacion")):
            self.cli(*args, ok=False)
        for shell in ("bash", "zsh"):
            self.assertIn("observabilidad", self.cli("completion", shell))

    def test_generador_rechaza_stacks_invalidos(self):
        src = shutil.copytree(SCRIPT.parent / "setup-lab", self.root / "setup-lab")
        path = src / "stacks.json"
        data = json.loads(path.read_text())
        for members, message in [(["inexistente"], "Producto desconocido"),
                                 (["loadbalancer", "calico"], "CNI incompatibles"),
                                 (["grafana"], "estimación válida")]:
            data["stacks"] = {"prueba": members}
            data["estimaciones_mcpu_mib"] = {}
            path.write_text(json.dumps(data))
            result = subprocess.run([sys.executable, str(src / "build.py")],
                                    text=True, capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(message, result.stderr)
            self.assertFalse((self.root / SCRIPT.name).exists())

    def test_stack_presupuesto_y_deduplicacion(self):
        args = ("install", "--name", "demo", "--stack", "observabilidad")
        out = self.cli(*args, "--dry-run")
        self.assertEqual(out.count("Pendiente"), 2)
        self.assertRegex(out, r"RAM .*1664\s*\n")
        self.assertIn("suficiente", out)
        (self.root / "stats").write_text("2.0% 7GiB / 8GiB")
        self.assertIn("Capacidad insuficiente", self.cli(*args, ok=False))
        (self.root / "stats").write_text("390.0% 1GiB / 8GiB")
        self.assertIn("Insuficiente CPU", self.cli(*args, ok=False))
        (self.root / "stats").write_text("")
        self.assertIn("Medición incompleta", self.cli(*args, ok=False))
        calls = (self.root / "calls").read_text()
        self.assertNotIn("helm upgrade", calls)
        self.assertNotIn("kubectl apply", calls)

    def test_reservas_kind_comparten_motor(self):
        import runpy
        model = runpy.run_path(str(SCRIPT.parent / "setup-lab" / "recursos.py"))
        nodes = [{"metadata": {"name": name}, "spec": {},
                  "status": {"allocatable": {"cpu": "4", "memory": "4Gi"},
                             "conditions": [{"type": "Ready", "status": "True"}]}}
                 for name in ("n1", "n2")]
        pods = [{"status": {"phase": "Running"},
                 "spec": {"nodeName": name, "containers": [
                     {"resources": {"requests": {"cpu": "1200m", "memory": "1Gi"}}}]}}
                for name in ("n1", "n2")]
        cpu, mem = model["budget"](4, 4096 * 1024**2, "5% 128MiB / 4GiB", nodes, pods)
        self.assertEqual(cpu[-1], 1200)
        self.assertEqual(mem[-1], 1638)
        pending = {"status": {"phase": "Pending"}, "spec": {"containers": [
            {"resources": {"requests": {"cpu": "3"}}}]}}
        cpu, _ = model["budget"](4, 4096 * 1024**2, "5% 128MiB / 4GiB", nodes, pods + [pending])
        self.assertEqual(cpu[-1], 0)
        self.assertEqual(model["request"]({"initContainers": [
            {"resources": {"requests": {"memory": "500Mi"}}}],
            "containers": [{"resources": {"requests": {"memory": "200Mi"}}}]}, "memory"), 500)

    def test_stack_red_incompatible(self):
        out = self.cli("install", "--name", "demo", "--stack", "networking", ok=False)
        self.assertIn("no es compatible", out)
        self.assertNotIn("docker stats", (self.root / "calls").read_text())

    def test_verificar_stack_no_instala(self):
        self.cli("verify", "--name", "demo", "--stack", "gitops", ok=False)
        self.assertNotIn("helm upgrade", (self.root / "calls").read_text())

    def test_v17_catalogo_y_stacks(self):
        catalog = self.cli("catalog")
        self.assertIn("v1.7.1", catalog)
        for product in ("hubble", "loki", "alloy", "tempo", "cert-manager", "kyverno",
                        "keda", "argo-rollouts", "metallb", "cloudnative-pg"):
            self.assertRegex(catalog, rf"(?m)^  {product} +")
        stacks = self.cli("stacks")
        self.assertRegex(stacks, r"telemetria +loki, tempo, alloy")
        self.assertRegex(stacks, r"red-cilium +cilium, hubble, loadbalancer")
        self.assertRegex(stacks, r"(?m)^  final +prometheus, grafana, argocd, harbor, trivy$")
        self.assertFalse((self.root / "calls").exists())

    def test_v17_componentes(self):
        out = self.cli("verify", "--component", "alloy", "--name", "demo", "--dry-run")
        self.assertIn("loki tempo", out)
        self.cli("verify", "--component", "alloy", "--week", "01", ok=False)
        self.cli("verify", "--component", "inexistente", ok=False)
        self.cli("install", "--name", "demo", "--component", "hubble", ok=False)
        self.assertNotIn("helm upgrade", (self.root / "calls").read_text())

    def test_v17_redes_excluyentes(self):
        stub = self.root / "kubectl"
        stub.write_text(stub.read_text().replace("0|N|N|N|S|||kindnet", "0|S|S|N|S|||cilium"))
        out = self.cli("install", "--name", "demo", "--component", "metallb", ok=False)
        self.assertIn("no es compatible", out)
        self.assertNotIn("helm upgrade", (self.root / "calls").read_text())

    def test_perfiles(self):
        for perfil, nodos, omitidos in [
            ("basico", "Solo control plane", ["Cilium y Gateway API", "LoadBalancer", "Headlamp"]),
            ("completo", "2 workers", []),
        ]:
            with self.subTest(perfil=perfil):
                plan = self.cli("create", "--profile", perfil, "--dry-run")
                self.assertIn(nodos, plan)
                self.assertIn("+  Metrics Server", plan)
                self.assertEqual(plan.count("(omitido)"), len(omitidos))
                for nombre in omitidos:
                    self.assertIn(nombre + " (omitido)", plan)
        plan = self.cli("create", "--profile", "personalizado", "--workers", "1",
                        "--no-cilium", "--no-metrics", "--dry-run")
        self.assertIn("1 worker", plan)
        self.assertIn("+  Headlamp", plan)
        self.assertEqual(plan.count("(omitido)"), 3)
        self.assertFalse((self.root / ".local").exists())

    def test_rechazar_entradas_invalidas(self):
        for args in [
            ("create", "--no-cilium", "--lb"), ("create", "--workers", "-1"),
            ("create", "--lb-start", "172.18.0.1"), ("create", "--profile", "desconocido"),
            ("create", "--name", "../ruta"), ("doctor", "--workers", "1"),
            ("repair", "--component", "otro"), ("delete", "--name", "ausente"),
        ]:
            with self.subTest(args=args):
                self.cli(*args, "--dry-run", ok=False)

    def test_borrado_requiere_confirmacion_exacta(self):
        self.assertIn("Simulación", self.cli("delete", "--name", "demo", "--dry-run"))
        self.assertIn("cancelada", self.cli("delete", "--name", "demo", stdin="ELIMINAR otro\n"))
        self.assertIn("cancelada", self.cli(stdin="15\n1\nno\n"))
        self.assertNotIn("kind delete", (self.root / "calls").read_text())

    def test_menu_responsivo(self):
        for cols in (40, 80):
            menu = self.cli(stdin="0\n", cols=cols)
            self.assertNotIn("KIND_EXPERIMENTAL_PROVIDER", menu)
            self.assertNotIn("\x1b", menu)
            self.assertIn("[15]", menu)
            self.assertIn("Eliminar clúster", menu)
            self.assertIn("Diagnóstico (doctor)", menu)
            linea = next(fila for fila in menu.splitlines() if "[ 1]" in fila)
            self.assertEqual("[ 2]" in linea, cols == 80)

    def test_reintento_interactivo(self):
        # El sustituto local de Kind solo registra la orden.
        master, slave = pty.openpty()
        self.addCleanup(os.close, slave)
        self.addCleanup(os.close, master)
        os.write(master, b"15\n1\nELIMINAR\nELIMINAR otro\nELIMINAR demo\n")
        env = {"HOME": str(self.root), "PATH": f"{self.root}:{os.environ['PATH']}"}
        result = subprocess.run(["bash", str(SCRIPT)], stdin=slave, env=env,
                                text=True, capture_output=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Falta el nombre", result.stderr)
        self.assertIn("La frase no coincide", result.stderr)
        borrados = [c for c in (self.root / "calls").read_text().splitlines()
                    if c.startswith("kind delete")]
        self.assertEqual(borrados, ["kind delete cluster --name demo"])

    def test_ayuda_y_diagnostico(self):
        self.assertIn("doctor", self.cli("--help"))
        for command in ("doctor", "diagnostico"):
            self.assertRegex(self.cli(command, "--name", "demo", "--dry-run"), r"Acción\s+doctor")

    def test_cni_calico_y_versiones(self):
        plan = self.cli("create", "--cni", "calico", "--calico-version", "v3.32.4", "--dry-run")
        self.assertIn("Calico CNI (sin LB Cilium)", plan)
        self.assertIn("LoadBalancer (omitido)", plan)
        self.assertIn("v3.32.4", plan)
        self.cli("create", "--cni", "calico", "--lb", "--dry-run", ok=False)
        plan_k8s = self.cli("create", "--k8s-version", "v1.35.8", "--cilium-version", "1.20.4", "--dry-run")
        self.assertIn("v1.35.8", plan_k8s)
        self.assertIn("1.20.4", plan_k8s)
        self.cli("create", "--k8s-version", "bad!ver", "--dry-run", ok=False)

    def test_comandos_v15(self):
        self.assertIn("complete -F _kubecafe_setup_lab", self.cli("completion", "bash"))
        self.assertIn("#compdef setup-lab.sh", self.cli("completion", "zsh"))
        self.assertIn("sin eliminar el clúster", self.cli("uninstall", "--name", "demo", "--component", "trivy", "--dry-run"))
        self.assertIn("temporales de la semana 00", self.cli("clean", "--week", "00", "--dry-run"))
        self.assertIn("guía, el reto y los enlaces", self.cli("guide", "--week", "03", "--dry-run"))
        self.assertIn("consolas instaladas", self.cli("access", "--name", "demo", "--dry-run"))

    def test_config_persistente(self):
        out = self.cli("config", "--set-name", "mi-lab", "--set-cni", "calico", "--set-profile", "basico")
        self.assertIn("mi-lab", out)
        self.assertIn("calico", out)
        self.assertIn("basico", out)
        plan = self.cli("create", "--dry-run")
        self.assertIn("mi-lab", plan)
        self.assertIn("Calico CNI", plan)
        reset_out = self.cli("config", "--reset")
        self.assertIn("restablecidas", reset_out)
        self.assertIn("kubecafe", reset_out)


if __name__ == "__main__":
    unittest.main()
