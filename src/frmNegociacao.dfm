object frmNegociacao: TfrmNegociacao
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Manuten'#231#227'o de Negocia'#231#227'o'
  ClientHeight = 560
  ClientWidth = 800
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
    Width = 800
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    Color = 1668818
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 14
      Width = 195
      Height = 21
      Caption = 'Manuten'#231#227'o de Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlCabecalho: TPanel
    Left = 0
    Top = 48
    Width = 800
    Height = 140
    Align = alTop
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 1
    object lblCodigo: TLabel
      Left = 16
      Top = 12
      Width = 41
      Height = 15
      Caption = 'C'#243'digo:'
    end
    object edtCodigo: TEdit
      Left = 16
      Top = 32
      Width = 80
      Height = 23
      ReadOnly = True
      TabOrder = 0
    end
    object lblProdutor: TLabel
      Left = 112
      Top = 12
      Width = 50
      Height = 15
      Caption = 'Produtor:'
    end
    object cmbProdutor: TComboBox
      Left = 112
      Top = 32
      Width = 280
      Height = 23
      Style = csDropDownList
      TabOrder = 1
    end
    object lblDistribuidor: TLabel
      Left = 408
      Top = 12
      Width = 72
      Height = 15
      Caption = 'Distribuidor:'
    end
    object cmbDistribuidor: TComboBox
      Left = 408
      Top = 32
      Width = 280
      Height = 23
      Style = csDropDownList
      TabOrder = 2
    end
    object lblDataCadastro: TLabel
      Left = 16
      Top = 68
      Width = 95
      Height = 15
      Caption = 'Data de cadastro:'
    end
    object edtDataCadastro: TEdit
      Left = 16
      Top = 88
      Width = 120
      Height = 23
      ReadOnly = True
      TabOrder = 3
    end
    object lblStatus: TLabel
      Left = 152
      Top = 68
      Width = 38
      Height = 15
      Caption = 'Status:'
    end
    object edtStatus: TEdit
      Left = 152
      Top = 88
      Width = 140
      Height = 23
      ReadOnly = True
      TabOrder = 4
      Text = 'Pendente'
    end
    object lblTotal: TLabel
      Left = 560
      Top = 68
      Width = 78
      Height = 15
      Caption = 'Valor total (R$):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtTotal: TEdit
      Left = 560
      Top = 88
      Width = 128
      Height = 23
      Alignment = taRightJustify
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1668818
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ReadOnly = True
      TabOrder = 5
      Text = '0,00'
    end
  end
  object gbItens: TGroupBox
    Left = 8
    Top = 196
    Width = 784
    Height = 300
    Caption = ' Itens da negocia'#231#227'o '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1668818
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object lblProdutoItem: TLabel
      Left = 16
      Top = 24
      Width = 47
      Height = 15
      Caption = 'Produto:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object cmbProduto: TComboBox
      Left = 16
      Top = 44
      Width = 280
      Height = 23
      Style = csDropDownList
      TabOrder = 0
      OnChange = cmbProdutoChange
    end
    object lblQuantidade: TLabel
      Left = 312
      Top = 24
      Width = 65
      Height = 15
      Caption = 'Quantidade:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object edtQuantidade: TEdit
      Left = 312
      Top = 44
      Width = 80
      Height = 23
      Alignment = taRightJustify
      TabOrder = 1
      Text = '1'
      OnChange = edtQuantidadeChange
    end
    object lblPrecoUnitario: TLabel
      Left = 408
      Top = 24
      Width = 99
      Height = 15
      Caption = 'Pre'#231'o unit'#225'rio (R$):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object edtPrecoUnitario: TEdit
      Left = 408
      Top = 44
      Width = 100
      Height = 23
      Alignment = taRightJustify
      TabOrder = 2
      Text = '0,00'
      OnChange = edtPrecoUnitarioChange
    end
    object lblSubtotal: TLabel
      Left = 520
      Top = 24
      Width = 72
      Height = 15
      Caption = 'Subtotal (R$):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object edtSubtotal: TEdit
      Left = 520
      Top = 44
      Width = 100
      Height = 23
      Alignment = taRightJustify
      ReadOnly = True
      TabOrder = 3
      Text = '0,00'
    end
    object btnIncluirItem: TButton
      Left = 632
      Top = 42
      Width = 72
      Height = 27
      Caption = 'Incluir'
      OnClick = btnIncluirItemClick
      TabOrder = 4
    end
    object btnRemoverItem: TButton
      Left = 712
      Top = 42
      Width = 72
      Height = 27
      Caption = 'Remover'
      OnClick = btnRemoverItemClick
      TabOrder = 5
    end
    object grdItens: TStringGrid
      Left = 16
      Top = 80
      Width = 752
      Height = 200
      ColCount = 6
      DefaultRowHeight = 22
      FixedCols = 0
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
      TabOrder = 6
      ColWidths = (
        240
        60
        100
        100
        0
        0)
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 512
    Width = 800
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    Color = 16120316
    ParentBackground = False
    TabOrder = 3
    object btnNovo: TButton
      Left = 400
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Novo'
      OnClick = btnNovoClick
      TabOrder = 0
    end
    object btnSalvar: TButton
      Left = 496
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Salvar'
      OnClick = btnSalvarClick
      TabOrder = 1
    end
    object btnCancelar: TButton
      Left = 592
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Cancelar'
      OnClick = btnCancelarClick
      TabOrder = 2
    end
    object btnFechar: TButton
      Left = 688
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Fechar'
      OnClick = btnFecharClick
      TabOrder = 3
    end
  end
end
