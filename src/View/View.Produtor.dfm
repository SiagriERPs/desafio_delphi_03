inherited FrmProdutor: TFrmProdutor
  Caption = 'Cadastro de Produtores'
  ClientHeight = 560
  ClientWidth = 820
  StyleElements = [seFont, seClient, seBorder]
  ExplicitWidth = 836
  ExplicitHeight = 599
  TextHeight = 15
  inherited PnlTop: TPanel
    Width = 820
    StyleElements = [seFont, seClient, seBorder]
    ExplicitWidth = 818
    inherited LblTitulo: TLabel
      Width = 212
      Caption = 'Cadastro de Produtores'
      StyleElements = [seFont, seClient, seBorder]
      ExplicitWidth = 212
    end
  end
  inherited PnlBotoes: TPanel
    Top = 505
    Width = 820
    StyleElements = [seFont, seClient, seBorder]
    ExplicitTop = 497
    ExplicitWidth = 818
    inherited BtnFechar: TBitBtn
      Left = 711
      ExplicitLeft = 709
    end
  end
  inherited PageControlPrincipal: TPageControl
    Width = 820
    Height = 450
    ExplicitWidth = 818
    ExplicitHeight = 442
    inherited TabConsulta: TTabSheet
      ExplicitWidth = 812
      ExplicitHeight = 420
      inherited PnlFiltro: TPanel
        Width = 812
        StyleElements = [seFont, seClient, seBorder]
        ExplicitWidth = 810
        inherited LblPesquisa: TLabel
          StyleElements = [seFont, seClient, seBorder]
        end
        inherited EdtPesquisa: TEdit
          StyleElements = [seFont, seClient, seBorder]
        end
      end
      inherited DBGridConsulta: TDBGrid
        Width = 812
        Height = 370
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'C'#243'digo'
            Width = 60
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'NOME'
            Title.Caption = 'Nome do Produtor'
            Width = 350
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'CPF_CNPJ'
            Title.Caption = 'CPF / CNPJ'
            Width = 160
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DATA_CADASTRO'
            Title.Caption = 'Data Cadastro'
            Width = 130
            Visible = True
          end>
      end
    end
    inherited TabDados: TTabSheet
      ExplicitWidth = 812
      ExplicitHeight = 420
      object LblId: TLabel
        Left = 20
        Top = 15
        Width = 42
        Height = 15
        Caption = 'C'#243'digo:'
      end
      object LblNome: TLabel
        Left = 120
        Top = 15
        Width = 103
        Height = 15
        Caption = 'Nome do Produtor:'
      end
      object LblCpfCnpj: TLabel
        Left = 570
        Top = 15
        Width = 62
        Height = 15
        Caption = 'CPF / CNPJ:'
      end
      object EdtId: TEdit
        Left = 20
        Top = 35
        Width = 80
        Height = 23
        Color = clBtnFace
        Enabled = False
        TabOrder = 0
      end
      object EdtNome: TEdit
        Left = 120
        Top = 35
        Width = 430
        Height = 23
        TabOrder = 1
      end
      object EdtCpfCnpj: TEdit
        Left = 570
        Top = 35
        Width = 220
        Height = 23
        TabOrder = 2
      end
      object GrpLimites: TGroupBox
        Left = 20
        Top = 80
        Width = 770
        Height = 320
        Caption = ' Limites de Cr'#233'dito por Distribuidor '
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 3
        object PnlAcoesLimites: TPanel
          Left = 2
          Top = 17
          Width = 766
          Height = 60
          Align = alTop
          BevelOuter = bvNone
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 0
          object LblDistribuidor: TLabel
            Left = 15
            Top = 6
            Width = 65
            Height = 15
            Caption = 'Distribuidor:'
          end
          object LblLimiteValor: TLabel
            Left = 380
            Top = 6
            Width = 118
            Height = 15
            Caption = 'Limite de Cr'#233'dito (R$):'
          end
          object CmbDistribuidor: TComboBox
            Left = 15
            Top = 26
            Width = 350
            Height = 23
            Style = csDropDownList
            TabOrder = 0
          end
          object EdtLimiteValor: TEdit
            Left = 380
            Top = 26
            Width = 140
            Height = 23
            Alignment = taRightJustify
            TabOrder = 1
            Text = '0,00'
          end
          object BtnAdicionarLimite: TBitBtn
            Left = 535
            Top = 25
            Width = 100
            Height = 25
            Caption = '+ Adicionar'
            TabOrder = 2
            OnClick = BtnAdicionarLimiteClick
          end
          object BtnRemoverLimite: TBitBtn
            Left = 645
            Top = 25
            Width = 100
            Height = 25
            Caption = '- Remover'
            TabOrder = 3
            OnClick = BtnRemoverLimiteClick
          end
        end
        object DBGridLimites: TDBGrid
          Left = 2
          Top = 77
          Width = 766
          Height = 241
          Align = alClient
          DataSource = DataSourceLimites
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = []
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit]
          ParentFont = False
          ReadOnly = True
          TabOrder = 1
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -12
          TitleFont.Name = 'Segoe UI'
          TitleFont.Style = [fsBold]
          Columns = <
            item
              Expanded = False
              FieldName = 'DISTRIBUIDOR_NOME'
              Title.Caption = 'Nome do Distribuidor'
              Width = 450
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'LIMITE_CREDITO'
              Title.Alignment = taRightJustify
              Title.Caption = 'Limite de Cr'#233'dito'
              Width = 200
              Visible = True
            end>
        end
      end
    end
  end
  object MemTableLimites: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 448
    Top = 336
  end
  object DataSourceLimites: TDataSource
    DataSet = MemTableLimites
    Left = 560
    Top = 336
  end
end
