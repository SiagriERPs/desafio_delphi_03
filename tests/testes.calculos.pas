unit testes.calculos;

interface

procedure ExecutarTestesCalculos;

implementation

uses
  System.SysUtils, model.negociacao, model.negociacaoitem;

procedure ExecutarTestesCalculos;
var
  Negociacao: TNegociacao;
  Item1, Item2: TNegociacaoItem;
begin
  WriteLn('--- Totais da negociacao ---');

  Negociacao := TNegociacao.Create;
  try
    Item1 := TNegociacaoItem.Create;
    Item1.IDProduto := 1;
    Item1.NomeProduto := 'Adubo NPK';
    Item1.Quantidade := 100;
    Item1.PrecoUnitario := 180.00;

    if Item1.ValorTotal <> 18000.00 then
      raise Exception.CreateFmt('Subtotal do item 1 incorreto! Esperado: 18000, Obtido: %f', [Item1.ValorTotal]);

    Negociacao.Itens.Add(Item1);

    Item2 := TNegociacaoItem.Create;
    Item2.IDProduto := 2;
    Item2.NomeProduto := 'Fungicida';
    Item2.Quantidade := 10;
    Item2.PrecoUnitario := 95.00;

    if Item2.ValorTotal <> 950.00 then
      raise Exception.CreateFmt('Subtotal do item 2 incorreto! Esperado: 950, Obtido: %f', [Item2.ValorTotal]);

    Negociacao.Itens.Add(Item2);

    Negociacao.RecalcularTotal;

    if Negociacao.ValorTotal <> 18950.00 then
      raise Exception.CreateFmt('Total da negociação incorreto! Esperado: 18950.00, Obtido: %f', [Negociacao.ValorTotal]);

    Item2.Quantidade := 20;
    Negociacao.RecalcularTotal;

    if Negociacao.ValorTotal <> 19900.00 then
      raise Exception.CreateFmt('Total recalculado incorreto! Esperado: 19900.00, Obtido: %f', [Negociacao.ValorTotal]);

  finally
    Negociacao.Free;
  end;

  WriteLn('[OK] Totais da negociacao');
end;

end.
