// Recebe a classe PluggyConnect do bundle oficial da aplicação.
// Passe somente o accessToken efêmero ao navegador.
export function conectarBanco(PluggyConnect, {accessToken, bancos, sandbox, aoConectar}) {
  const connectorIds = bancos.filter(b => b.isOpenFinance === true &&
      Boolean(b.isSandbox) === sandbox).map(b => b.id);
  if (!accessToken || !connectorIds.length) throw new Error('Sem conector habilitado');
  const widget = new PluggyConnect({
    connectToken: accessToken,
    connectorIds,
    includeSandbox: sandbox,
    onSuccess: ({item}) => aoConectar(item.id)
  });
  widget.init();
  return widget;
}
