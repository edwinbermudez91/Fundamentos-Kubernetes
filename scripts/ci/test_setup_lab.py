"""Pruebas de la CLI sin acceso al Docker ni al kubeconfig del usuario."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / "semana-01-arquitectura/0.prepara-tu-laboratorio/setup-lab.sh"


class SetupLab(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        for cmd in ("kind", "kubectl", "docker", "helm"):
            stub = self.root / cmd
            stub.write_text("""#!/bin/bash
echo "${0##*/} $*" >> "$HOME/calls"
case "${0##*/} $1" in
  "docker info") echo "4 8200000000" ;;
  "kind get") echo "demo" ;;
  "kind version"|"helm version"|"kubectl version") echo "test" ;;
  *) exit 42 ;;
esac
""")
            stub.chmod(0o700)

    def cli(self, *args, stdin="", ok=True):
        env = {"HOME": str(self.root), "PATH": f"{self.root}:{os.environ['PATH']}"}
        result = subprocess.run(["bash", str(SCRIPT), *args], input=stdin, env=env,
                                text=True, capture_output=True, timeout=10)
        self.assertEqual(result.returncode, 0 if ok else 1, result.stdout + result.stderr)
        return result.stdout + result.stderr

    def test_perfiles(self):
        for perfil, plan in [
            ("basico", "workers=0 Cilium=N LB=N métricas=S Headlamp=N"),
            ("completo", "workers=2 Cilium=S LB=S métricas=S Headlamp=S"),
        ]:
            with self.subTest(perfil=perfil):
                self.assertIn(plan, self.cli("create", "--profile", perfil, "--dry-run"))
        self.assertIn("workers=1 Cilium=N LB=N métricas=N Headlamp=S",
                      self.cli("create", "--profile", "personalizado", "--workers", "1",
                               "--no-cilium", "--no-metrics", "--dry-run"))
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
        self.assertIn("cancelada", self.cli(stdin="8\ndemo\nno\n"))
        self.assertNotIn("kind delete", (self.root / "calls").read_text())

    def test_ayuda_y_diagnostico(self):
        self.assertIn("doctor", self.cli("--help"))
        for command in ("doctor", "diagnostico"):
            self.assertIn("Acción: doctor", self.cli(command, "--name", "demo", "--dry-run"))


if __name__ == "__main__":
    unittest.main()
