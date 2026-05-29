object Form1: TForm1
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Sistema de Negocia'#231#245'es'
  ClientHeight = 520
  ClientWidth = 780
  Color = 16120316
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 780
    Height = 56
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 8
      Width = 212
      Height = 25
      Caption = 'Sistema de Negocia'#231#245'es'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblSubtitulo: TLabel
      Left = 16
      Top = 38
      Width = 151
      Height = 15
      Caption = 'Selecione uma op'#231#227'o abaixo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 15724527
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object pnlMenu: TPanel
    Left = 0
    Top = 56
    Width = 780
    Height = 436
    Align = alClient
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 1
    object btnProdutor: TSpeedButton
      Left = 40
      Top = 32
      Width = 200
      Height = 120
      Caption = 'Produtores'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnProdutorClick
    end
    object btnDistribuidor: TSpeedButton
      Left = 290
      Top = 32
      Width = 200
      Height = 120
      Caption = 'Distribuidores'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnDistribuidorClick
    end
    object btnProduto: TSpeedButton
      Left = 540
      Top = 32
      Width = 200
      Height = 120
      Caption = 'Produtos'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnProdutoClick
    end
    object btnNegociacao: TSpeedButton
      Left = 40
      Top = 180
      Width = 200
      Height = 120
      Caption = 'Negocia'#231#227'o'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnNegociacaoClick
    end
    object btnNegociacaoStatus: TSpeedButton
      Left = 290
      Top = 180
      Width = 200
      Height = 120
      Caption = 'Status da Negocia'#231#227'o'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnNegociacaoStatusClick
    end
    object btnConsulta: TSpeedButton
      Left = 540
      Top = 180
      Width = 200
      Height = 120
      Caption = 'Relat'#243'rios'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
      OnClick = btnConsultaClick
    end
  end
  object pnlStatus: TPanel
    Left = 0
    Top = 492
    Width = 780
    Height = 28
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object lblStatus: TLabel
      Left = 8
      Top = 6
      Width = 158
      Height = 15
      Caption = 'Banco de dados: verificando...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object imgListMenu: TImageList
    Height = 48
    Width = 48
    Left = 16
    Top = 328
  end
end
