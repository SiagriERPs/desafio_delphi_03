unit uNegociacaoExceptions;

interface

uses
  System.SysUtils;

type
  ENegocioException = class(Exception);

  ECreditoInsuficienteException = class(ENegocioException)
  public
    constructor Create(const AValorNegociacao, ACreditoDisponivel: Currency);
  end;

  ETransicaoStatusInvalidaException = class(ENegocioException)
  public
    constructor Create(const ADescricaoStatusAtual, ADescricaoStatusDestino: string);
  end;

  EValidacaoException = class(ENegocioException);

implementation

constructor ECreditoInsuficienteException.Create(const AValorNegociacao, ACreditoDisponivel: Currency);
begin
  inherited CreateFmt('Crédito insuficiente: o valor da negociação (R$ %.2f) excede o crédito ' +
                      'disponível do produtor com este distribuidor (R$ %.2f).', [AValorNegociacao, ACreditoDisponivel]);
end;

constructor ETransicaoStatusInvalidaException.Create(const ADescricaoStatusAtual, ADescricaoStatusDestino: string);
begin
  inherited CreateFmt('Não é possível mover a negociação de "%s" para "%s".', [ADescricaoStatusAtual, ADescricaoStatusDestino]);
end;

end.
