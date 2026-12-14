unit ExportAddonCollectibles;

const
  ADDON = '';

var
  sl, info, refKeys, refVals: TStringList;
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
  info := TStringList.Create;
  info.Add('Signature;FormID;Plugin;LocalID;EditorID;Name;SourceFile;Overrides');
  refKeys := TStringList.Create;
  refVals := TStringList.Create;
  Result := 0;
end;

procedure AddRef(baseKey, refKey: string);
var
  i: integer;
begin
  i := refKeys.IndexOf(baseKey);
  if i < 0 then begin
    refKeys.Add(baseKey);
    refVals.Add(refKey);
  end else
    refVals[i] := refVals[i] + '~' + refKey;
end;

function RefsOf(baseKey: string): string;
var
  i: integer;
begin
  Result := '';
  i := refKeys.IndexOf(baseKey);
  if i >= 0 then Result := refVals[i];
end;

function IsItem(sig: string): boolean;
begin
  Result := (sig = 'ARMO') or (sig = 'MISC') or (sig = 'WEAP');
end;

function Process(e: IInterface): integer;
var
  m, b, current: IInterface;
  sig, rowKey, edid, nm: string;
begin
  Result := 0;
  sig := Signature(e);
  if sig = 'REFR' then begin
    m := MasterOrSelf(e);
    current := NameRec(m);
    if not GetIsPersistent(current) then Exit;
    b := LinksTo(ElementByPath(current, 'NAME'));
    if not Assigned(b) then Exit;
    if not IsItem(Signature(b)) then Exit;
    if not InAddon(m) then Exit;
    if not FirstTime(m) then Exit;
    AddRef(LowerCase(KeyOf(MasterOrSelf(b))), KeyOf(m));
    Exit;
  end;
  if not IsItem(sig) then Exit;
  m := Take(e, sig);
  if not Assigned(m) then Exit;
  current := NameRec(m);
  edid := EditorID(current);
  nm := FullOf(current);
  rowKey := edid;
  if rowKey = '' then rowKey := KeyOf(m);
  sl.Add(LowerCase(KeyOf(m)) + #9 + ';' + nm + ';;ANY;1;' + KeyOf(m) + ';' +
         edid + ';' + rowKey + ';');
  info.Add(sig + ';' + IntToHex(FormID(m), 8) + ';' + PluginOf(m) + ';' + LocalOf(m) + ';' +
           edid + ';' + nm + ';' + PluginOf(current) + ';' + OverridesOf(m));
end;

function Finalize: integer;
var
  outl: TStringList;
  i, t: integer;
  k, row: string;
begin
  outl := TStringList.Create;
  outl.Add('Block;Name;Tags;Mode;Required;BaseKeys;BaseEditorIDs;Key;PersistentRefs;After');
  for i := 0 to sl.Count - 1 do begin
    t := Pos(#9, sl[i]);
    k := Copy(sl[i], 1, t - 1);
    row := Copy(sl[i], t + 1, Length(sl[i]));
    outl.Add(row + RefsOf(k) + ';');
  end;
  SaveCsv(outl, 'collectibles_tracker.csv');
  SaveCsv(info, 'collectibles_info.csv');
  outl.Free;
  info.Free;
  sl.Free;
  refKeys.Free;
  refVals.Free;
  done.Free;
  Result := 0;
end;

end.
