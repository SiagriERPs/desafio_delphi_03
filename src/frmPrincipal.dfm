object frmPrincipal: TfrmPrincipal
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
      Top = 16
      Width = 280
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
      Width = 200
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
    Height = 464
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
    end
    object btnConsulta: TSpeedButton
      Left = 540
      Top = 180
      Width = 200
      Height = 120
      Caption = 'Consultar Negocia'#231#245'es'
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      Layout = blGlyphTop
      ParentFont = False
    end
    object imgListMenu: TImageList
      Left = 16
      Top = 328
      Width = 48
      Height = 48
    end
  end
end
