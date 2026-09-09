object FrmPrincipal: TFrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Aliare - Sistema de Controle de Negocia'#231#245'es'
  ClientHeight = 650
  ClientWidth = 1000
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu
  Position = poScreenCenter
  WindowState = wsMaximized
  OnCreate = FormCreate
  TextHeight = 15
  object pnlToolbar: TPanel
    Left = 0
    Top = 0
    Width = 1000
    Height = 44
    Align = alTop
    BevelOuter = bvNone
    Color = clBtnFace
    ParentBackground = False
    TabOrder = 0
    object btnNovaNegociacao: TButton
      Left = 12
      Top = 7
      Width = 140
      Height = 30
      Caption = '+ &Nova Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = menuManutencaoNegociacaoClick
    end
    object btnConsultarNegociacoes: TButton
      Left = 160
      Top = 7
      Width = 150
      Height = 30
      Caption = '&Consultar / Relat'#243'rio'
      TabOrder = 1
      OnClick = menuConsultaNegociacoesClick
    end
    object btnProdutores: TButton
      Left = 318
      Top = 7
      Width = 140
      Height = 30
      Caption = '&Produtores & Limites'
      TabOrder = 2
      OnClick = menuProdutoresClick
    end
    object btnDistribuidores: TButton
      Left = 466
      Top = 7
      Width = 115
      Height = 30
      Caption = '&Distribuidores'
      TabOrder = 3
      OnClick = menuDistribuidoresClick
    end
    object btnProdutos: TButton
      Left = 589
      Top = 7
      Width = 100
      Height = 30
      Caption = 'P&rodutos'
      TabOrder = 4
      OnClick = menuProdutosClick
    end
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 627
    Width = 1000
    Height = 23
    Panels = <
      item
        Text = 'Aliare - Gest'#227'o de Negocia'#231#245'es Agr'#237'colas'
        Width = 350
      end
      item
        Text = 'Banco de Dados: Desconectado'
        Width = 280
      end
      item
        Width = 150
      end>
  end
  object MainMenu: TMainMenu
    Left = 72
    Top = 160
    object menuCadastros: TMenuItem
      Caption = '&Cadastros'
      object menuProdutores: TMenuItem
        Caption = '&Produtores && Limites'
        OnClick = menuProdutoresClick
      end
      object menuDistribuidores: TMenuItem
        Caption = '&Distribuidores'
        OnClick = menuDistribuidoresClick
      end
      object menuProdutos: TMenuItem
        Caption = 'P&rodutos'
        OnClick = menuProdutosClick
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object menuSair: TMenuItem
        Caption = '&Sair'
        OnClick = menuSairClick
      end
    end
    object menuNegociacoes: TMenuItem
      Caption = '&Negocia'#231#245'es'
      object menuManutencaoNegociacao: TMenuItem
        Caption = '&Nova / Manuten'#231#227'o de Negocia'#231#227'o'
        ShortCut = 16462
        OnClick = menuManutencaoNegociacaoClick
      end
      object menuConsultaNegociacoes: TMenuItem
        Caption = '&Consulta e Relat'#243'rio de Negocia'#231#245'es'
        ShortCut = 16454
        OnClick = menuConsultaNegociacoesClick
      end
    end
    object menuAjuda: TMenuItem
      Caption = 'A&juda'
      object menuSobre: TMenuItem
        Caption = '&Sobre o Sistema'
        OnClick = menuSobreClick
      end
    end
  end
  object TimerStatus: TTimer
    Interval = 10000
    OnTimer = TimerStatusTimer
    Left = 144
    Top = 160
  end
end
