object FrmNegociacaoStatus: TFrmNegociacaoStatus
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = 'Manutencao de Status de Negocia'#231#227'o'
  ClientHeight = 440
  ClientWidth = 620
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object PnlTop: TPanel
    Left = 0
    Top = 0
    Width = 620
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    Color = 2168340
    ParentBackground = False
    TabOrder = 0
    ExplicitWidth = 618
    object LblTitulo: TLabel
      Left = 20
      Top = 15
      Width = 307
      Height = 25
      Caption = 'Alteracao de Status de Negocia'#231#227'o'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object PnlBusca: TPanel
    Left = 0
    Top = 55
    Width = 620
    Height = 55
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitWidth = 618
    object LblCodigo: TLabel
      Left = 20
      Top = 18
      Width = 124
      Height = 15
      Caption = 'Codigo da Negocia'#231#227'o:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object EdtCodigo: TEdit
      Left = 175
      Top = 15
      Width = 120
      Height = 23
      TabOrder = 0
      OnKeyPress = EdtCodigoKeyPress
    end
    object BtnBuscar: TBitBtn
      Left = 310
      Top = 13
      Width = 100
      Height = 27
      Caption = 'Buscar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = BtnBuscarClick
    end
  end
  object PnlDados: TGroupBox
    Left = 20
    Top = 120
    Width = 580
    Height = 245
    Caption = ' Detalhes da Negocia'#231#227'o'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 2
    object LblProdutorDesc: TLabel
      Left = 20
      Top = 30
      Width = 50
      Height = 15
      Caption = 'Produtor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblProdutorNome: TLabel
      Left = 110
      Top = 30
      Width = 5
      Height = 15
      Caption = '-'
    end
    object LblDistribuidorDesc: TLabel
      Left = 20
      Top = 60
      Width = 65
      Height = 15
      Caption = 'Distribuidor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDistribuidorNome: TLabel
      Left = 110
      Top = 60
      Width = 5
      Height = 15
      Caption = '-'
    end
    object LblValorDesc: TLabel
      Left = 20
      Top = 90
      Width = 58
      Height = 15
      Caption = 'Valor Total:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblValorTotal: TLabel
      Left = 110
      Top = 88
      Width = 54
      Height = 20
      Caption = 'R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblStatusDesc: TLabel
      Left = 20
      Top = 125
      Width = 66
      Height = 15
      Caption = 'Status Atual:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataCadDesc: TLabel
      Left = 20
      Top = 160
      Width = 77
      Height = 15
      Caption = 'Data Cadastro:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataCad: TLabel
      Left = 110
      Top = 160
      Width = 5
      Height = 15
      Caption = '-'
    end
    object LblDataAprovDesc: TLabel
      Left = 320
      Top = 160
      Width = 87
      Height = 15
      Caption = 'Data Aprovacao:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataAprov: TLabel
      Left = 420
      Top = 160
      Width = 5
      Height = 15
      Caption = '-'
    end
    object LblDataConcDesc: TLabel
      Left = 20
      Top = 195
      Width = 86
      Height = 15
      Caption = 'Data Conclusao:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataConc: TLabel
      Left = 110
      Top = 195
      Width = 5
      Height = 15
      Caption = '-'
    end
    object LblDataCancDesc: TLabel
      Left = 320
      Top = 195
      Width = 107
      Height = 15
      Caption = 'Data Cancelamento:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LblDataCanc: TLabel
      Left = 435
      Top = 195
      Width = 5
      Height = 15
      Caption = '-'
    end
    object PnlStatus: TPanel
      Left = 110
      Top = 120
      Width = 120
      Height = 25
      BevelOuter = bvNone
      Caption = 'NENHUM'
      ParentBackground = False
      TabOrder = 0
    end
  end
  object PnlBotoesAcao: TPanel
    Left = 0
    Top = 380
    Width = 620
    Height = 60
    Align = alBottom
    BevelOuter = bvNone
    Color = 15790320
    ParentBackground = False
    TabOrder = 3
    ExplicitTop = 372
    ExplicitWidth = 618
    object BtnAprovar: TBitBtn
      Left = 20
      Top = 12
      Width = 110
      Height = 35
      Caption = 'Aprovar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 2168340
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnAprovarClick
    end
    object BtnConcluir: TBitBtn
      Left = 145
      Top = 12
      Width = 110
      Height = 35
      Caption = 'Concluir'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 10450962
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = BtnConcluirClick
    end
    object BtnCancelar: TBitBtn
      Left = 270
      Top = 12
      Width = 110
      Height = 35
      Caption = 'Cancelar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3158227
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = BtnCancelarClick
    end
    object BtnFechar: TBitBtn
      Left = 510
      Top = 12
      Width = 90
      Height = 35
      Caption = 'Fechar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = BtnFecharClick
    end
  end
end
