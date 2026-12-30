"""Regresiones de la detección de charts en el verificador local."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[2]


class VerificarHelm(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        scripts = self.root / "scripts"
        scripts.mkdir()
        shutil.copy(ROOT / "scripts/verificar-reto.sh", scripts)
        self.week = self.root / "aportes-comunidad/soluciones-retos/prueba/semana-06"
        self.week.mkdir(parents=True)
        self.bin = self.root / "bin"
        self.bin.mkdir()
        for name, body in {
            "node": "exit 0",
            "helm": 'printf "%s\\n" "$*" >> "$HELM_LOG"\nexit "${HELM_STATUS:-0}"',
        }.items():
            command = self.bin / name
            command.write_text(f"#!/bin/sh\n{body}\n", encoding="utf-8")
            command.chmod(0o755)
        self.log = self.root / "helm.log"
        self.env = {**os.environ, "PATH": f"{self.bin}{os.pathsep}{os.environ['PATH']}", "HELM_LOG": str(self.log)}

    def create_chart(self, relative_path):
        chart = self.week / relative_path
        chart.mkdir(parents=True)
        (chart / "Chart.yaml").write_text("apiVersion: v2\nname: prueba\nversion: 0.1.0\n", encoding="utf-8")

    def run_verifier(self):
        return subprocess.run(
            ["bash", str(self.root / "scripts/verificar-reto.sh"), "prueba", "semana-06"],
            cwd=self.root, env=self.env, text=True, capture_output=True, check=False,
        )

    def test_rechaza_carpeta_intermedia_sin_simular_lint(self):
        self.create_chart("2.reto-roto/01-chart")
        result = self.run_verifier()
        self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("impide reconocer los retos anidados", result.stdout)
        self.assertIn("no se ejecutó helm lint", result.stdout)
        self.assertFalse(self.log.exists())

    def test_valida_chart_en_la_carpeta_semanal(self):
        self.create_chart("01-chart")
        result = self.run_verifier()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Helm OK", result.stdout)
        self.assertIn("semana-06/01-chart/", self.log.read_text(encoding="utf-8"))

    def test_informa_cuando_no_hay_charts(self):
        result = self.run_verifier()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("no se ejecutó helm lint", result.stdout)
        self.assertIn("Algunas comprobaciones se omitieron", result.stdout)
        self.assertNotIn("¡Todo listo!", result.stdout)
        self.assertFalse(self.log.exists())

    def test_informa_herramientas_ausentes_sin_declarar_exito(self):
        (self.bin / "helm").unlink()
        for name in ("bash", "dirname", "find"):
            (self.bin / name).symlink_to(shutil.which(name))
        self.env["PATH"] = str(self.bin)
        result = self.run_verifier()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("No se encontró un validador YAML", result.stdout)
        self.assertIn("Helm no está instalado", result.stdout)
        self.assertIn("Algunas comprobaciones se omitieron", result.stdout)
        self.assertNotIn("Sintaxis YAML válida", result.stdout)
        self.assertNotIn("¡Todo listo!", result.stdout)

    def test_error_de_helm_falla_la_verificacion(self):
        self.create_chart("01-chart")
        self.env["HELM_STATUS"] = "1"
        result = self.run_verifier()
        self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Error Helm", result.stdout)


if __name__ == "__main__":
    unittest.main()
