object BankingDemo: TBankingDemo
  Left = 0
  Top = 0
  Caption = 'Simulador de opera'#231#245'es banc'#225'rias'
  ClientHeight = 582
  ClientWidth = 864
  Color = 16316150
  Constraints.MinHeight = 610
  Constraints.MinWidth = 880
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 4726322
  Font.Height = -14
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 19
  object TopBar: TPanel
    Left = 0
    Top = 0
    Width = 864
    Height = 68
    Align = alTop
    BevelOuter = bvNone
    Color = 6505240
    ParentBackground = False
    TabOrder = 0
    object TitleLabel: TLabel
      Left = 22
      Top = 16
      Caption = 'Simulador banc'#225'rio'
      Font.Color = clWhite
      Font.Height = -24
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object DemoLabel: TLabel
      Left = 490
      Top = 24
      Width = 350
      Height = 21
      Alignment = taRightJustify
      Anchors = [akTop, akRight]
      AutoSize = False
      Caption = 'MODO DEMO    /    Sem movimenta'#231#227'o financeira'
      Font.Color = clWhite
      Font.Height = -14
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
  end
  object ProviderLabel: TLabel
    Left = 22
    Top = 84
    Caption = 'Provedor ou servi'#231'o'
  end
  object ProviderBox: TComboBox
    Left = 22
    Top = 108
    Width = 234
    Height = 27
    Style = csDropDownList
    TabOrder = 1
    OnChange = ProviderChange
  end
  object OpLabel: TLabel
    Left = 272
    Top = 84
    Caption = 'Opera'#231#227'o'
  end
  object OpBox: TComboBox
    Left = 272
    Top = 108
    Width = 268
    Height = 27
    Style = csDropDownList
    DropDownCount = 18
    TabOrder = 2
    OnChange = OpChange
  end
  object KeyLabel: TLabel
    Left = 556
    Top = 84
    Caption = 'Chave de idempot'#234'ncia'
  end
  object KeyBox: TEdit
    Left = 556
    Top = 108
    Width = 286
    Height = 27
    Anchors = [akLeft, akTop, akRight]
    MaxLength = 64
    TabOrder = 3
  end
  object InputLabel: TLabel
    Left = 22
    Top = 156
    Caption = 'Dados da solicita'#231#227'o'
  end
  object OutputLabel: TLabel
    Left = 438
    Top = 156
    Caption = 'Resposta simulada'
  end
  object InputBox: TMemo
    Left = 22
    Top = 182
    Width = 400
    Height = 310
    Anchors = [akLeft, akTop, akBottom]
    Font.Color = 4726322
    Font.Height = -14
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssBoth
    WordWrap = False
    TabOrder = 4
  end
  object OutputBox: TMemo
    Left = 438
    Top = 182
    Width = 404
    Height = 310
    Anchors = [akLeft, akTop, akRight, akBottom]
    Font.Color = 4726322
    Font.Height = -14
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssBoth
    WordWrap = False
    TabOrder = 5
  end
  object RunButton: TButton
    Left = 22
    Top = 506
    Width = 194
    Height = 34
    Anchors = [akLeft, akBottom]
    Caption = 'Executar simula'#231#227'o'
    Default = True
    TabOrder = 6
    OnClick = RunClick
  end
  object ResetButton: TButton
    Left = 228
    Top = 506
    Width = 194
    Height = 34
    Anchors = [akLeft, akBottom]
    Caption = 'Restaurar exemplo'
    TabOrder = 7
    OnClick = OpChange
  end
  object AccountsButton: TButton
    Left = 438
    Top = 506
    Width = 194
    Height = 34
    Anchors = [akLeft, akBottom]
    Caption = 'Gerenciar contas'
    TabOrder = 9
    OnClick = AccountsClick
  end
  object CopyButton: TButton
    Left = 648
    Top = 506
    Width = 194
    Height = 34
    Anchors = [akRight, akBottom]
    Caption = 'Copiar resposta'
    TabOrder = 8
    OnClick = CopyClick
  end
  object Feedback: TLabel
    Left = 22
    Top = 548
    Width = 820
    Height = 23
    Anchors = [akLeft, akRight, akBottom]
    AutoSize = False
    Caption = 'Pronto'
  end
  object Bank: TArgwsBanking
    OnAfterExecute = BankAfter
    OnError = BankError
    Left = 392
    Top = 24
  end
end
