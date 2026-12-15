"""Reserva antes da chamada. Uma falha de comunicação nunca libera novo débito."""

import hashlib
import hmac
import json
import sqlite3
import time
from contextlib import contextmanager
from cryptography.fernet import Fernet
from .adapters import Error, ensure, canonical


class Ledger:
    def __init__(self, path, key):
        self.path = path
        self.cipher = Fernet(key)
        self.mac = hashlib.sha256(key + b":body").digest()
        with self.db() as db:
            db.execute("""CREATE TABLE IF NOT EXISTS ledger(
                profile TEXT, idem TEXT, digest TEXT, created INTEGER, state TEXT,
                answer BLOB, PRIMARY KEY(profile,idem))""")

    @contextmanager
    def db(self):
        db = sqlite3.connect(self.path, timeout=10)
        try:
            with db:
                yield db
        finally:
            db.close()

    def execute(self, profile, key, op, data, fn):
        dig = hmac.new(self.mac, canonical([profile, key, op, data]), "sha256").hexdigest()
        token = hashlib.sha256(key.encode()).hexdigest()
        now = int(time.time())
        with self.db() as db:
            db.execute("BEGIN IMMEDIATE")
            db.execute(
                "UPDATE ledger SET answer=NULL WHERE created<? AND answer IS NOT NULL", (now - 86400,)
            )
            row = db.execute(
                "SELECT digest,state,answer FROM ledger WHERE profile=? AND idem=?", (profile, token)
            ).fetchone()
            if row:
                ensure(hmac.compare_digest(row[0], dig), "CHAVE_REUTILIZADA", 409)
                ensure(row[1] == "OK", "RECONCILIAR_ANTES_DE_REPETIR", 409)
                ensure(row[2] is not None, "RESULTADO_EXPIRADO_CONSULTE_PROVEDOR", 409)
                rec = json.loads(self.cipher.decrypt(row[2]))
                ensure(rec[0] == dig, "REGISTRO_INVALIDO", 500)
                return dict(rec[1], repetida=True)
            db.execute(
                "INSERT INTO ledger VALUES(?,?,?,?,'RESERVADO',NULL)", (profile, token, dig, now)
            )
        answer = fn()
        buf = self.cipher.encrypt(canonical([dig, answer]))
        with self.db() as db:
            db.execute(
                "UPDATE ledger SET state='OK',answer=? WHERE profile=? AND idem=?",
                (buf, profile, token),
            )
        return answer
