unit CompositionRoot;

{ Composition Root: ponto unico de composicao de todo o grafo de dependecias.
  Forms nunca instanciam servicos ou repositorios diretamente. }

interface

uses
  Service.Negociacao,
  Service.Produtor,
  Service.Distribuidor,
  Repository.Interfaces;

type
  TCompositionRoot = class
    class function ObterRepositorioNegociacao: IRepositorioNegociacao;
    class function ObterRepositorioProdutor: IRepositorioProdutor;
    class function ObterRepositorioDistribuidor: IRepositorioDistribuidor;
    class function ObterRepositorioProduto: IRepositorioProduto;
    class function ObterServicoNegociacao: IServicoNegociacao;
    class function ObterServicoProdutor: IServicoProdutor;
    class function ObterServicoDistribuidor: IServicoDistribuidor;
  end;

implementation

uses
  Repository.Negociacao,
  Repository.Produtor,
  Repository.Distribuidor,
  Repository.Produto,
  Infra.Connection;

{ TCompositionRoot }

class function TCompositionRoot.ObterRepositorioNegociacao: IRepositorioNegociacao;
begin
  Result := TRepositorioNegociacao.Create;
end;

class function TCompositionRoot.ObterRepositorioProdutor: IRepositorioProdutor;
begin
  Result := TRepositorioProdutor.Create;
end;

class function TCompositionRoot.ObterRepositorioDistribuidor: IRepositorioDistribuidor;
begin
  Result := TRepositorioDistribuidor.Create;
end;

class function TCompositionRoot.ObterRepositorioProduto: IRepositorioProduto;
begin
  Result := TRepositorioProduto.Create;
end;

class function TCompositionRoot.ObterServicoNegociacao: IServicoNegociacao;
var
  LRepNegociacao: IRepositorioNegociacao;
  LRepProdutor: IRepositorioProdutor;
  LServProdutor: IServicoProdutor;
begin
  LRepNegociacao := ObterRepositorioNegociacao;
  LRepProdutor   := ObterRepositorioProdutor;
  LServProdutor  := TServicoProdutor.Create(LRepProdutor, LRepNegociacao,
    TConexaoTransacao.Create);
  Result := TServicoNegociacao.Create(LRepNegociacao, LServProdutor,
    TConexaoTransacao.Create);
end;

class function TCompositionRoot.ObterServicoProdutor: IServicoProdutor;
begin
  Result := TServicoProdutor.Create(ObterRepositorioProdutor,
    ObterRepositorioNegociacao, TConexaoTransacao.Create);
end;

class function TCompositionRoot.ObterServicoDistribuidor: IServicoDistribuidor;
begin
  Result := TServicoDistribuidor.Create(ObterRepositorioDistribuidor);
end;

end.