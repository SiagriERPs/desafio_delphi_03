object frmEditorNegociacao: TfrmEditorNegociacao
  Left = 0
  Top = 0
  Caption = 'Editor de Negociacao'
  ClientHeight = 680
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 17
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = 4603421
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 12
      Width = 171
      Height = 23
      Caption = 'Editor de Negociacao'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -17
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 640
    Width = 900
    Height = 40
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object btnSalvar: TButton
      Left = 10
      Top = 8
      Width = 110
      Height = 26
      Hint = 'Salvar (Ctrl+S)'
      Caption = 'Salvar'
      Default = True
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 130
      Top = 8
      Width = 110
      Height = 26
      Hint = 'Cancelar (Esc)'
      Cancel = True
      Caption = 'Cancelar'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
  object pnlDados: TPanel
    Left = 0
    Top = 50
    Width = 900
    Height = 170
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object lblCodigo: TLabel
      Left = 10
      Top = 10
      Width = 46
      Height = 17
      Caption = 'Codigo:'
    end
    object lblProdutor: TLabel
      Left = 10
      Top = 65
      Width = 55
      Height = 17
      Caption = 'Produtor:'
    end
    object lblDistribuidor: TLabel
      Left = 330
      Top = 65
      Width = 72
      Height = 17
      Caption = 'Distribuidor:'
    end
    object lblStatus: TLabel
      Left = 630
      Top = 65
      Width = 38
      Height = 17
      Caption = 'Status:'
    end
    object lblDataCadastro: TLabel
      Left = 750
      Top = 65
      Width = 87
      Height = 17
      Caption = 'Data Cadastro:'
    end
    object lblSaldoCredito: TLabel
      Left = 10
      Top = 120
      Width = 172
      Height = 17
      Caption = 'Saldo de credito disponivel:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtCodigo: TEdit
      Left = 10
      Top = 30
      Width = 80
      Height = 25
      ReadOnly = True
      TabOrder = 0
    end
    object cbxProdutor: TComboBox
      Left = 10
      Top = 85
      Width = 300
      Height = 25
      Style = csDropDownList
      TabOrder = 1
      OnChange = cbxProdutorChange
    end
    object cbxDistribuidor: TComboBox
      Left = 330
      Top = 85
      Width = 280
      Height = 25
      Style = csDropDownList
      TabOrder = 2
      OnChange = cbxDistribuidorChange
    end
    object edtStatus: TEdit
      Left = 630
      Top = 85
      Width = 100
      Height = 25
      ReadOnly = True
      TabOrder = 3
    end
    object edtDataCadastro: TEdit
      Left = 750
      Top = 85
      Width = 120
      Height = 25
      ReadOnly = True
      TabOrder = 4
    end
    object edtSaldoCredito: TEdit
      Left = 160
      Top = 116
      Width = 160
      Height = 25
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      ReadOnly = True
      TabOrder = 5
    end
  end
  object pnlItens: TPanel
    Left = 0
    Top = 220
    Width = 900
    Height = 420
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    DesignSize = (
      900
      420)
    object lblItens: TLabel
      Left = 10
      Top = 10
      Width = 124
      Height = 17
      Caption = 'Itens da Negociacao'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object grdItens: TStringGrid
      Left = 10
      Top = 34
      Width = 876
      Height = 240
      Anchors = [akLeft, akTop, akRight, akBottom]
      ColCount = 6
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goColSizing, goRowSelect]
      TabOrder = 0
      ColWidths = (
        0
        0
        220
        90
        110
        110)
    end
    object pnlAcaoItem: TPanel
      Left = 10
      Top = 284
      Width = 876
      Height = 80
      BevelOuter = bvNone
      TabOrder = 1
      object lblProduto: TLabel
        Left = 0
        Top = 5
        Width = 50
        Height = 17
        Caption = 'Produto:'
      end
      object lblQuantidade: TLabel
        Left = 375
        Top = 5
        Width = 71
        Height = 17
        Caption = 'Quantidade:'
      end
      object lblPrecoUnit: TLabel
        Left = 490
        Top = 5
        Width = 86
        Height = 17
        Caption = 'Preco Unitario:'
      end
      object cbxProduto: TComboBox
        Left = 0
        Top = 26
        Width = 360
        Height = 25
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbxProdutoChange
      end
      object edtQuantidade: TEdit
        Left = 375
        Top = 26
        Width = 100
        Height = 25
        TabOrder = 1
      end
      object edtPrecoUnit: TEdit
        Left = 490
        Top = 26
        Width = 120
        Height = 25
        MaxLength = 22
        TabOrder = 2
      end
      object btnAddItem: TButton
        Left = 630
        Top = 26
        Width = 110
        Height = 25
        Hint = 'Adicionar item (Ins)'
        Caption = '+ Adicionar Item'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 3
        OnClick = btnAddItemClick
      end
      object btnRemItem: TButton
        Left = 750
        Top = 26
        Width = 120
        Height = 25
        Hint = 'Remover item selecionado'
        Caption = '- Remover Item'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 4
        OnClick = btnRemItemClick
      end
    end
    object pnlRodape: TPanel
      Left = 10
      Top = 374
      Width = 876
      Height = 40
      BevelOuter = bvNone
      TabOrder = 2
      object lblTotal: TLabel
        Left = 611
        Top = 10
        Width = 155
        Height = 17
        Caption = 'TOTAL DA NEGOCIACAO:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object edtTotal: TEdit
        Left = 770
        Top = 8
        Width = 100
        Height = 25
        Color = clMoneyGreen
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        ReadOnly = True
        TabOrder = 0
      end
    end
  end
end
