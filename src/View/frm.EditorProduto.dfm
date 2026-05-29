object frmEditorProduto: TfrmEditorProduto
  Left = 0
  Top = 0
  Caption = 'Editor de Produto'
  ClientHeight = 250
  ClientWidth = 450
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
  PixelsPerInch = 96
  TextHeight = 17
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 450
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = 4603421
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 12
      Width = 158
      Height = 23
      Caption = 'Editor de Produto'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -17
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlCentro: TPanel
    Left = 0
    Top = 50
    Width = 450
    Height = 160
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object lblNome: TLabel
      Left = 16
      Top = 20
      Width = 41
      Height = 17
      Caption = 'Nome:'
    end
    object edtNome: TEdit
      Left = 16
      Top = 42
      Width = 410
      Height = 25
      MaxLength = 150
      TabOrder = 0
    end
    object lblPreco: TLabel
      Left = 16
      Top = 75
      Width = 97
      Height = 17
      Caption = 'Preco de Venda:'
    end
    object edtPreco: TEdit
      Left = 16
      Top = 97
      Width = 150
      Height = 25
      MaxLength = 22
      TabOrder = 1
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 210
    Width = 450
    Height = 40
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object btnSalvar: TButton
      Left = 10
      Top = 8
      Width = 110
      Height = 26
      Caption = 'Salvar'
      Default = True
      Hint = 'Salvar (Ctrl+S)'
      ShowHint = True
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 130
      Top = 8
      Width = 110
      Height = 26
      Cancel = True
      Caption = 'Cancelar'
      Hint = 'Cancelar (Esc)'
      ShowHint = True
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
end
