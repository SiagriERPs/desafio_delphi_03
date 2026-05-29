object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'Gestao Empresarial - Menu Principal'
  ClientHeight = 620
  ClientWidth = 1000
  Color = 16053492
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  WindowState = wsMaximized
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 17
  object sbStatus: TStatusBar
    Left = 0
    Top = 598
    Width = 1000
    Height = 22
    Panels = <
      item
        Text = ' Usuario: Admin'
        Width = 300
      end
      item
        Width = 50
      end>
    SizeGrip = True
  end
  object pnlSidebar: TPanel
    Left = 0
    Top = 0
    Width = 220
    Height = 598
    Align = alLeft
    BevelOuter = bvNone
    Color = 3877150
    ParentBackground = False
    TabOrder = 0
    object pnlLogo: TPanel
      Left = 0
      Top = 0
      Width = 220
      Height = 56
      Align = alTop
      BevelOuter = bvNone
      Color = 4600358
      ParentBackground = False
      TabOrder = 0
      object lblAppName: TLabel
        Left = 16
        Top = 14
        Width = 188
        Height = 28
        Caption = 'Gestao Empresarial'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWhite
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        Layout = tlCenter
      end
    end
    object pnlMenuItems: TPanel
      Left = 0
      Top = 56
      Width = 220
      Height = 542
      Align = alClient
      BevelOuter = bvNone
      Color = 3877150
      ParentBackground = False
      TabOrder = 1
      object ItemCadastros: TPanel
        Left = 0
        Top = 0
        Width = 220
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        Color = 4600358
        ParentBackground = False
        TabOrder = 0
        OnClick = ItemCadastrosClick
        object lbIconCadastros: TLabel
          Left = 12
          Top = 8
          Width = 24
          Height = 28
          Margins.Left = 12
          Margins.Top = 8
          Margins.Right = 0
          Margins.Bottom = 8
          Align = alLeft
          Alignment = taCenter
          AutoSize = False
          Caption = 'C'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemCadastrosClick
        end
        object lbTextCadastros: TLabel
          Left = 40
          Top = 8
          Width = 160
          Height = 28
          Margins.Left = 4
          Margins.Top = 8
          Margins.Right = 0
          Margins.Bottom = 8
          Align = alClient
          AutoSize = False
          Caption = 'Cadastros'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemCadastrosClick
        end
        object lbArrowCadastros: TLabel
          Left = 200
          Top = 8
          Width = 12
          Height = 28
          Margins.Left = 0
          Margins.Top = 8
          Margins.Right = 18
          Margins.Bottom = 8
          Align = alRight
          Alignment = taCenter
          AutoSize = False
          Caption = #$25BC
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9342605
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemCadastrosClick
        end
      end
      object pnlBodyCadastros: TPanel
        Left = 20
        Top = 44
        Width = 200
        Height = 120
        Margins.Left = 20
        Align = alTop
        AlignWithMargins = True
        BevelOuter = bvNone
        Color = 3877150
        ParentBackground = False
        TabOrder = 1
        object ItemProdutor: TPanel
          Left = 0
          Top = 0
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 0
          OnClick = ItemProdutorClick
          object lbIconProdutor: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'P'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 16155195
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemProdutorClick
          end
          object lbTextProdutor: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Produtores'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemProdutorClick
          end
        end
        object ItemDistribuidor: TPanel
          Left = 0
          Top = 40
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 1
          OnClick = ItemDistribuidorClick
          object lbIconDistribuidor: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'D'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 8501520
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemDistribuidorClick
          end
          object lbTextDistribuidor: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Distribuidores'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemDistribuidorClick
          end
        end
        object ItemProduto: TPanel
          Left = 0
          Top = 80
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 2
          OnClick = ItemProdutoClick
          object lbIconProduto: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'R'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 761589
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemProdutoClick
          end
          object lbTextProduto: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Produtos'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemProdutoClick
          end
        end
      end
      object ItemNegociacoes: TPanel
        Left = 0
        Top = 164
        Width = 220
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        Color = 4600358
        ParentBackground = False
        TabOrder = 2
        OnClick = ItemNegociacoesClick
        object lbIconNegociacoes: TLabel
          Left = 12
          Top = 8
          Width = 24
          Height = 28
          Margins.Left = 12
          Margins.Top = 8
          Margins.Right = 0
          Margins.Bottom = 8
          Align = alLeft
          Alignment = taCenter
          AutoSize = False
          Caption = 'N'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemNegociacoesClick
        end
        object lbTextNegociacoes: TLabel
          Left = 40
          Top = 8
          Width = 160
          Height = 28
          Margins.Left = 4
          Margins.Top = 8
          Margins.Right = 0
          Margins.Bottom = 8
          Align = alClient
          AutoSize = False
          Caption = 'Negociacoes'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemNegociacoesClick
        end
        object lbArrowNegociacoes: TLabel
          Left = 200
          Top = 8
          Width = 12
          Height = 28
          Margins.Left = 0
          Margins.Top = 8
          Margins.Right = 18
          Margins.Bottom = 8
          Align = alRight
          Alignment = taCenter
          AutoSize = False
          Caption = #$25BC
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 9342605
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemNegociacoesClick
        end
      end
      object pnlBodyNegociacoes: TPanel
        Left = 20
        Top = 208
        Width = 200
        Height = 120
        Margins.Left = 20
        Align = alTop
        AlignWithMargins = True
        BevelOuter = bvNone
        Color = 3877150
        ParentBackground = False
        TabOrder = 3
        object ItemNovaNegociacao: TPanel
          Left = 0
          Top = 0
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 0
          OnClick = ItemNovaNegociacaoClick
          object lbIconNovaNegociacao: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'N'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 16145547
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemNovaNegociacaoClick
          end
          object lbTextNovaNegociacao: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Nova Negociacao'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemNovaNegociacaoClick
          end
        end
        object ItemAprovacao: TPanel
          Left = 0
          Top = 40
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 1
          OnClick = ItemAprovacaoClick
          object lbIconAprovacao: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'A'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 4474095
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemAprovacaoClick
          end
          object lbTextAprovacao: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Aprovacao'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemAprovacaoClick
          end
        end
        object ItemConsulta: TPanel
          Left = 0
          Top = 80
          Width = 200
          Height = 40
          Align = alTop
          BevelOuter = bvNone
          Color = 3877150
          Cursor = crHandPoint
          ParentBackground = False
          TabOrder = 2
          OnClick = ItemConsultaClick
          object lbIconConsulta: TLabel
            Left = 8
            Top = 6
            Width = 24
            Height = 28
            Margins.Left = 8
            Margins.Top = 6
            Margins.Right = 0
            Margins.Bottom = 6
            Align = alLeft
            Alignment = taCenter
            AutoSize = False
            Caption = 'Q'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = 10926100
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemConsultaClick
          end
          object lbTextConsulta: TLabel
            Left = 36
            Top = 6
            Width = 156
            Height = 28
            Margins.Left = 4
            Margins.Top = 6
            Margins.Right = 8
            Margins.Bottom = 6
            Align = alClient
            AutoSize = False
            Caption = 'Consulta'
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            ParentFont = False
            Layout = tlCenter
            OnClick = ItemConsultaClick
          end
        end
      end
      object ItemSair: TPanel
        Left = 0
        Top = 502
        Width = 220
        Height = 40
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 0
        Margins.Bottom = 0
        Align = alBottom
        AlignWithMargins = True
        BevelOuter = bvNone
        Color = 3877150
        Cursor = crHandPoint
        ParentBackground = False
        TabOrder = 4
        OnClick = ItemSairClick
        object lbIconSair: TLabel
          Left = 12
          Top = 6
          Width = 24
          Height = 28
          Margins.Left = 12
          Margins.Top = 6
          Margins.Right = 0
          Margins.Bottom = 6
          Align = alLeft
          Alignment = taCenter
          AutoSize = False
          Caption = 'S'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 2500316
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemSairClick
        end
        object lbTextSair: TLabel
          Left = 40
          Top = 6
          Width = 172
          Height = 28
          Margins.Left = 4
          Margins.Top = 6
          Margins.Right = 8
          Margins.Bottom = 6
          Align = alClient
          AutoSize = False
          Caption = 'Sair'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          Layout = tlCenter
          OnClick = ItemSairClick
        end
      end
    end
  end
  object pnlContent: TPanel
    Left = 220
    Top = 0
    Width = 780
    Height = 598
    Align = alClient
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 1
    object GridContent: TGridPanel
      Left = 0
      Top = 0
      Width = 780
      Height = 598
      Align = alClient
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      ColumnCollection = <
        item
          Value = 50.000000000000000000
          SizeStyle = ssPercent
        end
        item
          Value = 500.000000000000000000
          SizeStyle = ssAbsolute
        end
        item
          Value = 50.000000000000000000
          SizeStyle = ssPercent
        end
      >
      ControlCollection = <
        item
          Column = 1
          Row = 1
          Control = pnlCenter
        end
      >
      RowCollection = <
        item
          Value = 50.000000000000000000
          SizeStyle = ssPercent
        end
        item
          Value = 120.000000000000000000
          SizeStyle = ssAbsolute
        end
        item
          Value = 50.000000000000000000
          SizeStyle = ssPercent
        end
      >
      object pnlCenter: TPanel
        Left = 1
        Top = 1
        Width = 498
        Height = 118
        Align = alClient
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 0
        object lblWelcome: TLabel
          AlignWithMargins = True
          Left = 8
          Top = 22
          Width = 482
          Height = 48
          Margins.Left = 8
          Margins.Top = 22
          Margins.Right = 8
          Margins.Bottom = 0
          Align = alTop
          Alignment = taCenter
          AutoSize = False
          Caption = 'Bem-vindo'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 3615007
          Font.Height = -35
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblWelcomeSub: TLabel
          AlignWithMargins = True
          Left = 8
          Top = 74
          Width = 482
          Height = 24
          Margins.Left = 8
          Margins.Top = 4
          Margins.Right = 8
          Margins.Bottom = 0
          Align = alTop
          Alignment = taCenter
          AutoSize = False
          Caption = 'Selecione um modulo no menu lateral'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = 8417899
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
      end
    end
  end

end
