object frmCadDistribuidor: TfrmCadDistribuidor
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Cadastro de Distribuidor'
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
      Width = 175
      Height = 21
      Caption = 'Cadastro de Distribuidor'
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
    Height = 120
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
      ReadOnly = True
      TabOrder = 0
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
      Width = 420
      Height = 23
      TabOrder = 1
    end
    object lblCnpj: TLabel
      Left = 16
      Top = 72
      Width = 32
      Height = 15
      Caption = 'CNPJ:'
    end
    object edtCnpj: TEdit
      Left = 16
      Top = 92
      Width = 200
      Height = 23
      TabOrder = 2
    end
  end
  object grdDistribuidores: TStringGrid
    Left = 8
    Top = 176
    Width = 544
    Height = 168
    ColCount = 3
    DefaultRowHeight = 22
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    ColWidths = (
      80
      280
      160)
    OnClick = grdDistribuidoresClick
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
      OnClick = btnNovoClick
      TabOrder = 0
    end
    object btnSalvar: TButton
      Left = 256
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Salvar'
      OnClick = btnSalvarClick
      TabOrder = 1
    end
    object btnExcluir: TButton
      Left = 352
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Excluir'
      OnClick = btnExcluirClick
      TabOrder = 2
    end
    object btnFechar: TButton
      Left = 448
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      OnClick = btnFecharClick
      TabOrder = 3
    end
  end
end
