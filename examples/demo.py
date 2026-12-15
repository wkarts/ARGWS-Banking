from argws_banking import Banking

with Banking() as bank:
    print(bank.bancos(finalidade="dados")["dados"])
    r = bank.checkout(
        referencia="PED-123",
        descricao="Mensalidade",
        valor_centavos=15990,
        meios=["CREDIT_CARD", "DEBIT_CARD", "BOLETO", "PIX"],
        parcelas=3,
        chave="empresa1-PED-123-checkout",
    )
    print(r["ambiente"], r["resumo"]["url_pagamento"])
    print(len(bank.capacidades()["dados"]["operacoes"]), "operações disponíveis")
