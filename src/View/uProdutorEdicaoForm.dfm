object frmProdutorEdicao: TfrmProdutorEdicao
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Produtor'
  ClientHeight = 560
  ClientWidth = 620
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
    Width = 620
    Height = 120
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblNome: TLabel
      Left = 16
      Top = 16
      Width = 33
      Height = 15
      Caption = 'Nome'
    end
    object lblCpfCnpj: TLabel
      Left = 16
      Top = 62
      Width = 53
      Height = 15
      Caption = 'CPF/CNPJ'
    end
    object edtNome: TEdit
      Left = 16
      Top = 34
      Width = 588
      Height = 23
      TabOrder = 0
    end
    object edtCpfCnpj: TEdit
      Left = 16
      Top = 80
      Width = 200
      Height = 23
      MaxLength = 18
      TabOrder = 1
      OnChange = edtCpfCnpjChange
    end
  end
  object pnlLimites: TPanel
    Left = 0
    Top = 120
    Width = 620
    Height = 390
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object lblLimites: TLabel
      Left = 0
      Top = 0
      Width = 620
      Height = 17
      Align = alTop
      Caption = '  Limites de Cr'#233'dito por Distribuidor'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      Layout = tlCenter
      ExplicitWidth = 225
    end
    object pnlAddLimite: TPanel
      Left = 0
      Top = 17
      Width = 620
      Height = 110
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 0
      object lblDistribuidor: TLabel
        Left = 16
        Top = 6
        Width = 62
        Height = 15
        Caption = 'Distribuidor'
      end
      object lblValorLimite: TLabel
        Left = 16
        Top = 54
        Width = 86
        Height = 15
        Caption = 'Valor Limite (R$)'
      end
      object cbDistribuidor: TComboBox
        Left = 16
        Top = 24
        Width = 350
        Height = 23
        Style = csDropDownList
        TabOrder = 0
      end
      object edtValorLimite: TEdit
        Left = 16
        Top = 72
        Width = 160
        Height = 23
        MaxLength = 20
        TabOrder = 1
        OnChange = edtValorLimiteChange
      end
      object btnAdicionarLimite: TButton
        Left = 382
        Top = 22
        Width = 110
        Height = 27
        Caption = 'Adicionar'
        TabOrder = 2
        OnClick = btnAdicionarLimiteClick
      end
      object btnRemoverLimite: TButton
        Left = 382
        Top = 70
        Width = 150
        Height = 27
        Caption = 'Remover Selecionado'
        TabOrder = 3
        OnClick = btnRemoverLimiteClick
      end
    end
    object lvLimites: TListView
      Left = 0
      Top = 127
      Width = 620
      Height = 263
      Align = alClient
      Columns = <
        item
          Caption = 'Distribuidor'
          Width = 350
        end
        item
          Caption = 'Valor Limite'
          Width = 180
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
    Top = 510
    Width = 620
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
