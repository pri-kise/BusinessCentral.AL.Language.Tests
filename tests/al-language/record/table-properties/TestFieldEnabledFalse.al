// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), enum ALT Color (60010)
// Probe (AL Runner issue 12330): what record code reads, writes and filters on a table field declared Enabled = false.
// Observation round: every cell runs three times.

// local object: the field property Enabled = false is what is measured; no shared fixture declares it.
table 69480 "REC Disabled Field Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Flag On"; Boolean) { }
        field(3; "Flag Off"; Boolean) { Enabled = false; }
        field(4; "Int Off"; Integer)
        {
            Enabled = false;

            trigger OnValidate()
            begin
                "Trigger Ran" := true;
                "Seen In Trigger" := "Int Off";
                "Seen xRec" := xRec."Int Off";
            end;
        }
        field(5; "Text Off"; Text[30]) { Enabled = false; }
        field(6; "Trigger Ran"; Boolean) { }
        field(7; "Seen In Trigger"; Integer) { }
        field(8; "Seen xRec"; Integer) { }
        field(9; "Text On"; Text[30]) { }
        field(10; "Int On"; Integer) { }
        field(11; "Code Off"; Code[10]) { Enabled = false; }
        field(12; "Decimal Off"; Decimal) { Enabled = false; }
        field(13; "BigInteger Off"; BigInteger) { Enabled = false; }
        field(14; "Date Off"; Date) { Enabled = false; }
        field(15; "Time Off"; Time) { Enabled = false; }
        field(16; "DateTime Off"; DateTime) { Enabled = false; }
        field(17; "Duration Off"; Duration) { Enabled = false; }
        field(18; "Option Off"; Option) { Enabled = false; OptionMembers = Zero,One,Two; }
        field(19; "Enum Off"; Enum "ALT Color") { Enabled = false; }
        field(20; "Guid Off"; Guid) { Enabled = false; }
        field(21; "DateFormula Off"; DateFormula) { Enabled = false; }
        field(22; "RecordId Off"; RecordId) { Enabled = false; }
        field(23; "Blob Off"; Blob) { Enabled = false; }
        field(24; "Init Off"; Integer) { Enabled = false; InitValue = 7; }
        field(25; "Init On"; Integer) { InitValue = 7; }
        field(26; "Decimal On"; Decimal) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the same field numbers as REC Disabled Field Row with every field enabled, the other side of TransferFields.
