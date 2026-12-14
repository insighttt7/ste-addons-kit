unit ExportAddonQuests;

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

function SetChildren(el: IInterface): string;
var
  i: integer;
begin
  Result := '';
  if not Assigned(el) then Exit;
  for i := 0 to ElementCount(el) - 1 do begin
    if Result <> '' then Result := Result + '~';
    Result := Result + Name(ElementByIndex(el, i));
  end;
end;

function AddTo(list, item: string): string;
begin
  if list = '' then Result := item else Result := list + '~' + item;
end;

function Initialize: integer;
begin
  StartDone;
  sl := TStringList.Create;
  sl.Add('Tab;Section;Block;SubBlock;Name;EditorIDs;Key;NoCount;FormIDCandidates;OverrideMap;StageComplete;StageFailed;Category;ContentPlugin;Tags;After');
  info := TStringList.Create;
  info.Add('Plugin;LocalID;EditorID;Name;WinningFile;Type;Event;Flags;CompleteStages;FailStages;StartStage;ShutdownStages;AllStages;Overrides');
  Result := 0;
end;

function Process(e: IInterface): integer;
var
  m, w, stages, st, logs, indx: IInterface;
  i, j: integer;
  edid, idx, qsdt, iflags, comp, fail, start, shut, all, cat: string;
begin
  Result := 0;
  m := Take(e, 'QUST');
  if not Assigned(m) then Exit;
  w := WinningOverride(m);
  edid := EditorID(m);

  comp := ''; fail := ''; start := ''; shut := ''; all := '';
  stages := ElementByName(w, 'Stages');
  if Assigned(stages) then
    for i := 0 to ElementCount(stages) - 1 do begin
      st := ElementByIndex(stages, i);
      indx := ElementByName(st, 'INDX - Stage Index');
      idx := GetElementEditValues(indx, 'Stage Index');
      if idx = '' then Continue;
      all := AddTo(all, idx);
      iflags := SetChildren(ElementByName(indx, 'Flags'));
      if Pos('Start Up Stage', iflags) > 0 then start := AddTo(start, idx);
      if Pos('Shut Down Stage', iflags) > 0 then shut := AddTo(shut, idx);
      logs := ElementByName(st, 'Log Entries');
      if Assigned(logs) then
        for j := 0 to ElementCount(logs) - 1 do begin
          qsdt := SetChildren(ElementBySignature(ElementByIndex(logs, j), 'QSDT'));
          if (Pos('Complete Quest', qsdt) > 0) and (Pos('~' + idx + '~', '~' + comp + '~') = 0) then comp := AddTo(comp, idx);
          if (Pos('Fail Quest', qsdt) > 0) and (Pos('~' + idx + '~', '~' + fail + '~') = 0) then fail := AddTo(fail, idx);
        end;
    end;

  cat := '';
  if comp <> '' then cat := 'flag';

  sl.Add(';;;;' + NameOf(m) + ';' + edid + ';' + edid + ';;' +
         KeyOf(m) + '=' + edid + ';;' + comp + ';' + fail + ';' + cat + ';;;');
  info.Add(PluginOf(m) + ';' + LocalOf(m) + ';' + edid + ';' + NameOf(m) + ';' + PluginOf(w) + ';' +
           Clean(GetElementEditValues(w, 'DNAM - General\Type')) + ';' +
           Clean(GetEditValue(ElementBySignature(w, 'ENAM'))) + ';' +
           Clean(SetChildren(ElementByPath(w, 'DNAM - General\Flags'))) + ';' +
           comp + ';' + fail + ';' + start + ';' + shut + ';' + all + ';' + OverridesOf(m));
end;

function Finalize: integer;
begin
  SaveCsv(sl, 'quests_tracker.csv');
  SaveCsv(info, 'quests_info.csv');
  sl.Free;
  info.Free;
  done.Free;
  Result := 0;
end;

end.