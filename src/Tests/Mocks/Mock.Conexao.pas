unit Mock.Conexao;

{ Mock de ITransacaoGerenciada para testes (todas as operacoes sao no-op) }

interface

uses
  Infra.Connection;

type
  // Mock de transacao que nao executa nenhuma operacao no banco
  TMockTransacao = class(TInterfacedObject, ITransacaoGerenciada)
    procedure Iniciar;
    procedure Confirmar;
    procedure Reverter;
  end;

implementation

{ TMockTransacao }

procedure TMockTransacao.Iniciar;
begin
end;

procedure TMockTransacao.Confirmar;
begin
end;

procedure TMockTransacao.Reverter;
begin
end;

end.
