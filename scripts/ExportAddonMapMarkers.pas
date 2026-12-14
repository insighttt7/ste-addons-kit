unit ExportAddonMapMarkers;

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

function TryPath(e: IInterface; path: string): string;
var
  el: IInterface;
begin
  Result := '';
  if not Assigned(e) then Exit;
  el := ElementByPath(e, path);
  if Assigned(el) then
    Result := GetEditValue(el);
end;

function RecFlags(e: IInterface): integer;
begin
  Result := GetElementNativeValues(e, 'Record Header\Record Flags');
end;

function Initialize: integer;
begin
  StartDone;
  sl := TStringList.Create;
  info := TStringList.Create;
  sl.Add('FormID;Plugin;MarkerName;CanTravelTo');
  info.Add('FormID;Plugin;EditorID;MarkerName;MarkerType;FNAMHex;CanTravelTo;InitiallyDisabled;Deleted;WinningFile;Overrides');
  Result := 0;
end;

function Process(e: IInterface): integer;
var
  m, w, markerEl: IInterface;
  markerName, markerType, formIdHex, fnamHex, canTravel, initDis, deleted: string;
  fnam, flags: integer;
begin
  Result := 0;
  if Signature(e) <> 'REFR' then Exit;
  m := MasterOrSelf(e);
  w := WinningOverride(m);

  markerEl := ElementByPath(w, 'Map Marker');
  if not Assigned(markerEl) then markerEl := ElementByPath(w, 'XMRK');
  if not Assigned(markerEl) then begin
    markerEl := ElementByPath(m, 'Map Marker');
    if not Assigned(markerEl) then markerEl := ElementByPath(m, 'XMRK');
    if not Assigned(markerEl) then Exit;
  end;
  if not InAddon(m) then Exit;
  if not FirstTime(m) then Exit;

  markerName := TryPath(NameRec(m), 'Map Marker\FULL');
  markerType := TryPath(w, 'Map Marker\TNAM');

  fnam := 0;
  if Assigned(ElementByPath(w, 'Map Marker\FNAM')) then
    fnam := GetElementNativeValues(w, 'Map Marker\FNAM');
  fnamHex := IntToHex(fnam, 2);
  canTravel := '';
  if (fnam and 2) <> 0 then canTravel := '1';

  flags := RecFlags(w);
  initDis := '';
  if (flags and $800) <> 0 then initDis := '1';
  deleted := '';
  if (flags and $20) <> 0 then deleted := '1';

  formIdHex := IntToHex(FormID(m), 8);
  info.Add(formIdHex + ';' + PluginOf(m) + ';' + Clean(EditorID(m)) + ';' +
           Clean(markerName) + ';' + Clean(markerType) + ';' + fnamHex + ';' + canTravel + ';' +
           initDis + ';' + deleted + ';' + PluginOf(w) + ';' + OverridesOf(m));
  if deleted = '' then
    sl.Add(formIdHex + ';' + PluginOf(m) + ';' + Clean(markerName) + ';' + canTravel);
end;

function Finalize: integer;
begin
  SaveCsv(sl, 'map_markers.csv');
  SaveCsv(info, 'map_markers_info.csv');
  sl.Free;
  info.Free;
  done.Free;
  Result := 0;
end;

end.