unit ExportAddonStatsForms;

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

function MgefValue(mgef: IInterface; field: string): string;
begin
  Result := GetElementEditValues(mgef, 'Magic Effect Data\DATA\' + field);
  if Result = '' then
    Result := GetElementEditValues(mgef, 'DATA\' + field);
end;

function EffectInfo(eff: IInterface; var skill: string): string;
var
  mgef: IInterface;
begin
  skill := '';
  Result := '';
  mgef := LinksTo(ElementBySignature(eff, 'EFID'));
  if not Assigned(mgef) then Exit;
  mgef := NameRec(MasterOrSelf(mgef));
  if not Assigned(mgef) then Exit;
  skill := MgefValue(mgef, 'Magic Skill');
  Result := skill + ':' + MgefValue(mgef, 'Base Cost') + ':'
    + GetElementEditValues(eff, 'EFIT\Magnitude') + ':'
    + GetElementEditValues(eff, 'EFIT\Duration') + ':'
    + GetElementEditValues(eff, 'EFIT\Area');
end;

function SchoolOf(perk, first: string): string;
var
  p, f: string;
begin
  p := LowerCase(perk);
  f := LowerCase(first);
  Result := '';
  if Pos('alteration', p) = 1 then Result := 'Alteration'
  else if Pos('conjuration', p) = 1 then Result := 'Conjuration'
  else if Pos('destruction', p) = 1 then Result := 'Destruction'
  else if Pos('illusion', p) = 1 then Result := 'Illusion'
  else if Pos('restoration', p) = 1 then Result := 'Restoration'
  else if f = 'alteration' then Result := 'Alteration'
  else if f = 'conjuration' then Result := 'Conjuration'
  else if f = 'destruction' then Result := 'Destruction'
  else if f = 'illusion' then Result := 'Illusion'
  else if f = 'restoration' then Result := 'Restoration';
end;

function Initialize: integer;
begin
  StartDone;
  sl := TStringList.Create;
  info := TStringList.Create;
  sl.Add('Signature;Plugin;LocalID;EditorID;Name;School');
  info.Add('Signature;Plugin;LocalID;EditorID;Name;School;SpellType;HalfCostPerk;FirstEffectSkill;Effects;SourceFile;WinningFile;Overrides');
  Result := 0;
end;

function Process(e: IInterface): integer;
var
  m, current, effs, p: IInterface;
  sig, stype, perk, first, effects, skill, detail, row: string;
  i: integer;
begin
  Result := 0;
  sig := Signature(e);
  if (sig <> 'WEAP') and (sig <> 'SHOU') and (sig <> 'SPEL') and (sig <> 'SCRL') then Exit;
  m := Take(e, sig);
  if not Assigned(m) then Exit;
  current := NameRec(m);
  stype := '';
  perk := '';
  first := '';
  effects := '';
  if (sig = 'SPEL') or (sig = 'SCRL') then begin
    if sig = 'SPEL' then begin
      stype := GetElementEditValues(current, 'SPIT\Type');
      p := LinksTo(ElementByPath(current, 'SPIT\Half-cost Perk'));
      if Assigned(p) then perk := EditorID(p);
    end;
    effs := ElementByName(current, 'Effects');
    if Assigned(effs) then
      for i := 0 to ElementCount(effs) - 1 do begin
        detail := EffectInfo(ElementByIndex(effs, i), skill);
        if i = 0 then first := skill;
        if detail <> '' then begin
          if effects <> '' then effects := effects + '~';
          effects := effects + detail;
        end;
      end;
  end;
  row := sig + ';' + PluginOf(m) + ';' + LocalOf(m) + ';' + EditorID(current) + ';' +
         FullOf(current) + ';' + SchoolOf(perk, first);
  sl.Add(row);
  info.Add(row + ';' + Clean(stype) + ';' + perk + ';' + Clean(first) + ';' + Clean(effects) + ';' +
           PluginOf(current) + ';' + PluginOf(WinningOverride(m)) + ';' + OverridesOf(m));
end;

function Finalize: integer;
begin
  SaveCsv(sl, 'stats_forms.csv');
  SaveCsv(info, 'stats_forms_info.csv');
  sl.Free;
  info.Free;
  done.Free;
  Result := 0;
end;

end.
