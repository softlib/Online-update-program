unit UUpdate;

interface
  uses windows,messages,sysutils,classes,dialogs, IdHTTP,
  IdBaseComponent;

const
   SYS_KEEP_VERSION = '0.9.9.2';
   SYS_USERAGENT                      = 'Mozilla/4.0 (compatible; MSIE 7.0; Windows NT 6.0)';  //Mozilla/5.0 (Windows NT 6.1) Gecko/20100101 Firefox/9.0.1
   SYS_UPDATE_CHECK_PAGE = 'http://localhost:82/web/update/lastversion.txt?clientversion=' + SYS_KEEP_VERSION;
   SYS_UPDATE_TOKEN     = 'GA_VERSION';
   SYS_UPDATER_EXE_NAME = 'updater.exe';
   RU_SERVER_CONNECTION_ERROR='无法连接服务器！';
   RU_UPDATE_AVAILABLE='当前检测到有可用的更新，是否现在更新?!';
   RU_ERROR_FIND_UPDATER='没有找到更新主程序';
var
   SYS_PATH:string='';

procedure CheckUpdates(OnRun: Integer);

implementation
       uses shellapi;

procedure ExitApp;
begin
   halt(0);
end;


procedure CheckUpdates(OnRun: Integer);
var
  HTTP: tidhttp;
  s, v: string;
begin
  //检查有没有最新版的程序
  s                      := '';
  HTTP                   := tidhttp.Create(nil);
  HTTP.Request.UserAgent := SYS_USERAGENT;
  try
    s := HTTP.Get(SYS_UPDATE_CHECK_PAGE);
  except
     showmessage('get error');
     Exit;
  end;
  v := s;
  Delete(v, 1, pos(SYS_UPDATE_TOKEN, s) + Length(SYS_UPDATE_TOKEN));
  if (Length(s) = 0) and (OnRun = 0) then
    ShowMessage(RU_SERVER_CONNECTION_ERROR)
  else if (pos(SYS_UPDATE_TOKEN, s) = 0) and (OnRun = 0) then
    ShowMessage(RU_SERVER_CONNECTION_ERROR)

  else if (Length(s) > 0) and (v <> SYS_KEEP_VERSION) then   //比较版本号
  begin
    if messagebox(0,pchar(Format(RU_UPDATE_AVAILABLE, [v, SYS_KEEP_VERSION])),'更新提示',MB_YESNO)<>idYES then
    begin
      HTTP.Free;
      Exit;
    end;
    if not FileExists(SYS_PATH + SYS_UPDATER_EXE_NAME) then
    begin
      ShowMessage(RU_ERROR_FIND_UPDATER + SYS_UPDATER_EXE_NAME);
      Exit;
    end;
    // RunMeAsAdmin(GetDesktopWindow, PChar(SYS_PATH + SYS_UPDATER_EXE_NAME), '');
    //启动update.exe 进行更新
    ShellExecute(GetDesktopWindow, 'open', PChar(SYS_PATH+'' + SYS_UPDATER_EXE_NAME), 'STARTUPDATE', nil, SW_SHOW);
    HTTP.Free;
    ExitApp; //关闭应用
  end else if OnRun = 0 then
  begin

   // ShowMessage(RU_UPTODATE_VERSION);
    HTTP.Free;
  end;
end;


initialization

SYS_PATH := ExtractFilePath(ParamStr(0));

end.
