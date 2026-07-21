object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'ControleX - Controle de Negocia'#231#227'o'
  ClientHeight = 650
  ClientWidth = 1000
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIForm
  WindowState = wsMaximized
  TextHeight = 15
  object pnlSidebar: TPanel
    Left = 0
    Top = 0
    Width = 230
    Height = 650
    Align = alLeft
    BevelOuter = bvNone
    Color = 3877150
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 0
      Top = 0
      Width = 230
      Height = 30
      Align = alTop
      Alignment = taCenter
      Caption = 'ControleX'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -21
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      Layout = tlCenter
      ExplicitWidth = 99
    end
    object lblSubtitulo: TLabel
      Left = 0
      Top = 30
      Width = 230
      Height = 15
      Align = alTop
      Alignment = taCenter
      Caption = 'Controle de Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 10526880
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      Layout = tlCenter
      ExplicitWidth = 128
    end
    object btnProdutores: TSpeedButton
      Left = 0
      Top = 45
      Width = 230
      Height = 48
      Align = alTop
      Caption = '  Produtores'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = btnProdutoresClick
      ExplicitTop = 86
    end
    object btnDistribuidores: TSpeedButton
      Left = 0
      Top = 93
      Width = 230
      Height = 48
      Align = alTop
      Caption = '  Distribuidores'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = btnDistribuidoresClick
      ExplicitTop = 134
    end
    object btnProdutos: TSpeedButton
      Left = 0
      Top = 141
      Width = 230
      Height = 48
      Align = alTop
      Caption = '  Produtos'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = btnProdutosClick
      ExplicitTop = 182
    end
    object btnNegociacoes: TSpeedButton
      Left = 0
      Top = 189
      Width = 230
      Height = 48
      Align = alTop
      Caption = '  Negocia'#231#245'es'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = btnNegociacoesClick
      ExplicitTop = 230
    end
    object btnSair: TSpeedButton
      Left = 0
      Top = 602
      Width = 230
      Height = 48
      Align = alBottom
      Caption = '  Sair'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      OnClick = btnSairClick
      ExplicitTop = 583
    end
  end
end
