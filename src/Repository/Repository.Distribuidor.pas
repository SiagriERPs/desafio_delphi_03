unit Repository.Distribuidor;

{ Repositorio de DISTRIBUIDOR com acesso FireDAC }

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Model.Distribuidor,
  Repository.Interfaces,
  Repository.Base,
  Infra.Connection;

type
  // Implementacao de IRepositorioDistribuidor com FireDAC + Firebird
  TRepositorioDistribuidor = class(TRepositorioBase<TDistribuidor>, IRepositorioDistribuidor)
  protected
    function ObterOrdenacao: string; override;
  public
    function BuscarPorCnpj(const ACnpj: string): TDistribuidor;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Stan.Param,
  uGeradorConsulta;

{ TRepositorioDistribuidor }

function TRepositorioDistribuidor.ObterOrdenacao: string;
begin
  Result := 'NOME';
end;

function TRepositorioDistribuidor.BuscarPorCnpj(const ACnpj: string): TDistribuidor;
begin
  Result := TRepositorioORM<TDistribuidor>.Consulta
    .Where('CNPJ = :CNPJ')
    .Param('CNPJ', ACnpj)
    .ToOne;
end;

end.
