program bomzh;

uses
  Vcl.Forms,
  bh_DataModule in 'bh_DataModule.pas' {MyDataModule: TDataModule},
  bh_gost in 'bh_gost.pas',
  bh_MainForm in 'bh_MainForm.pas' {MainForm},
  bh_ProfileForm in 'bh_ProfileForm.pas' {ProfileForm},
  bh_ProfileManagerForm in 'bh_ProfileManagerForm.pas' {ProfileManagerForm},
  bh_ProxyForm in 'bh_ProxyForm.pas' {ProxyForm},
  bh_ProxyManagerForm in 'bh_ProxyManagerForm.pas' {ProxyManagerForm},
  bh_Types in 'bh_Types.pas',
  Vcl.Themes,
  Vcl.Styles,
  bh_tools in 'bh_tools.pas',
  bh_utils in 'bh_utils.pas',
  bh_AutoMode in 'bh_AutoMode.pas',
  bh_ProxyTools in 'bh_ProxyTools.pas',
  bh_consts in 'bh_consts.pas',
  bh_array in 'bh_array.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;

  TStyleManager.TrySetStyle('Glow');
  Application.CreateForm(TMyDataModule, MyDataModule);
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TProfileManagerForm, ProfileManagerForm);
  Application.CreateForm(TProxyManagerForm, ProxyManagerForm);
  Application.CreateForm(TProfileForm, ProfileForm);
  Application.CreateForm(TProxyForm, ProxyForm);
  Application.Run;
end.
