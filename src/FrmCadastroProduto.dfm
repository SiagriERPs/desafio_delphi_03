object FrmCadastroProduto: TFrmCadastroProduto
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Cadastro de Produto'
  ClientHeight = 400
  ClientWidth = 560
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 560
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 14
      Width = 150
      Height = 21
      Caption = 'Cadastro de Produto'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlDados: TPanel
    Left = 0
    Top = 48
    Width = 560
    Height = 100
    Align = alTop
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 1
    object lblCodigo: TLabel
      Left = 16
      Top = 16
      Width = 41
      Height = 15
      Caption = 'C'#243'digo:'
    end
    object edtCodigo: TEdit
      Left = 16
      Top = 36
      Width = 80
      Height = 23
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 0
      Text = ''
    end
    object lblNome: TLabel
      Left = 112
      Top = 16
      Width = 37
      Height = 15
      Caption = 'Nome:'
    end
    object edtNome: TEdit
      Left = 112
      Top = 36
      Width = 300
      Height = 23
      MaxLength = 150
      TabOrder = 1
      Text = ''
    end
    object lblPrecoVenda: TLabel
      Left = 424
      Top = 16
      Width = 95
      Height = 15
      Caption = 'Pre'#231'o de venda (R$):'
    end
    object edtPrecoVenda: TEdit
      Left = 424
      Top = 36
      Width = 120
      Height = 23
      Alignment = taRightJustify
      TabOrder = 2
      Text = '0,00'
    end
  end
  object grdProdutos: TStringGrid
    Left = 8
    Top = 160
    Width = 544
    Height = 184
    ColCount = 3
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine,
      goRangeSelect, goRowSelect]
    TabOrder = 2
    OnClick = grdProdutosClick
    ColWidths = (
      80
      280
      160)
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 352
    Width = 560
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnNovo: TButton
      Left = 160
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnSalvar: TButton
      Left = 256
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Salvar'
      Default = True
      TabOrder = 1
      OnClick = btnSalvarClick
    end
    object btnExcluir: TButton
      Left = 352
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
    end
    object btnFechar: TButton
      Left = 448
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      TabOrder = 3
      OnClick = btnFecharClick
    end
  end
end
  object pnlDados: TPanel
    Left = 0
    Top = 0
    Width = 640
    Height = 136
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object grpDados: TGroupBox
      Left = 8
      Top = 4
      Width = 624
      Height = 124
      Caption = 'Dados do Produto'
      TabOrder = 0
      object lblId: TLabel
        Left = 12
        Top = 22
        Width = 44
        Height = 15
        Caption = 'C'#243'digo:'
      end
      object lblNome: TLabel
        Left = 96
        Top = 22
        Width = 31
        Height = 15
        Caption = 'Nome:'
      end
      object lblPreco: TLabel
        Left = 12
        Top = 72
        Width = 121
        Height = 15
        Caption = 'Pre'#231'o de Venda (R$):'
      end
      object edtId: TEdit
        Left = 12
        Top = 40
        Width = 72
        Height = 23
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 0
        Text = ''
      end
      object edtNome: TEdit
        Left = 96
        Top = 40
        Width = 516
        Height = 23
        MaxLength = 150
        TabOrder = 1
        Text = ''
      end
      object edtPrecoVenda: TEdit
        Left = 12
        Top = 90
        Width = 140
        Height = 23
        TabOrder = 2
        Text = '0,00'
      end
    end
  end
  object sgProdutos: TStringGrid
    Left = 0
    Top = 136
    Width = 640
    Height = 271
    Align = alClient
    ColCount = 3
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine,
      goRangeSelect, goRowSelect]
    TabOrder = 1
    OnClick = sgProdutosClick
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 407
    Width = 640
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnNovo: TButton
      Left = 8
      Top = 9
      Width = 90
      Height = 30
      Caption = 'Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnSalvar: TButton
      Left = 106
      Top = 9
      Width = 90
      Height = 30
      Caption = 'Salvar'
      Default = True
      TabOrder = 1
      OnClick = btnSalvarClick
    end
    object btnExcluir: TButton
      Left = 204
      Top = 9
      Width = 90
      Height = 30
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
    end
    object btnCancelar: TButton
      Left = 302
      Top = 9
      Width = 90
      Height = 30
      Caption = 'Cancelar'
      TabOrder = 3
      OnClick = btnCancelarClick
    end
    object btnFechar: TButton
      Left = 542
      Top = 9
      Width = 90
      Height = 30
      Caption = 'Fechar'
      TabOrder = 4
      OnClick = btnFecharClick
    end
  end
end
