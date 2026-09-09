unit testes.documentos;

interface

procedure ExecutarTestesDocumentos;

implementation

uses
  System.SysUtils, utils.documentos;

procedure ExecutarTestesDocumentos;
begin
  WriteLn('--- CPF e CNPJ ---');

  if not TDocumentoUtils.ValidarCPF('11144477735') then
    raise Exception.Create('Falha no teste: CPF 11144477735 deveria ser válido!');

  if TDocumentoUtils.ValidarCPF('11111111111') then
    raise Exception.Create('Falha no teste: CPF 11111111111 com todos dígitos iguais deveria ser inválido!');

  if TDocumentoUtils.ValidarCPF('12345678900') then
    raise Exception.Create('Falha no teste: CPF 12345678900 deveria ser inválido!');

  if TDocumentoUtils.ValidarCPF('123') then
    raise Exception.Create('Falha no teste: CPF com tamanho menor deveria ser inválido!');

  if not TDocumentoUtils.ValidarCNPJ('00394460005887') then
    raise Exception.Create('Falha no teste: CNPJ 00394460005887 deveria ser válido!');

  if not TDocumentoUtils.ValidarCNPJ('12ABC34501DE35') then
    raise Exception.Create('Falha no teste: CNPJ alfanumérico deveria ser válido!');

  if not TDocumentoUtils.ValidarCNPJ('12.abc.345/01de-35') then
    raise Exception.Create('Falha no teste: CNPJ alfanumérico formatado deveria ser válido!');

  if TDocumentoUtils.ValidarCNPJ('00000000000000') then
    raise Exception.Create('Falha no teste: CNPJ com todos zeros deveria ser inválido!');

  if TDocumentoUtils.ValidarCNPJ('11222333000100') then
    raise Exception.Create('Falha no teste: CNPJ com DV incorreto deveria ser inválido!');

  if TDocumentoUtils.FormatarCPF('11144477735') <> '111.444.777-35' then
    raise Exception.Create('Falha na formatação do CPF!');

  if TDocumentoUtils.FormatarCNPJ('00394460005887') <> '00.394.460/0058-87' then
    raise Exception.Create('Falha na formatação do CNPJ!');

  if TDocumentoUtils.FormatarCNPJ('12ABC34501DE35') <> '12.ABC.345/01DE-35' then
    raise Exception.Create('Falha na formatação do CNPJ alfanumérico!');

  WriteLn('[OK] CPF e CNPJ');
end;

end.
