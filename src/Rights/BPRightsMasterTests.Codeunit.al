namespace MaybeCloud.BePremiere.Rights;

codeunit 50463 "BP Rights Master Tests"
{
    Subtype = Test;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure SeriesRequiresCorrectParents()
    var
        Series: Record "BP Rights Work";
        Season: Record "BP Rights Work";
        Episode: Record "BP Rights Work";
    begin
        EnableForTest();
        InitWork(Series, Series.Kind::Series);
        Series.Insert(true);
        InitWork(Season, Season.Kind::Season);
        Season."Parent Work No." := Series."No.";
        Season.Insert(true);

        InitWork(Episode, Episode.Kind::Episode);
        Episode."Parent Work No." := Series."No.";
        asserterror Episode.Insert(true);
        Episode."Parent Work No." := Season."No.";
        Episode.Insert(true);

        Series.Kind := Series.Kind::Feature;
        asserterror Series.Modify(true);
        asserterror Season.Delete(true);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HierarchyRejectsCyclesAndCountryParents()
    var
        Group: Record "BP Rights Scope";
        Subgroup: Record "BP Rights Scope";
        Country: Record "BP Rights Scope";
        Child: Record "BP Rights Scope";
    begin
        EnableForTest();
        InitTerritory(Group, TestCode(), '');
        Group.Insert(true);
        InitTerritory(Subgroup, TestCode(), Group.Code);
        Subgroup.Insert(true);
        Group."Parent Code" := Subgroup.Code;
        asserterror Group.Modify(true);
        asserterror Group.Delete(true);

        InitTerritory(Country, '1A', Subgroup.Code);
        Country."Is Country" := true;
        asserterror Country.CheckDefinition();
        Country.Code := 'ES';
        Country.CheckDefinition();
        // A temporary test company can have its own ES already; test the no-child
        // invariant against a distinct synthetic country-shaped record.
        Country.Code := UnusedCountryCode();
        Country.Insert(true);
        InitTerritory(Child, TestCode(), Country.Code);
        asserterror Child.Insert(true);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure MissingOrDisabledSetupDoesNotPermitWorkCreation()
    var
        Setup: Record "BP Rights Setup";
        Work: Record "BP Rights Work";
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.EnsureSetup();
        Setup.Get();
        Setup.Enabled := false;
        Setup.Modify();
        InitWork(Work, Work.Kind::Feature);
        asserterror Work.Insert(true);
        Rights.EnsureSetup();
        Setup.Get();
        Setup.TestField(Enabled, false);
    end;

    local procedure EnableForTest()
    var
        Setup: Record "BP Rights Setup";
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.EnsureSetup();
        Setup.Get();
        Setup.Enabled := true;
        Setup.Modify();
    end;

    local procedure InitWork(var Work: Record "BP Rights Work"; Kind: Enum "BP Rights Work Kind")
    begin
        Work.Init();
        Work."No." := TestCode();
        Work.Title := 'TEST';
        Work.Kind := Kind;
    end;

    local procedure InitTerritory(var Territory: Record "BP Rights Scope"; Code: Code[20]; ParentCode: Code[20])
    begin
        Territory.Init();
        Territory.Kind := Territory.Kind::Territory;
        Territory.Code := Code;
        Territory."Parent Code" := ParentCode;
        Territory.Description := 'TEST';
    end;

    local procedure TestCode(): Code[20]
    begin
        exit(CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 20));
    end;

    local procedure UnusedCountryCode(): Code[20]
    var
        Territory: Record "BP Rights Scope";
        Alphabet: Text;
        Candidate: Code[20];
        Index: Integer;
    begin
        Alphabet := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        for Index := 1 to StrLen(Alphabet) do begin
            Candidate := CopyStr('X' + CopyStr(Alphabet, Index, 1), 1, MaxStrLen(Candidate));
            if not Territory.Get(Territory.Kind::Territory, Candidate) then
                exit(Candidate);
        end;
        Error(NoFixtureErr);
    end;

    var
        NoFixtureErr: Label 'No synthetic country code is available for this test.', Comment = 'es-ES: No hay un código de país sintético disponible para esta prueba.';
}
