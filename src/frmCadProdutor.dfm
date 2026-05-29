object frmCadProdutor: TfrmCadProdutor
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Cadastro de Produtor'
  ClientHeight = 520
  ClientWidth = 720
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
    Width = 720
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 14
      Width = 160
      Height = 21
      Caption = 'Cadastro de Produtor'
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
    Width = 720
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
      Width = 360
      Height = 23
      TabOrder = 1
    end
    object lblCpfCnpj: TLabel
      Left = 488
      Top = 16
      Width = 58
      Height = 15
      Caption = 'CPF/CNPJ:'
    end
    object edtCpfCnpj: TEdit
      Left = 488
      Top = 36
      Width = 200
      Height = 23
      TabOrder = 2
    end
    object lblDadosHint: TLabel
      Left = 16
      Top = 72
      Width = 380
      Height = 15
      Caption = 'Informe o nome e o documento do produtor.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 8421504
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object gbLimites: TGroupBox
    Left = 8
    Top = 176
    Width = 704
    Height = 280
    Caption = ' Limites de cr'#233'dito por distribuidor '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1668818
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object lblDistribuidor: TLabel
      Left = 16
      Top = 28
      Width = 72
      Height = 15
      Caption = 'Distribuidor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cmbDistribuidor: TComboBox
      Left = 16
      Top = 48
      Width = 360
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object lblLimiteCredito: TLabel
      Left = 392
      Top = 28
      Width = 103
      Height = 15
      Caption = 'Limite de cr'#233'dito (R$):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object edtLimiteCredito: TEdit
      Left = 392
      Top = 48
      Width = 120
      Height = 23
      Alignment = taRightJustify
      TabOrder = 1
      Text = '0,00'
    end
    object btnAdicionarLimite: TButton
      Left = 528
      Top = 46
      Width = 90
      Height = 27
      Caption = 'Adicionar'
      OnClick = btnAdicionarLimiteClick
      TabOrder = 2
    end
    object btnRemoverLimite: TButton
      Left = 624
      Top = 46
      Width = 72
      Height = 27
      Caption = 'Remover'
      OnClick = btnRemoverLimiteClick
      TabOrder = 3
    end
    object grdLimites: TStringGrid
      Left = 16
      Top = 84
      Width = 672
      Height = 180
      ColCount = 3
      DefaultRowHeight = 22
      FixedCols = 0
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
      TabOrder = 4
      ColWidths = (
        320
        160
        160)
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 472
    Width = 720
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnNovo: TButton
      Left = 320
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Novo'
      OnClick = btnNovoClick
      TabOrder = 0
    end
    object btnSalvar: TButton
      Left = 416
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Salvar'
      OnClick = btnSalvarClick
      TabOrder = 1
    end
    object btnCancelar: TButton
      Left = 512
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Cancelar'
      OnClick = btnCancelarClick
      TabOrder = 2
    end
    object btnFechar: TButton
      Left = 608
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      OnClick = btnFecharClick
      TabOrder = 3
    end
  end
end
