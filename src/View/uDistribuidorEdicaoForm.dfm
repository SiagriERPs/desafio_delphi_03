object frmDistribuidorEdicao: TfrmDistribuidorEdicao
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Distribuidor'
  ClientHeight = 220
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
  object lblCnpj: TLabel
    Left = 16
    Top = 62
    Width = 27
    Height = 15
    Caption = 'CNPJ'
  end
  object edtNome: TEdit
    Left = 16
    Top = 34
    Width = 468
    Height = 23
    TabOrder = 0
  end
  object edtCnpj: TEdit
    Left = 16
    Top = 80
    Width = 200
    Height = 23
    MaxLength = 18
    TabOrder = 1
    OnChange = edtCnpjChange
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 170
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
