object frmProdutoEdicao: TfrmProdutoEdicao
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Produto'
  ClientHeight = 176
  ClientWidth = 500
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
  object lblNome: TLabel
    Left = 16
    Top = 16
    Width = 33
    Height = 15
    Caption = 'Nome'
  end
  object lblPrecoVenda: TLabel
    Left = 16
    Top = 62
    Width = 81
    Height = 15
    Caption = 'Pre'#231'o de Venda'
  end
  object edtNome: TEdit
    Left = 16
    Top = 34
    Width = 468
    Height = 23
    TabOrder = 0
  end
  object edtPrecoVenda: TEdit
    Left = 16
    Top = 80
    Width = 160
    Height = 23
    MaxLength = 20
    TabOrder = 1
    OnChange = edtPrecoVendaChange
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 126
    Width = 500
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
