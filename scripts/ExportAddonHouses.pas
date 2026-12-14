unit ExportAddonHouses;

const
  ADDON = '';
  HOUSES = '';

var
  sl, info, keys, nameKeys, nameVals, pend: TStringList;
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
  sl.Add('Kind;House;Plugin;LocalID');
  info := TStringList.Create;
  info.Add('Kind;House;Plugin;LocalID;EditorID;Name;Overrides');
  nameKeys := TStringList.Create;
  nameVals := TStringList.Create;
  pend := TStringList.Create;
  keys := TStringList.Create;
  keys.Text := LowerCase(StringReplace(HOUSES, '~', #13#10, [rfReplaceAll]));
  if keys.Count = 0 then begin
    AddMessage('HOUSES is empty: write a word from the Editor ID or name of each home cell into HOUSES, separated by ~');
    Result := 1;
    Exit;
  end;
  Result := 0;
end;

function MatchKey(s: string): string;
var
  i: integer;
  t: string;
begin
  Result := '';
  t := LowerCase(s);
  for i := 0 to keys.Count - 1 do
    if (keys[i] <> '') and (Pos(keys[i], t) > 0) then begin
      Result := keys[i];
      Exit;
    end;
end;

function Process(e: IInterface): integer;
var
  m, b: IInterface;
  sig, key, kind, bn: string;
begin
  Result := 0;
  sig := Signature(e);

  if sig = 'CELL' then begin
    key := MatchKey(EditorID(e) + ' ' + GetElementEditValues(e, 'FULL'));
    if key = '' then Exit;
    m := Take(e, 'CELL');
    if not Assigned(m) then Exit;
    if nameKeys.IndexOf(key) < 0 then begin
      nameKeys.Add(key);
      nameVals.Add(NameOf(m));
    end;
    pend.Add(key + #9 + 'CELL;' + PluginOf(m) + ';' + LocalOf(m) + #9 + EditorID(m) + ';' + NameOf(m) + ';' + OverridesOf(m));
    Exit;
  end;

  if (sig <> 'REFR') and (sig <> 'ACHR') then Exit;
  key := MatchKey(GetElementEditValues(e, 'Cell'));
  if key = '' then Exit;
  b := BaseRecord(e);
  if not Assigned(b) then Exit;
  kind := '';
  if (sig = 'REFR') and (Signature(b) = 'CONT') then kind := 'CONTAINER';
  if (sig = 'ACHR') and (Pos('mannequin', LowerCase(EditorID(b))) > 0) then kind := 'MANNEQUIN';
  if kind = '' then Exit;
  m := Take(e, sig);
  if not Assigned(m) then Exit;
  b := WinningOverride(MasterOrSelf(b));
  bn := FullOf(b);
  if (bn = '') and (kind = 'MANNEQUIN') then bn := 'Mannequin';
  pend.Add(key + #9 + kind + ';' + PluginOf(m) + ';' + LocalOf(m) + #9 + EditorID(b) + ';' + bn + ';' + OverridesOf(m));
end;

function Finalize: integer;
var
  i, t, n, o: integer;
  k, rest, house, details, row: string;
begin
  for i := 0 to pend.Count - 1 do begin
    t := Pos(#9, pend[i]);
    k := Copy(pend[i], 1, t - 1);
    rest := Copy(pend[i], t + 1, Length(pend[i]));
    o := Pos(#9, rest);
    details := Copy(rest, o + 1, Length(rest));
    rest := Copy(rest, 1, o - 1);
    house := k;
    if nameKeys.IndexOf(k) >= 0 then
      if nameVals[nameKeys.IndexOf(k)] <> '' then house := nameVals[nameKeys.IndexOf(k)];
    n := Pos(';', rest);
    row := Copy(rest, 1, n - 1) + ';' + house + ';' + Copy(rest, n + 1, Length(rest));
    sl.Add(row);
    info.Add(row + ';' + details);
  end;
  SaveCsv(sl, 'collectibles_houses.csv');
  SaveCsv(info, 'houses_info.csv');
  sl.Free;
  info.Free;
  keys.Free;
  nameKeys.Free;
  nameVals.Free;
  pend.Free;
  done.Free;
  Result := 0;
end;

end.