unit ExportAddonLocations;

const
  ADDON = '';

var
  sl, info: TStringList;
  totalCount, refByTotal: integer;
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

function RecName(r: IInterface): string;
begin
  Result := Signature(r) + ':' + GetFileName(GetFile(MasterOrSelf(r))) + ':' +
            IntToHex(FormID(MasterOrSelf(r)) and $FFFFFF, 6);
  if EditorID(r) <> '' then
    Result := Result + ':' + EditorID(r);
end;

function Initialize: integer;
begin
  StartDone;
  sl := TStringList.Create;
  info := TStringList.Create;
  info.Add('FormID;Plugin;EditorID;MarkerName;MarkerType;AlwaysVisible;LinkedLocationEditorID;CellContext;' +
         'FNAMHex;CanTravelTo;InitiallyDisabled;Deleted;EnableParent;EnableParentDisabled;' +
         'EnableParentOpposite;RefByCount;RefBy;Location;WinningFile;Verdict;Overrides');
  sl.Add('Block;SubBlock;Name;Tags;MarkerFormIDs;Key;After');
  totalCount := 0;
  refByTotal := 0;
  Result := 0;
end;

function Process(e: IInterface): integer;
var
  m, w, markerEl, cellEl, cellRec, xlcnEl, locRec, xesp, par, rr: IInterface;
  markerName, markerType, alwaysVisible, linkedEdid, cellCtx, formIdHex: string;
  fnamHex, canTravel, initDis, deleted, parName, parDis, parOpp, refBy, locName, verdict, sig: string;
  fnam, flags, i, n, scriptRefs, xespFlags: integer;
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
  alwaysVisible := '';
  if (fnam and 1) <> 0 then alwaysVisible := '1';
  canTravel := '';
  if (fnam and 2) <> 0 then canTravel := '1';

  flags := RecFlags(w);
  initDis := '';
  if (flags and $800) <> 0 then initDis := '1';
  deleted := '';
  if (flags and $20) <> 0 then deleted := '1';

  parName := ''; parDis := ''; parOpp := '';
  xesp := ElementByPath(w, 'XESP');
  if Assigned(xesp) then begin
    par := LinksTo(ElementByPath(w, 'XESP\Reference'));
    if Assigned(par) then begin
      parName := RecName(par);
      if (RecFlags(WinningOverride(par)) and $800) <> 0 then parDis := '1';
    end else
      parName := TryPath(w, 'XESP\Reference');
    xespFlags := 0;
    if Assigned(ElementByPath(w, 'XESP\Flags')) then
      xespFlags := GetElementNativeValues(w, 'XESP\Flags');
    if (xespFlags and 1) <> 0 then parOpp := '1';
  end;

  refBy := ''; locName := ''; scriptRefs := 0;
  n := ReferencedByCount(m);
  refByTotal := refByTotal + n;
  for i := 0 to n - 1 do begin
    rr := ReferencedByIndex(m, i);
    sig := Signature(rr);
    if sig = 'LCTN' then begin
      if EditorID(rr) <> '' then begin
        if locName <> '' then locName := locName + '~';
        locName := locName + EditorID(rr);
      end;
    end else if (sig <> 'CELL') and (sig <> 'WRLD') then
      scriptRefs := scriptRefs + 1;
    if i < 15 then begin
      if refBy <> '' then refBy := refBy + '~';
      refBy := refBy + RecName(rr);
    end;
  end;
  if n > 15 then refBy := refBy + '~...';

  linkedEdid := '';
  cellEl := ElementByPath(m, 'Cell');
  if Assigned(cellEl) then begin
    cellRec := LinksTo(cellEl);
    if Assigned(cellRec) then begin
      xlcnEl := ElementByPath(cellRec, 'XLCN');
      if Assigned(xlcnEl) then begin
        locRec := LinksTo(xlcnEl);
        if Assigned(locRec) then linkedEdid := EditorID(locRec);
      end;
    end;
  end;
  cellCtx := TryPath(m, 'Cell');

  if deleted = '1' then
    verdict := 'DELETED'
  else if initDis = '1' then begin
    if parName <> '' then verdict := 'DISABLED_PARENT'
    else if scriptRefs > 0 then verdict := 'DISABLED_SCRIPT'
    else verdict := 'DISABLED_NEVER';
  end else if parName <> '' then
    verdict := 'ENABLE_PARENT'
  else
    verdict := 'ON_MAP';

  formIdHex := IntToHex(FormID(m), 8);

  info.Add(formIdHex + ';' + PluginOf(m) + ';' + Clean(EditorID(m)) + ';' + Clean(markerName) + ';' +
         Clean(markerType) + ';' + alwaysVisible + ';' + Clean(linkedEdid) + ';' + Clean(cellCtx) + ';' +
         fnamHex + ';' + canTravel + ';' + initDis + ';' + deleted + ';' + Clean(parName) + ';' +
         parDis + ';' + parOpp + ';' + IntToStr(n) + ';' + Clean(refBy) + ';' + Clean(locName) + ';' +
         PluginOf(w) + ';' + verdict + ';' + OverridesOf(m));

  if (verdict <> 'DELETED') and (verdict <> 'DISABLED_NEVER') then
    sl.Add(';;' + Clean(markerName) + ';;' + PluginOf(m) + ':' + formIdHex + ';' + KeyOf(m) + ';');
  Inc(totalCount);
end;

function Finalize: integer;
begin
  SaveCsv(sl, 'locations_tracker.csv');
  SaveCsv(info, 'locations_info.csv');
  if (totalCount > 0) and (refByTotal = 0) then
    AddMessage('No marker has Referenced By: wait for "Building reference info" to finish and run the script again.');
  sl.Free;
  info.Free;
  done.Free;
  Result := 0;
end;

end.