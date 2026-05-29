object frmEditorProdutor: TfrmEditorProdutor
  Left = 0
  Top = 0
  Caption = 'Editor de Produtor'
  ClientHeight = 420
  ClientWidth = 550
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
    Width = 550
    Height = 50
    Align = alTop
    BevelOuter = bvNone
    Color = 4603421
    ParentBackground = False
    TabOrder = 0
    object lblTitulo: TLabel
      Left = 16
      Top = 12
      Width = 180
      Height = 23
      Caption = 'Editor de Produtor'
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
    Top = 380
    Width = 550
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
  object pnlCentro: TPanel
    Left = 0
    Top = 50
    Width = 550
    Height = 330
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object pgcProdutor: TPageControl
      Left = 8
      Top = 8
      Width = 534
      Height = 314
      ActivePage = tabDados
      TabOrder = 0
      object tabDados: TTabSheet
        Caption = 'Dados do Produtor'
        object lblNome: TLabel
          Left = 10
          Top = 20
          Width = 33
          Height = 17
          Caption = 'Nome:'
        end
        object edtNome: TEdit
          Left = 10
          Top = 42
          Width = 490
          Height = 25
          MaxLength = 150
          TabOrder = 0
        end
        object lblCpfCnpj: TLabel
          Left = 10
          Top = 75
          Width = 60
          Height = 17
          Caption = 'CPF/CNPJ:'
        end
        object edtCpfCnpj: TMaskEdit
          Left = 10
          Top = 97
          Width = 200
          Height = 25
          EditMask = '000.000.000-00;1;_'
          TabOrder = 1
          OnChange = edtCpfCnpjChange
        end
      end
      object tabLimites: TTabSheet
        Caption = 'Limites de Credito'
        object lblListaLimite: TLabel
          Left = 10
          Top = 10
          Width = 150
          Height = 17
          Caption = 'Limites por distribuidor:'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object grdLimite: TStringGrid
          Left = 10
          Top = 34
          Width = 496
          Height = 140
          Anchors = [akLeft, akTop, akRight, akBottom]
          ColCount = 3
          RowCount = 2
          FixedRows = 1
          Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goDrawFocusSelected, goColSizing, goRowSelect]
          ColWidths = (
            0
            200
            120)
          TabOrder = 0
        end
        object pnlBotoesLimite: TPanel
          Left = 10
          Top = 184
          Width = 496
          Height = 100
          BevelOuter = bvNone
          TabOrder = 1
          object lblDistribuidor: TLabel
            Left = 0
            Top = 5
            Width = 76
            Height = 17
            Caption = 'Distribuidor:'
          end
          object cbxDistribuidor: TComboBox
            Left = 0
            Top = 26
            Width = 250
            Height = 25
            Style = csDropDownList
            TabOrder = 0
          end
          object lblLimiteValor: TLabel
            Left = 260
            Top = 5
            Width = 78
            Height = 17
            Caption = 'Limite (R$):'
          end
          object edtLimite: TEdit
            Left = 260
            Top = 26
            Width = 120
            Height = 25
            MaxLength = 22
            TabOrder = 1
          end
          object btnAdicionarLimite: TButton
            Left = 0
            Top = 65
            Width = 140
            Height = 26
            Caption = 'Adicionar Limite'
            Hint = 'Adicionar limite'
            ShowHint = True
            TabOrder = 2
            OnClick = btnAdicionarLimiteClick
          end
          object btnRemoverLimite: TButton
            Left = 150
            Top = 65
            Width = 140
            Height = 26
            Caption = 'Remover Selecionado'
            Hint = 'Remover limite selecionado'
            ShowHint = True
            TabOrder = 3
            OnClick = btnRemoverLimiteClick
          end
        end
      end
    end
  end
end