table 69481 "REC Disabled Field Plain"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Flag On"; Boolean) { }
        field(3; "Flag Off"; Boolean) { }
        field(9; "Text On"; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: a disabled field that a table extension adds.
tableextension 69482 "REC Disabled Field Ext" extends "REC Disabled Field Row"
{
    fields
    {
        field(69482; "Ext Off"; Boolean) { Enabled = false; }
        field(69483; "Ext On"; Boolean) { }
    }
}

codeunit 69483 "REC Disabled Field Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Record_DisabledField_Assign_Observe()
    // CLAIM: what a record variable reads after an assignment to a disabled field, per field type.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := AssignBasic();
        Same('basic', V);
        for i := 1 to 3 do
            V[i] := AssignNumbers();
        Same('numbers', V);
        for i := 1 to 3 do
            V[i] := AssignOthers();
        Same('others', V);
        for i := 1 to 3 do
            V[i] := AssignBlobAndInit();
        Same('blobinit', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_Copies_Observe()
    // CLAIM: what record assignment, TransferFields and a temporary record carry of a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := Copies();
        Same('copies', V);
        for i := 1 to 3 do
            V[i] := Transfers();
        Same('transfers', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_ValidateAndFieldRef_Observe()
    // CLAIM: what Validate and FieldRef do on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := Validates();
        Same('validate', V);
        for i := 1 to 3 do
            V[i] := FieldRefs();
        Same('fieldref', V);
        for i := 1 to 3 do
            V[i] := Metadata();
        Same('metadata', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_Database_Observe()
    // CLAIM: what Insert, Modify and Get store of a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := InsertModify();
        Same('database', V);
        for i := 1 to 3 do
            V[i] := ModifyAllOff();
        Same('modifyall', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_SetRange_Observe()
    // CLAIM: which statement refuses a SetRange on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := FilterBy(1);
        Same('setrange', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_SetFilter_Observe()
    // CLAIM: which statement refuses a SetFilter on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := FilterBy(2);
        Same('setfilter', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_FieldRefSetRange_Observe()
    // CLAIM: which statement refuses a FieldRef filter on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := FilterBy(3);
        Same('fieldrefsetrange', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_ClearFilter_Observe()
    // CLAIM: what SetRange without a value does on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := FilterBy(4);
        Same('setrangeclear', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_EnabledField_Filter_Observe()
    // CLAIM: control, the same filter statements on an enabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := FilterBy(5);
        Same('control', V);
        Observer.Finish();
    end;

    [Test]
    procedure Record_DisabledField_TestFieldAndCalcSums_Observe()
    // CLAIM: what TestField and CalcSums do on a disabled field.
    var
        i: Integer;
        V: array[3] of Text;
    begin
        for i := 1 to 3 do
            V[i] := TestFieldOff();
        Same('testfield', V);
        for i := 1 to 3 do
            V[i] := CalcSumsOff();
        Same('calcsums', V);
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Row: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
    begin
        Row.DeleteAll();
        Plain.DeleteAll();
        ClearLastError();
    end;

    local procedure Same(Name: Text; V: array[3] of Text)
    begin
        if (V[1] = V[2]) and (V[2] = V[3]) then
            Observer.Observe(Name, V[1])
        else
            Observer.Observe(Name, StrSubstNo('DIFF %1 / %2 / %3', V[1], V[2], V[3]));
    end;

    local procedure AssignBasic(): Text
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."Flag Off" := true;
        Row."Flag On" := true;
        Row."Ext Off" := true;
        Row."Ext On" := true;
        Row."Text Off" := 'x';
        Row."Text On" := 'x';
        Row."Code Off" := 'C';
        Row."Int Off" := 5;
        Row."Int On" := 5;
        exit(StrSubstNo('flag=%1/%2 ext=%3/%4 text=[%5]/[%6] code=[%7] int=%8/%9',
            Row."Flag Off", Row."Flag On", Row."Ext Off", Row."Ext On", Row."Text Off", Row."Text On", Row."Code Off", Row."Int Off", Row."Int On"));
    end;

    local procedure AssignNumbers(): Text
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row."Decimal Off" := 1.5;
        Row."BigInteger Off" := 6;
        Row."Date Off" := DMY2Date(2, 3, 2026);
        Row."Time Off" := 120000T;
        Row."DateTime Off" := CreateDateTime(DMY2Date(2, 3, 2026), 120000T);
        Row."Duration Off" := 1000;
        Row."Option Off" := Row."Option Off"::Two;
        Row."Enum Off" := Row."Enum Off"::Red;
        exit(StrSubstNo('dec=%1 big=%2 date=[%3] time=[%4] datetime=[%5] duration=%6 option=%7 enum=%8',
            Format(Row."Decimal Off", 0, 9), Row."BigInteger Off", Format(Row."Date Off", 0, 9), Format(Row."Time Off", 0, 9),
            Format(Row."DateTime Off", 0, 9), Format(Row."Duration Off", 0, 9), Format(Row."Option Off", 0, 2), Row."Enum Off".AsInteger()));
    end;

    local procedure AssignOthers(): Text
    var
        Row: Record "REC Disabled Field Row";
        Probe: Record "REC Disabled Field Plain";
        G: Guid;
    begin
        Initialize();
        Evaluate(G, '{11111111-2222-3333-4444-555555555555}');
        Probe."No." := 'RID';
        Row."Guid Off" := G;
        Evaluate(Row."DateFormula Off", '<1D>');
        Row."RecordId Off" := Probe.RecordId();
        exit(StrSubstNo('guid=%1 dateformula=[%2] recordid=[%3]', Row."Guid Off", Format(Row."DateFormula Off", 0, 9), Row."RecordId Off"));
    end;

    local procedure AssignBlobAndInit(): Text
    var
        Row: Record "REC Disabled Field Row";
        OutStr: OutStream;
        InitOff: Integer;
        InitOn: Integer;
    begin
        Initialize();
        Row.Init();
        InitOff := Row."Init Off";
        InitOn := Row."Init On";
        Row."Blob Off".CreateOutStream(OutStr);
        OutStr.WriteText('abc');
        exit(StrSubstNo('initvalue=%1/%2 bloblength=%3', InitOff, InitOn, Row."Blob Off".Length()));
    end;

    local procedure Copies(): Text
    var
        Row: Record "REC Disabled Field Row";
        Copied: Record "REC Disabled Field Row";
        TempRow: Record "REC Disabled Field Row" temporary;
        Result: Text;
    begin
        Initialize();
        Row."Flag Off" := true;
        Row."Ext Off" := true;
        Row."Text Off" := 'x';
        Row."Flag On" := true;
        Copied := Row;
        Result := StrSubstNo('assign: %1 %2 [%3] on=%4', Copied."Flag Off", Copied."Ext Off", Copied."Text Off", Copied."Flag On");
        Clear(Copied);
        Copied.Copy(Row);
        Result += StrSubstNo(' | copy: %1 %2 on=%3', Copied."Flag Off", Copied."Ext Off", Copied."Flag On");
        TempRow := Row;
        TempRow."Flag Off" := true;
        TempRow."Ext Off" := true;
        TempRow.Insert();
        Clear(TempRow);
        TempRow.Get('');
        Result += StrSubstNo(' | temp: %1 %2 on=%3', TempRow."Flag Off", TempRow."Ext Off", TempRow."Flag On");
        TempRow."Flag Off" := true;
        TempRow.Modify();
        Clear(TempRow);
        TempRow.Get('');
        Result += StrSubstNo(' | tempmodify: %1', TempRow."Flag Off");
        exit(Result);
    end;

    local procedure Transfers(): Text
    var
        Row: Record "REC Disabled Field Row";
        Other: Record "REC Disabled Field Row";
        Plain: Record "REC Disabled Field Plain";
        Result: Text;
    begin
        Initialize();
        Row."Flag Off" := true;
        Row."Ext Off" := true;
        Row."Flag On" := true;
        Other.TransferFields(Row);
        Result := StrSubstNo('same: %1 %2 on=%3', Other."Flag Off", Other."Ext Off", Other."Flag On");
        Plain."Flag Off" := true;
        Plain."Flag On" := true;
        Clear(Other);
        Other.TransferFields(Plain);
        Result += StrSubstNo(' | into: %1 on=%2', Other."Flag Off", Other."Flag On");
        // the target's enabled field 3 holds a value before the transfer from the disabled field 3
        Clear(Plain);
        Plain."Flag Off" := true;
        Plain.TransferFields(Row);
        Result += StrSubstNo(' | from, target Yes before: %1 on=%2', Plain."Flag Off", Plain."Flag On");
        exit(Result);
    end;

    local procedure Validates(): Text
    var
        Row: Record "REC Disabled Field Row";
    begin
        Initialize();
        Row.Validate("Int Off", 5);
        exit(StrSubstNo('value=%1 triggerran=%2 seen=%3 xrec=%4', Row."Int Off", Row."Trigger Ran", Row."Seen In Trigger", Row."Seen xRec"));
    end;

    local procedure FieldRefs(): Text
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
    begin
        Initialize();
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(3);
        FldRef.Value := true;
        Result := StrSubstNo('value: %1', Format(FldRef.Value(), 0, 9));
        RecRef.SetTable(Row);
        Result += StrSubstNo(' record=%1', Row."Flag Off");
        FldRef := RecRef.Field(4);
        FldRef.Validate(5);
        RecRef.SetTable(Row);
        Result += StrSubstNo(' | validate: %1 record=%2 triggerran=%3 seen=%4', Format(FldRef.Value(), 0, 9), Row."Int Off", Row."Trigger Ran", Row."Seen In Trigger");
        FldRef := RecRef.Field(2);
        FldRef.Value := true;
        Result += StrSubstNo(' | enabled: %1', Format(FldRef.Value(), 0, 9));
        exit(Result);
    end;

    local procedure Metadata(): Text
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(3);
        exit(StrSubstNo('fieldexist=%1/%2/%3 fieldactive=%4/%5/%6 ref.active=%7 name=%8 caption=%9',
            RecRef.FieldExist(3), RecRef.FieldExist(69482), RecRef.FieldExist(2),
            Row.FieldActive("Flag Off"), Row.FieldActive("Ext Off"), Row.FieldActive("Flag On"),
            FldRef.Active(), FldRef.Name(), Row.FieldCaption("Flag Off")) + StrSubstNo(' fieldno=%1', Row.FieldNo("Flag Off")));
    end;

    local procedure InsertModify(): Text
    var
        Row: Record "REC Disabled Field Row";
        Result: Text;
    begin
        Initialize();
        Row."No." := 'A';
        SetAll(Row);
        Row.Insert();
        SelectLatestVersion();
        Clear(Row);
        Row.Get('A');
        Result := 'insert: ' + Show(Row);
        SetAll(Row);
        Row.Modify();
        Result += ' | buffer after modify: ' + Show(Row);
        Commit();
        SelectLatestVersion();
        Clear(Row);
        Row.Get('A');
        Result += ' | modify: ' + Show(Row);
        exit(Result);
    end;

    local procedure SetAll(var Row: Record "REC Disabled Field Row")
    begin
        Row."Flag Off" := true;
        Row."Ext Off" := true;
        Row."Int Off" := 5;
        Row."Text Off" := 'x';
        Row."Decimal Off" := 1.5;
        Row."Flag On" := true;
    end;

    local procedure Show(var Row: Record "REC Disabled Field Row"): Text
    begin
        exit(StrSubstNo('%1 %2 %3 [%4] %5 on=%6 initoff=%7', Row."Flag Off", Row."Ext Off", Row."Int Off", Row."Text Off", Format(Row."Decimal Off", 0, 9), Row."Flag On", Row."Init Off"));
    end;

    local procedure ModifyAllOff(): Text
    var
        Row: Record "REC Disabled Field Row";
        Result: Text;
    begin
        Initialize();
        Row."No." := 'A';
        Row.Insert();
        Commit();
        asserterror
        begin
            Row.ModifyAll("Flag Off", true);
            Error('no error');
        end;
        Result := StrSubstNo('%1 [%2]', GetLastErrorText(), GetLastErrorCode());
        SelectLatestVersion();
        Row.Get('A');
        Result += StrSubstNo(' read=%1', Row."Flag Off");
        exit(Result);
    end;

    local procedure FilterBy(Mode: Integer): Text
    var
        Row: Record "REC Disabled Field Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Result: Text;
        Found: Integer;
    begin
        Initialize();
        Row."No." := 'A';
        Row."Flag On" := true;
        Row.Insert();
        Commit();
        RecRef.Open(Database::"REC Disabled Field Row");
        FldRef := RecRef.Field(3);
        asserterror
        begin
            case Mode of
                1:
                    Row.SetRange("Flag Off", true);
                2:
                    Row.SetFilter("Flag Off", '%1', true);
                3:
                    FldRef.SetRange(true);
                4:
                    Row.SetRange("Flag Off");
                5:
                    Row.SetRange("Flag On", true);
            end;
            Error('no error');
        end;
        Result := StrSubstNo('filter: %1 [%2]', GetLastErrorText(), GetLastErrorCode());
        if Mode = 3 then
            Result += StrSubstNo(' filters=[%1]', RecRef.GetFilters())
        else
            Result += StrSubstNo(' filters=[%1]', Row.GetFilters());
        asserterror
        begin
            if Mode = 3 then
                Found := RecRef.Count()
            else
                Found := Row.Count();
            Error('count=%1', Found);
        end;
        Result += StrSubstNo(' | %1 [%2]', GetLastErrorText(), GetLastErrorCode());
        exit(Result);
    end;

    local procedure TestFieldOff(): Text
    var
        Row: Record "REC Disabled Field Row";
        Result: Text;
    begin
        Initialize();
        Row."Flag Off" := true;
        asserterror
        begin
            Row.TestField("Flag Off");
            Error('no error');
        end;
        Result := StrSubstNo('%1 [%2]', GetLastErrorText(), GetLastErrorCode());
        Row."Flag On" := true;
        asserterror
        begin
            Row.TestField("Flag On");
            Error('no error');
        end;
        Result += StrSubstNo(' | enabled: %1', GetLastErrorText());
        exit(Result);
    end;

    local procedure CalcSumsOff(): Text
    var
        Row: Record "REC Disabled Field Row";
        Result: Text;
    begin
        Initialize();
        Row."No." := 'A';
        Row."Decimal On" := 2.5;
        Row.Insert();
        Commit();
        asserterror
        begin
            Row.CalcSums("Decimal Off");
            Error('sum=%1', Format(Row."Decimal Off", 0, 9));
        end;
        Result := StrSubstNo('%1 [%2]', GetLastErrorText(), GetLastErrorCode());
        asserterror
        begin
            Row.CalcSums("Decimal On");
            Error('sum=%1', Format(Row."Decimal On", 0, 9));
        end;
        Result += StrSubstNo(' | enabled: %1', GetLastErrorText());
        exit(Result);
    end;
}
