unit ExportAddonShouts;

const
  ADDON = '';

var
  sl, info: TStringList;
  done: TStringList;

function Clean(s: string): string;
begin
  Result := StringReplace(s, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := Trim(StringReplace(Result, #9, ' ', [rfReplaceAll]));
  if (Pos(';', Result) > 0) or (Pos('"', Result) > 0) then
    Result := '"' + StringReplace(Result, '"', '""', [rfReplaceAll]) + '"';
end;

function PluginOf(r: IInterface): string;
begin
  Result := GetFileName(GetFile(r));
end;

function LocalOf(r: IInterface): string;
begin
  Result := IntToHex(FormID(r) and $FFFFFF, 6);
end;

function KeyOf(r: IInterface): string;
begin
  Result := PluginOf(r) + ':' + LocalOf(r);
end;

function FullOf(r: IInterface): string;
begin
  Result := Clean(GetEditValue(ElementBySignature(r, 'FULL')));
end;

function NameRec(m: IInterface): IInterface;
var
  i: integer;
begin
  Result := WinningOverride(m);
  if ADDON = '' then Exit;
  if LowerCase(PluginOf(m)) = LowerCase(ADDON) then Result := m;
  for i := 0 to OverrideCount(m) - 1 do
    if LowerCase(PluginOf(OverrideByIndex(m, i))) = LowerCase(ADDON) then Result := OverrideByIndex(m, i);
end;

function OverridesOf(m: IInterface): string;
var
  i: integer;
begin
  Result := '';
  for i := 0 to OverrideCount(m) - 1 do begin
    if Result <> '' then Result := Result + '~';
    Result := Result + PluginOf(OverrideByIndex(m, i));
  end;
end;

function NameOf(m: IInterface): string;
begin
  Result := FullOf(NameRec(m));
end;

function InAddon(m: IInterface): boolean;
var
  i: integer;
begin
  Result := True;
  if ADDON = '' then Exit;
  if LowerCase(PluginOf(m)) = LowerCase(ADDON) then Exit;
  for i := 0 to OverrideCount(m) - 1 do
    if LowerCase(PluginOf(OverrideByIndex(m, i))) = LowerCase(ADDON) then Exit;
  Result := False;
end;

function FirstTime(m: IInterface): boolean;
var
  k: string;
begin
  k := LowerCase(KeyOf(m));
  Result := done.IndexOf(k) < 0;
  if Result then done.Add(k);
end;

function Take(e: IInterface; sig: string): IInterface;
var
  m: IInterface;
begin
  Result := nil;
  if Signature(e) <> sig then Exit;
  m := MasterOrSelf(e);
  if not InAddon(m) then Exit;
  if not FirstTime(m) then Exit;
  Result := m;
end;

procedure StartDone;
begin
  done := TStringList.Create;
  done.Sorted := True;
end;

procedure SaveCsv(lst: TStringList; fname: string);
begin
  lst.SaveToFile(ProgramPath + fname);
  AddMessage(fname + ': ' + IntToStr(lst.Count - 1) + ' rows -> ' + ProgramPath + fname);
end;

function Initialize: integer;
begin
  StartDone;
  sl := TStringList.Create;
  sl.Add('Block;Name;Tags;Plugin;LocalID;EditorID;After');
  info := TStringList.Create;
  info.Add('Plugin;LocalID;EditorID;Name;Overrides');
  Result := 0;
end;

function Process(e: IInterface): integer;
var
  m, w: IInterface;
  wd, tr, nm: string;
begin
  Result := 0;
  m := Take(e, 'WOOP');
  if not Assigned(m) then Exit;
  w := WinningOverride(m);
  wd := Trim(GetEditValue(ElementBySignature(NameRec(m), 'FULL')));
  tr := Trim(GetElementEditValues(w, 'TNAM - Translation'));
  nm := wd;
  if tr <> '' then nm := wd + ' - ' + tr;
  sl.Add(';' + Clean(nm) + ';;' + PluginOf(m) + ';' + LocalOf(m) + ';' + EditorID(m) + ';');
  info.Add(PluginOf(m) + ';' + LocalOf(m) + ';' + EditorID(m) + ';' + NameOf(m) + ';' + OverridesOf(m));
end;

function Finalize: integer;
begin
  SaveCsv(sl, 'shouts_tracker.csv');
  SaveCsv(info, 'shouts_info.csv');
  sl.Free;
  info.Free;
  done.Free;
  Result := 0;
end;

end.