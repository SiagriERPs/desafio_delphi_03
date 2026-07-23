object frmDesafioAliate: TfrmDesafioAliate
  Left = 0
  Top = 0
  Caption = 'Desafio Aliare'
  ClientHeight = 299
  ClientWidth = 635
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Menu = mmMenuPrincipal
  OldCreateOrder = False
  Position = poDesktopCenter
  PixelsPerInch = 96
  TextHeight = 13
  object pnlMenu: TPanel
    Left = 0
    Top = 0
    Width = 635
    Height = 299
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
  end
  object mmMenuPrincipal: TMainMenu
    Left = 72
    Top = 40
    object mmArquivo: TMenuItem
      Caption = 'Arquivo'
      object mmFechar: TMenuItem
        Caption = 'Fechar'
        OnClick = mmFecharClick
      end
    end
    object mmCadastros: TMenuItem
      Caption = 'Cadastros'
      object mmDistribuidor: TMenuItem
        Caption = 'Distribuidores'
        OnClick = mmDistribuidorClick
      end
      object mmProdutos: TMenuItem
        Caption = 'Produtos'
        OnClick = mmProdutosClick
      end
      object mmProdutores: TMenuItem
        Caption = 'Produtores'
        OnClick = mmProdutoresClick
      end
    end
    object mmNegociacoes: TMenuItem
      Caption = 'Negocia'#231#245'es'
      object mmManutDeNegociacao: TMenuItem
        Caption = 'Contratos'
        OnClick = mmManutDeNegociacaoClick
      end
    end
    object Consultas1: TMenuItem
      Caption = 'Consultas'
      object mmConsultaDeNegociacao: TMenuItem
        Caption = 'Conratos / Negocia'#231#245'es'
        OnClick = mmConsultaDeNegociacaoClick
      end
    end
  end
end
