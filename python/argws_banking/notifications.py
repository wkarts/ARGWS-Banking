"""Auxiliares para o receptor HTTPS do integrador. Não efetuam a baixa no ERP."""

import hashlib
import hmac
import json
import re
from .adapters import ensure


def pagbank_event(raw: bytes, signature: str, token: str) -> dict:
    """Protocolo SHA-256 do webhook de pedido/cobrança. Preserve os bytes originais."""
    ensure(
        bool(token) and len(raw) <= 1048576 and re.fullmatch("[a-fA-F0-9]{64}", signature or ""),
        "ASSINATURA_INVALIDA",
        401,
    )
    mac = hashlib.sha256(token.encode() + b"-" + raw).hexdigest()
    ensure(hmac.compare_digest(mac, signature.lower()), "ASSINATURA_INVALIDA", 401)
    event = json.loads(raw)
    ensure(isinstance(event, dict) and event.get("id"), "EVENTO_INVALIDO")
    return event


def paid_charge(charge: dict, charge_id: str, reference: str, cents: int, method: str) -> bool:
    """Comparação conservadora para resposta autenticada de GET /charges/{id}."""
    amount = charge.get("amount") or {}
    summary = amount.get("summary") or {}
    return (
        charge.get("id") == charge_id
        and charge.get("reference_id") == reference
        and charge.get("status") == "PAID"
        and (charge.get("payment_method") or {}).get("type") == method
        and amount.get("currency") == "BRL"
        and amount.get("value") == cents
        and summary.get("paid") == cents
        and summary.get("refunded") == 0
        and cents > 0
    )
