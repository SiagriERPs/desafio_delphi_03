object FrmManutencaoNegociacao: TFrmManutencaoNegociacao
  Left = 0
  Top = 0
  Caption = 'Manuten'#231#227'o de Negocia'#231#245'es'
  ClientHeight = 640
  ClientWidth = 940
  Color = clBtnFace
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
  object pnlRodape: TPanel
    Left = 0
    Top = 595
    Width = 940
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 0
    object btnNovo: TButton
      Left = 16
      Top = 8
      Width = 80
      Height = 30
      Caption = '&Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnSalvar: TButton
      Left = 102
      Top = 8
      Width = 90
      Height = 30
      Caption = '&Gravar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnSalvarClick
    end
    object btnAprovar: TButton
      Left = 198
      Top = 8
      Width = 95
      Height = 30
      Caption = '&Aprovar'
      TabOrder = 2
      OnClick = btnAprovarClick
    end
    object btnConcluir: TButton
      Left = 299
      Top = 8
      Width = 95
      Height = 30
      Caption = '&Concluir'
      TabOrder = 3
      OnClick = btnConcluirClick
    end
    object btnCancelarNegociacao: TButton
      Left = 400
      Top = 8
      Width = 110
      Height = 30
      Caption = 'Ca&ncelar'
      TabOrder = 4
      OnClick = btnCancelarNegociacaoClick
    end
    object btnExcluir: TButton
      Left = 516
      Top = 8
      Width = 85
      Height = 30
      Caption = '&Excluir'
      TabOrder = 5
      OnClick = btnExcluirClick
    end
    object btnFechar: TButton
      Left = 839
      Top = 8
      Width = 85
      Height = 30
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      TabOrder = 6
      OnClick = btnFecharClick
    end
  end
  object pnlTotal: TPanel
    Left = 0
    Top = 550
    Width = 940
    Height = 45
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object lblTotalRotulo: TLabel
      Left = 530
      Top = 12
      Width = 155
      Height = 20
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = 'TOTAL NEGOCIA'#199#195'O:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI Semibold'
      Font.Style = []
      ParentFont = False
    end
    object lblTotalValor: TLabel
      Left = 700
      Top = 8
      Width = 224
      Height = 25
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      Caption = 'R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 16448
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlCabecalho: TPanel
    Left = 0
    Top = 0
    Width = 940
    Height = 150
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    object lblCodigo: TLabel
      Left = 16
      Top = 10
      Width = 114
      Height = 15
      Caption = 'C'#243'digo do Contrato:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblStatusRotulo: TLabel
      Left = 285
      Top = 10
      Width = 36
      Height = 15
      Caption = 'Status:'
    end
    object lblAuditoria: TLabel
      Left = 430
      Top = 32
      Width = 494
      Height = 15
      Anchors = [akLeft, akTop, akRight]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object lblProdutor: TLabel
      Left = 16
      Top = 62
      Width = 84
      Height = 15
      Caption = 'Produtor Rural:'
    end
    object lblDistribuidor: TLabel
      Left = 475
      Top = 62
      Width = 64
      Height = 15
      Caption = 'Distribuidor:'
    end
    object edtCodigo: TEdit
      Left = 16
      Top = 28
      Width = 70
      Height = 23
      TabOrder = 0
      OnKeyPress = edtCodigoKeyPress
    end
    object btnCarregar: TButton
      Left = 92
      Top = 27
      Width = 75
      Height = 25
      Caption = 'Carregar'
      TabOrder = 1
      OnClick = btnCarregarClick
    end
    object btnPesquisar: TButton
      Left = 173
      Top = 27
      Width = 95
      Height = 25
      Caption = '&Pesquisar...'
      TabOrder = 2
      OnClick = btnPesquisarClick
    end
    object pnlStatus: TPanel
      Left = 285
      Top = 28
      Width = 130
      Height = 24
      BevelOuter = bvNone
      Caption = 'Pendente'
      Color = clInfoBk
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI Semibold'
      Font.Style = []
      ParentBackground = False
      ParentFont = False
      TabOrder = 3
    end
    object cbxProdutor: TComboBox
      Left = 16
      Top = 80
      Width = 445
      Height = 23
      Style = csDropDownList
      TabOrder = 3
      OnChange = cbxProdutorChange
    end
    object cbxDistribuidor: TComboBox
      Left = 475
      Top = 80
      Width = 449
      Height = 23
      Style = csDropDownList
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 4
      OnChange = cbxDistribuidorChange
    end
    object pnlCredito: TPanel
      Left = 16
      Top = 112
      Width = 908
      Height = 28
      Anchors = [akLeft, akTop, akRight]
      BevelOuter = bvNone
      Color = 16250871
      ParentBackground = False
      TabOrder = 5
      object lblCreditoTitulo: TLabel
        Left = 8
        Top = 6
        Width = 115
        Height = 15
        Caption = 'Situa'#231#227'o de Cr'#233'dito:'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI Semibold'
        Font.Style = []
        ParentFont = False
      end
      object lblLimiteTotal: TLabel
        Left = 160
        Top = 6
        Width = 81
        Height = 15
        Caption = 'Limite Total: -'
      end
      object lblLimiteComprometido: TLabel
        Left = 390
        Top = 6
        Width = 82
        Height = 15
        Caption = 'Aprovadas: -'
      end
      object lblLimiteDisponivel: TLabel
        Left = 630
        Top = 6
        Width = 80
        Height = 15
        Caption = 'Dispon'#237'vel: -'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI Semibold'
        Font.Style = []
        ParentFont = False
      end
    end
  end
  object grpItens: TGroupBox
    Left = 0
    Top = 150
    Width = 940
    Height = 400
    Align = alClient
    Caption = ' Itens da Negocia'#231#227'o '
    TabOrder = 3
    object pnlAdicionarItem: TPanel
      Left = 2
      Top = 17
      Width = 936
      Height = 55
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblProduto: TLabel
        Left = 12
        Top = 6
        Width = 46
        Height = 15
        Caption = 'Produto:'
      end
      object lblQuantidade: TLabel
        Left = 390
        Top = 6
        Width = 65
        Height = 15
        Caption = 'Quantidade:'
      end
      object lblPreco: TLabel
        Left = 480
        Top = 6
        Width = 78
        Height = 15
        Caption = 'Pre'#231'o Unit'#225'rio:'
      end
      object lblSubtotalItem: TLabel
        Left = 585
        Top = 6
        Width = 47
        Height = 15
        Caption = 'Subtotal:'
      end
      object cbxProduto: TComboBox
        Left = 12
        Top = 24
        Width = 365
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbxProdutoChange
      end
      object edtQuantidade: TEdit
        Left = 390
        Top = 24
        Width = 75
        Height = 23
        TabOrder = 1
        Text = '1'
        OnExit = edtQuantidadeExit
        OnKeyPress = edtQuantidadeKeyPress
      end
      object edtPreco: TEdit
        Left = 480
        Top = 24
        Width = 90
        Height = 23
        TabOrder = 2
        OnExit = edtPrecoExit
        OnKeyPress = edtPrecoKeyPress
      end
      object edtSubtotalItem: TEdit
        Left = 585
        Top = 24
        Width = 110
        Height = 23
        Color = clBtnFace
        ReadOnly = True
        TabOrder = 3
      end
      object btnAdicionarItem: TButton
        Left = 710
        Top = 23
        Width = 95
        Height = 25
        Caption = '+ Inserir Item'
        TabOrder = 4
        OnClick = btnAdicionarItemClick
      end
      object btnRemoverItem: TButton
        Left = 815
        Top = 23
        Width = 95
        Height = 25
        Caption = '- Remover'
        TabOrder = 5
        OnClick = btnRemoverItemClick
      end
    end
    object gridItens: TStringGrid
      Left = 2
      Top = 72
      Width = 936
      Height = 326
      Align = alClient
      ColCount = 5
      ColWidths = (
        90
        340
        100
        130
        130)
      DefaultRowHeight = 22
      FixedCols = 0
      RowCount = 2
      Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
      TabOrder = 1
    end
  end
end
