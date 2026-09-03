object FrmPrincipal: TFrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Aliare - Controle de Negociac'#245'es no Agroneg'#243'cio'
  ClientHeight = 550
  ClientWidth = 850
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenuPrincipal
  Position = poScreenCenter
  WindowState = wsMaximized
  TextHeight = 15
  object PnlTopBanner: TPanel
    Left = 0
    Top = 0
    Width = 850
    Height = 80
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 848
    object LblTituloApp: TLabel
      Left = 30
      Top = 15
      Width = 377
      Height = 28
      Caption = 'Controle de Negociacoes - Agroneg'#243'cio'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -20
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblSubtituloApp: TLabel
      Left = 30
      Top = 46
      Width = 374
      Height = 15
      Caption = 
        'Gestao integrada de compras antecipadas, insumos e limites de cr' +
        'edito'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 14408667
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object StatusBarPrincipal: TStatusBar
    Left = 0
    Top = 525
    Width = 850
    Height = 25
    Panels = <
      item
        Width = 250
      end
      item
        Width = 250
      end
      item
        Width = 150
      end>
    ExplicitTop = 517
    ExplicitWidth = 848
  end
  object PnlAtalhos: TPanel
    Left = 0
    Top = 80
    Width = 850
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = 15132390
    ParentBackground = False
    TabOrder = 2
    ExplicitWidth = 848
    object BtnAtalhoNovaNegociacao: TBitBtn
      Left = 20
      Top = 12
      Width = 140
      Height = 40
      Caption = '+ Nova Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = MenuNovaNegociacaoClick
    end
    object BtnAtalhoConsultar: TBitBtn
      Left = 170
      Top = 12
      Width = 140
      Height = 40
      Caption = 'Consultas / Relat'#243'rio'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = MenuConsultaNegociacoesClick
    end
    object BtnAtalhoStatus: TBitBtn
      Left = 320
      Top = 12
      Width = 130
      Height = 40
      Caption = 'Alterar Status'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = MenuStatusNegociacaoClick
    end
    object BtnAtalhoProdutores: TBitBtn
      Left = 460
      Top = 12
      Width = 110
      Height = 40
      Caption = 'Produtores'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      OnClick = MenuProdutoresClick
    end
    object BtnAtalhoDistribuidores: TBitBtn
      Left = 580
      Top = 12
      Width = 120
      Height = 40
      Caption = 'Distribuidores'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      OnClick = MenuDistribuidoresClick
    end
    object BtnAtalhoProdutos: TBitBtn
      Left = 710
      Top = 12
      Width = 100
      Height = 40
      Caption = 'Produtos'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnClick = MenuProdutosClick
    end
  end
  object PnlCardInfo: TPanel
    Left = 30
    Top = 170
    Width = 600
    Height = 160
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 3
    object LblInfoTitulo: TLabel
      Left = 25
      Top = 20
      Width = 275
      Height = 20
      Caption = 'Bem-vindo ao Controle de Negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblInfoTexto: TLabel
      Left = 25
      Top = 50
      Width = 530
      Height = 85
      AutoSize = False
      Caption = 'Utilize os atalhos acima ou o menu superior.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowFrame
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
  end
  object MainMenuPrincipal: TMainMenu
    Left = 400
    Top = 240
    object MenuCadastros: TMenuItem
      Caption = '&Cadastros'
      object MenuProdutores: TMenuItem
        Caption = '&Produtores'
        OnClick = MenuProdutoresClick
      end
      object MenuDistribuidores: TMenuItem
        Caption = '&Distribuidores'
        OnClick = MenuDistribuidoresClick
      end
      object MenuProdutos: TMenuItem
        Caption = 'P&rodutos'
        OnClick = MenuProdutosClick
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object MenuSair: TMenuItem
        Caption = '&Sair'
        OnClick = MenuSairClick
      end
    end
    object MenuNegociacoes: TMenuItem
      Caption = '&Negocia'#231#245'es'
      object MenuNovaNegociacao: TMenuItem
        Caption = '&Lan'#231'amento / Manuten'#231#227'o'
        OnClick = MenuNovaNegociacaoClick
      end
      object MenuStatusNegociacao: TMenuItem
        Caption = '&Altera'#231#227'o de Status (por c'#243'digo)'
        OnClick = MenuStatusNegociacaoClick
      end
      object MenuConsultaNegociacoes: TMenuItem
        Caption = '&Consultas e Relat'#243'rios'
        OnClick = MenuConsultaNegociacoesClick
      end
    end
    object MenuSobre: TMenuItem
      Caption = 'So&bre'
      OnClick = MenuSobreClick
    end
  end
end
