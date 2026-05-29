object frmManutencaoNegociacao: TfrmManutencaoNegociacao
  Left = 0
  Top = 0
  Caption = 'Aprovacao / Cancelamento de Negociacao'
  ClientHeight = 600
  ClientWidth = 760
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 17
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 760
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = 4603421
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 12
      Width = 338
      Height = 23
      Caption = 'Aprovacao / Cancelamento de Negociacao'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -17
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlBusca: TPanel
    Left = 0
    Top = 50
    Width = 760
    Height = 56
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblCodigo: TLabel
      Left = 10
      Top = 8
      Width = 139
      Height = 17
      Caption = 'Codigo da Negociacao:'
    end
    object cbxCodigo: TComboBox
      Left = 10
      Top = 28
      Width = 80
      Height = 25
      Style = csDropDownList
      TabOrder = 0
    end
    object btnBuscar: TButton
      Left = 96
      Top = 28
      Width = 80
      Height = 25
      Hint = 'Buscar negociacao'
      Caption = 'Buscar'
      Default = True
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = btnBuscarClick
    end
  end
  object pnlAcoes: TPanel
    Left = 0
    Top = 560
    Width = 760
    Height = 40
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    DesignSize = (
      760
      40)
    object btnAprovar: TButton
      Left = 10
      Top = 8
      Width = 110
      Height = 26
      Hint = 'Aprovar negociacao'
      Caption = 'Aprovar'
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGreen
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnClick = btnAprovarClick
    end
    object btnConcluir: TButton
      Left = 130
      Top = 8
      Width = 110
      Height = 26
      Hint = 'Concluir negociacao'
      Caption = 'Concluir'
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clNavy
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = btnConcluirClick
    end
    object btnCancelar: TButton
      Left = 250
      Top = 8
      Width = 110
      Height = 26
      Hint = 'Cancelar negociacao'
      Caption = 'Cancelar'
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clRed
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnClick = btnCancelarClick
    end
    object btnFechar: TButton
      Left = 660
      Top = 8
      Width = 90
      Height = 26
      Hint = 'Fechar esta tela (Esc)'
      Anchors = [akTop, akRight]
      Caption = 'Fechar'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 3
      OnClick = btnFecharClick
    end
  end
  object pnlDados: TPanel
    Left = 0
    Top = 106
    Width = 760
    Height = 454
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    DesignSize = (
      760
      454)
    object lblProdutor: TLabel
      Left = 10
      Top = 10
      Width = 55
      Height = 17
      Caption = 'Produtor:'
    end
    object lblDistribuidor: TLabel
      Left = 290
      Top = 10
      Width = 72
      Height = 17
      Caption = 'Distribuidor:'
    end
    object lblStatus: TLabel
      Left = 560
      Top = 10
      Width = 38
      Height = 17
      Caption = 'Status:'
    end
    object lblTotal: TLabel
      Left = 10
      Top = 65
      Width = 31
      Height = 17
      Caption = 'Total:'
    end
    object lblDataCadastro: TLabel
      Left = 180
      Top = 65
      Width = 87
      Height = 17
      Caption = 'Data Cadastro:'
    end
    object lblDataAprovacao: TLabel
      Left = 300
      Top = 65
      Width = 97
      Height = 17
      Caption = 'Data Aprovacao:'
    end
    object lblDataConclusao: TLabel
      Left = 420
      Top = 65
      Width = 94
      Height = 17
      Caption = 'Data Conclusao:'
    end
    object lblDataCancelamento: TLabel
      Left = 540
      Top = 65
      Width = 116
      Height = 17
      Caption = 'Data Cancelamento:'
    end
    object cbxProdutor: TComboBox
      Left = 10
      Top = 30
      Width = 260
      Height = 25
      Style = csDropDownList
      Enabled = False
      TabOrder = 0
    end
    object cbxDistribuidor: TComboBox
      Left = 290
      Top = 30
      Width = 250
      Height = 25
      Style = csDropDownList
      Enabled = False
      TabOrder = 1
    end
    object edtStatus: TEdit
      Left = 560
      Top = 30
      Width = 100
      Height = 25
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ReadOnly = True
      TabOrder = 2
    end
    object edtTotal: TEdit
      Left = 10
      Top = 85
      Width = 150
      Height = 25
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ReadOnly = True
      TabOrder = 3
    end
    object edtDataCadastro: TEdit
      Left = 180
      Top = 85
      Width = 100
      Height = 25
      ReadOnly = True
      TabOrder = 4
    end
    object edtDataAprovacao: TEdit
      Left = 300
      Top = 85
      Width = 100
      Height = 25
      ReadOnly = True
      TabOrder = 5
    end
    object edtDataConclusao: TEdit
      Left = 420
      Top = 85
      Width = 100
      Height = 25
      ReadOnly = True
      TabOrder = 6
    end
    object edtDataCancelamento: TEdit
      Left = 540
      Top = 85
      Width = 100
      Height = 25
      ReadOnly = True
      TabOrder = 7
    end
    object grdItens: TStringGrid
      Left = 10
      Top = 130
      Width = 730
      Height = 310
      Anchors = [akLeft, akTop, akRight, akBottom]
      ColCount = 4
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goColSizing, goRowSelect]
      TabOrder = 8
      ColWidths = (
        260
        100
        120
        120)
    end
  end
end
