"""Pix estático local. Não registra cobrança nem consulta o DICT."""
import binascii
import re
from dataclasses import dataclass

from .adapters import brl, ensure

_DOMAIN = r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
_KEY = re.compile(
    r"[0-9]{11}|[A-Z0-9]{12}[0-9]{2}|\+[1-9][0-9]{1,14}|"
    r"[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}|"
    r"[a-z0-9.!#$'*+/=?^_\x60{|}~-]+@" + _DOMAIN + r"(?:\." + _DOMAIN + ")*"
)
_FOLD = str.maketrans({
    ch: base for base, letters in zip("AEIOUCNY", ("ÀÁÂÃÄ", "ÈÉÊË", "ÌÍÎÏ", "ÒÓÔÕÖ", "ÙÚÛÜ", "Ç", "Ñ", "Ý"))
    for ch in letters + letters.lower()
})


def _field(tag, value):
    return f"{tag}{len(value):02}{value}"


def _label(text, limit, error):
    ensure(type(text) is str, error)
    text = text.translate(_FOLD).strip(" ")
    ensure(text.isascii() and re.fullmatch(r"[a-zA-Z0-9 .&'/()-]+", text)
           and len(text) <= limit, error)
    return text.upper()


@dataclass(frozen=True, repr=False)
class PixLocal:
    chave_pix: str
    nome: str
    cidade: str

    def __post_init__(self):
        ensure(type(self.chave_pix) is str and len(self.chave_pix) <= 77
               and _KEY.fullmatch(self.chave_pix), "CHAVE_PIX_INVALIDA")
        object.__setattr__(self, "nome", _label(self.nome, 25, "NOME_PIX_INVALIDO"))
        object.__setattr__(self, "cidade", _label(self.cidade, 15, "CIDADE_PIX_INVALIDA"))

    def copia_cola(self, valor_centavos: int, txid: str) -> str:
        ensure(type(valor_centavos) is int and 1 <= valor_centavos <= 999999999999, "VALOR_PIX_INVALIDO")
        ensure(type(txid) is str and re.fullmatch("[a-zA-Z0-9]{1,25}", txid), "TXID_PIX_INVALIDO")
        payload = (
            "000201" + _field("26", "0014br.gov.bcb.pix" + _field("01", self.chave_pix))
            + "520400005303986" + _field("54", brl(valor_centavos)) + "5802BR"
            + _field("59", self.nome) + _field("60", self.cidade)
            + _field("62", _field("05", txid)) + "6304"
        )
        return payload + f"{binascii.crc_hqx(payload.encode('ascii'), 0xffff):04X}"
