"""Várias contas e meios no mesmo processo. Apenas demonstração."""
import json
from pathlib import Path
from argws_banking import BankingManager

base = Path(__file__).resolve().parent
model = json.loads((base / "accounts.demo.json").read_text(encoding="utf-8"))
samples = json.loads((base / "operacoes.json").read_text(encoding="utf-8"))
with BankingManager() as manager:
    for a in model["accounts"]:
        manager.register(a["id"], a["routes"], enabled=a["enabled"])
    for channel, account in model["defaults"].items():
        manager.set_default(channel, account)
    manager.set_enabled("cora-01", True)
    data = samples["asaas_cobrar"]["dados"].copy()
    del data["meio"]
    results = [
        manager.charge("pix", data, "empresa-pix-fatura-001"),
        manager.charge("credito", data, "empresa-credito-fatura-002"),
        manager.charge("boleto", samples["inter_boleto"]["dados"], "empresa-boleto-fatura-003"),
        manager.charge("boleto", samples["cora_boleto"]["dados"], "empresa-boleto-fatura-004", "cora-01"),
        manager.charge("debito", samples["cobrar_debito"]["dados"], "empresa-debito-fatura-005"),
        manager.charge("checkout", samples["mercado_pago_checkout"]["dados"], "empresa-link-fatura-006"),
    ]
    for r in results:
        print(r["conta"], r["meio"], r["operacao"], r["ambiente"])
