object frmNegociacaoEdicao: TfrmNegociacaoEdicao
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Negocia'#231#227'o'
  ClientHeight = 650
  ClientWidth = 1000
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
  object pnlDados: TPanel
    Left = 0
    Top = 0
    Width = 1000
    Height = 110
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblProdutor: TLabel
      Left = 16
      Top = 12
      Width = 47
      Height = 15
      Caption = 'Produtor'
    end
    object lblDistribuidor: TLabel
      Left = 386
      Top = 12
      Width = 62
      Height = 15
      Caption = 'Distribuidor'
    end
    object lblValorTotal: TLabel
      Left = 16
      Top = 66
      Width = 55
      Height = 15
      Caption = 'Valor Total'
    end
    object lblStatus: TLabel
      Left = 232
      Top = 66
      Width = 32
      Height = 15
      Caption = 'Status'
    end
    object cbProdutor: TComboBox
      Left = 16
      Top = 32
      Width = 350
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object cbDistribuidor: TComboBox
      Left = 386
      Top = 32
      Width = 350
      Height = 23
      Style = csDropDownList
      TabOrder = 1
    end
    object edtValorTotal: TEdit
      Left = 16
      Top = 86
      Width = 200
      Height = 23
      ReadOnly = True
      TabOrder = 2
    end
    object edtStatus: TEdit
      Left = 232
      Top = 86
      Width = 150
      Height = 23
      ReadOnly = True
      TabOrder = 3
    end
  end
  object pnlItens: TPanel
    Left = 0
    Top = 110
    Width = 1000
    Height = 490
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object lblItens: TLabel
      Left = 0
      Top = 0
      Width = 1000
      Height = 17
      Align = alTop
      Caption = '  Itens da Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      Layout = tlCenter
      ExplicitWidth = 132
    end
    object pnlAddItem: TPanel
      Left = 0
      Top = 17
      Width = 1000
      Height = 46
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblProduto: TLabel
        Left = 16
        Top = 2
        Width = 43
        Height = 15
        Caption = 'Produto'
      end
      object lblQuantidade: TLabel
        Left = 332
        Top = 2
        Width = 62
        Height = 15
        Caption = 'Quantidade'
      end
      object lblPrecoUnitario: TLabel
        Left = 448
        Top = 2
        Width = 75
        Height = 15
        Caption = 'Pre'#231'o Unit'#225'rio'
      end
      object cbProduto: TComboBox
        Left = 16
        Top = 20
        Width = 300
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbProdutoChange
      end
      object edtQuantidade: TEdit
        Left = 332
        Top = 20
        Width = 100
        Height = 23
        TabOrder = 1
      end
      object edtPrecoUnitario: TEdit
        Left = 448
        Top = 20
        Width = 120
        Height = 23
        MaxLength = 20
        TabOrder = 2
        OnChange = edtPrecoUnitarioChange
      end
      object btnAdicionarItem: TButton
        Left = 584
        Top = 18
        Width = 110
        Height = 27
        Caption = 'Adicionar Item'
        TabOrder = 3
        OnClick = btnAdicionarItemClick
      end
      object btnRemoverItem: TButton
        Left = 702
        Top = 18
        Width = 150
        Height = 27
        Caption = 'Remover Selecionado'
        TabOrder = 4
        OnClick = btnRemoverItemClick
      end
    end
    object lvItens: TListView
      Left = 0
      Top = 63
      Width = 1000
      Height = 427
      Align = alClient
      Columns = <
        item
          Caption = 'Produto'
          Width = 320
        end
        item
          Caption = 'Quantidade'
          Width = 120
        end
        item
          Caption = 'Pre'#231'o Unit'#225'rio'
          Width = 140
        end
        item
          Caption = 'Total do Item'
          Width = 140
        end>
      GridLines = True
      Items.ItemData = {050000000000000000}
      ReadOnly = True
      RowSelect = True
      TabOrder = 1
      ViewStyle = vsReport
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 600
    Width = 1000
    Height = 50
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnGravar: TButton
      Left = 16
      Top = 10
      Width = 110
      Height = 30
      Caption = 'Gravar'
      Default = True
      TabOrder = 0
      OnClick = btnGravarClick
    end
    object btnCancelar: TButton
      Left = 134
      Top = 10
      Width = 110
      Height = 30
      Cancel = True
      Caption = 'Cancelar'
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
end
