unit Repository.Produto;

{ Repositorio de PRODUTO com acesso FireDAC }

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Model.Produto,
  Repository.Interfaces,
  Repository.Base,
  Infra.Connection;

type
  // Implementacao de IRepositorioProduto com FireDAC + Firebird
  TRepositorioProduto = class(TRepositorioBase<TProduto>, IRepositorioProduto)
  protected
    function ObterOrdenacao: string; override;
  end;

implementation

{ TRepositorioProduto }

function TRepositorioProduto.ObterOrdenacao: string;
begin
  Result := 'NOME';
end;

end.
