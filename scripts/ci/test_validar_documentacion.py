"""Regresiones del contrato para validar los cierres semanales."""
import unittest

from validar_documentacion import comprobar_cierre


class CierreSemanal(unittest.TestCase):
    def test_acepta_auto_chequeo(self):
        comprobar_cierre("## Cierre de la semana\n### Auto-chequeo rápido\n", "guia.md")

    def test_acepta_encabezado_anterior(self):
        comprobar_cierre("## Cierre de la semana\n### Resultado esperado\n", "guia.md")

    def test_rechaza_si_falta_cualquier_encabezado_admitido(self):
        with self.assertRaises(SystemExit):
            comprobar_cierre("## Cierre de la semana\n### Autoevaluación\n", "guia.md")


if __name__ == "__main__":
    unittest.main()
