object FrmBaseCadastro: TFrmBaseCadastro
  Left = 0
  Top = 0
  Caption = 'Cadastro Base'
  ClientHeight = 520
  ClientWidth = 780
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  TextHeight = 15
  object PnlTop: TPanel
    Left = 0
    Top = 0
    Width = 780
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 778
    object LblTitulo: TLabel
      Left = 20
      Top = 15
      Width = 124
      Height = 25
      Caption = 'Cadastro Base'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object PnlBotoes: TPanel
    Left = 0
    Top = 465
    Width = 780
    Height = 55
    Align = alBottom
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 1
    ExplicitTop = 457
    ExplicitWidth = 778
    DesignSize = (
      780
      55)
    object BtnNovo: TBitBtn
      Left = 15
      Top = 10
      Width = 90
      Height = 35
      Caption = '&Novo'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnNovoClick
    end
    object BtnEditar: TBitBtn
      Left = 115
      Top = 10
      Width = 90
      Height = 35
      Caption = '&Editar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = BtnEditarClick
    end
    object BtnGravar: TBitBtn
      Left = 215
      Top = 10
      Width = 90
      Height = 35
      Caption = '&Gravar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = BtnGravarClick
    end
    object BtnCancelar: TBitBtn
      Left = 315
      Top = 10
      Width = 90
      Height = 35
      Caption = '&Cancelar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = BtnCancelarClick
    end
    object BtnExcluir: TBitBtn
      Left = 415
      Top = 10
      Width = 90
      Height = 35
      Caption = 'E&xcluir'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = BtnExcluirClick
    end
    object BtnFechar: TBitBtn
      Left = 673
      Top = 10
      Width = 90
      Height = 35
      Anchors = [akTop, akRight]
      Caption = '&Fechar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 5
      OnClick = BtnFecharClick
      ExplicitLeft = 671
    end
  end
  object PageControlPrincipal: TPageControl
    Left = 0
    Top = 55
    Width = 780
    Height = 410
    ActivePage = TabConsulta
    Align = alClient
    TabOrder = 2
    ExplicitWidth = 778
    ExplicitHeight = 402
    object TabConsulta: TTabSheet
      Caption = 'Consulta'
      object PnlFiltro: TPanel
        Left = 0
        Top = 0
        Width = 772
        Height = 50
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitWidth = 770
        object LblPesquisa: TLabel
          Left = 15
          Top = 16
          Width = 53
          Height = 15
          Caption = 'Pesquisar:'
        end
        object EdtPesquisa: TEdit
          Left = 75
          Top = 12
          Width = 350
          Height = 23
          TabOrder = 0
        end
        object BtnPesquisar: TBitBtn
          Left = 435
          Top = 10
          Width = 100
          Height = 27
          Caption = 'Pesquisar'
          TabOrder = 1
          OnClick = BtnPesquisarClick
        end
      end
      object DBGridConsulta: TDBGrid
        Left = 0
        Top = 50
        Width = 772
        Height = 330
        Align = alClient
        DataSource = DataSourceConsulta
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
        ReadOnly = True
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDblClick = DBGridConsultaDblClick
      end
    end
    object TabDados: TTabSheet
      Caption = 'Dados'
      ImageIndex = 1
    end
  end
  object DataSourceConsulta: TDataSource
    DataSet = MemTableConsulta
    Left = 448
    Top = 224
  end
  object MemTableConsulta: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 560
    Top = 224
  end
end
