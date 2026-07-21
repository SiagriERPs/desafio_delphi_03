unit uProdutorService;

interface

uses
  System.Generics.Collections, uProdutor, uLimiteCredito, uProdutorRepository,
  uLimiteCreditoRepository;

type
  TProdutorService = class
  private
    FProdutorRepository: IProdutorRepository;
    FLimiteCreditoRepository: ILimiteCreditoRepository;
  public
    constructor Create(AProdutorRepository: IProdutorRepository; ALimiteCreditoRepository: ILimiteCreditoRepository);
    function Salvar(AProdutor: TProdutor; ALimites: TObjectList<TLimiteCredito>): Integer;
    procedure Excluir(ACodProdutor: Integer);
    function BuscarPorCodigo(ACodProdutor: Integer): TProdutor;
    function Listar(const AFiltro: string = ''): TObjectList<TProdutor>;
    function ListarLimites(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
  end;

implementation

uses
  System.SysUtils, uValidadores, uNegociacaoExceptions;

{ TProdutorService }

constructor TProdutorService.Create(AProdutorRepository: IProdutorRepository;
                                    ALimiteCreditoRepository: ILimiteCreditoRepository);
begin
  inherited Create;
  FProdutorRepository := AProdutorRepository;
  FLimiteCreditoRepository := ALimiteCreditoRepository;
end;

function TProdutorService.Salvar(AProdutor: TProdutor; ALimites: TObjectList<TLimiteCredito>): Integer;
begin
  if Trim(AProdutor.Nome) = '' then
    raise EValidacaoException.Create('Informe o nome do produtor.');

  if Trim(AProdutor.CpfCnpj) = '' then
    raise EValidacaoException.Create('Informe o CPF/CNPJ do produtor.');

  if not ValidarCpfCnpj(AProdutor.CpfCnpj) then
    raise EValidacaoException.Create('CPF/CNPJ inválido.');

  if FProdutorRepository.ExisteCpfCnpj(ApenasNumeros(AProdutor.CpfCnpj), AProdutor.CodProdutor) then
    raise EValidacaoException.Create('Já existe um produtor cadastrado com este CPF/CNPJ.');

  AProdutor.CpfCnpj := ApenasNumeros(AProdutor.CpfCnpj);

  if AProdutor.CodProdutor = 0 then
    Result := FProdutorRepository.Inserir(AProdutor)
  else
  begin
    FProdutorRepository.Atualizar(AProdutor);
    Result := AProdutor.CodProdutor;
  end;

  if ALimites <> nil then
    FLimiteCreditoRepository.SalvarLimites(Result, ALimites);
end;

procedure TProdutorService.Excluir(ACodProdutor: Integer);
begin
  FProdutorRepository.Excluir(ACodProdutor);
end;

function TProdutorService.BuscarPorCodigo(ACodProdutor: Integer): TProdutor;
begin
  Result := FProdutorRepository.BuscarPorCodigo(ACodProdutor);
end;

function TProdutorService.Listar(const AFiltro: string): TObjectList<TProdutor>;
begin
  Result := FProdutorRepository.Listar(AFiltro);
end;

function TProdutorService.ListarLimites(ACodProdutor: Integer): TObjectList<TLimiteCredito>;
begin
  Result := FLimiteCreditoRepository.ListarPorProdutor(ACodProdutor);
end;

end.
