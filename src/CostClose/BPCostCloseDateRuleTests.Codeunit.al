namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;

codeunit 50453 "BP Cost Close Date Tests"
{
    Subtype = Test;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WindowsAreInclusiveAndUseClassificationRequest()
    var
        CostCloseCase: Record "BP Cost Close Case" temporary;
        Entry: Record "Job Ledger Entry" temporary;
        Source: Record "BP Cost Close Item";
        Target: Record "BP Cost Close Item";
        Rule: Record "BP Cost Close Date Rule";
    begin
        CreateFixture(CostCloseCase, Source, Target, Rule);
        Rule."From Anchor" := Rule."From Anchor"::"Shooting Start";
        Evaluate(Rule."From Offset", '<-2D>');
        Rule."To Anchor" := Rule."To Anchor"::Classification;
        Rule."Match Inside" := true;
        Rule.Insert();

        CostCloseCase."Shooting Start Date" := 20261205D;
        CostCloseCase."Classification Request Date" := 20261208D;
        CostCloseCase."Classification Date" := 20261209D;
        Entry."Posting Date" := 20261202D;
        AssertReclassification(CostCloseCase, Entry, Source, Source."Item Code");
        Entry."Posting Date" := 20261203D;
        AssertReclassification(CostCloseCase, Entry, Source, Target."Item Code");
        Entry."Posting Date" := 20261208D;
        AssertReclassification(CostCloseCase, Entry, Source, Target."Item Code");
        Entry."Posting Date" := 20261209D;
        AssertReclassification(CostCloseCase, Entry, Source, Source."Item Code");
        Clear(CostCloseCase."Classification Request Date");
        AssertReclassification(CostCloseCase, Entry, Source, '');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ProjectExceptionDoesNotAffectOtherProductions()
    var
        CostCloseCase: Record "BP Cost Close Case" temporary;
        Entry: Record "Job Ledger Entry" temporary;
        Source: Record "BP Cost Close Item";
        Target: Record "BP Cost Close Item";
        Rule: Record "BP Cost Close Date Rule";
        CompanyRule: Record "BP Cost Close Date Rule";
    begin
        CreateFixture(CostCloseCase, Source, Target, Rule);
        Rule."Keep Item" := true;
        Rule.Insert();
        CompanyRule := Rule;
        CompanyRule.Code := NewTestCode();
        Clear(CompanyRule."Scope Project Id");
        CompanyRule."Keep Item" := false;
        CompanyRule."From Anchor" := CompanyRule."From Anchor"::"Shooting Start";
        CompanyRule."Match Inside" := true;
        CompanyRule.Insert();

        CostCloseCase."Shooting Start Date" := 20261201D;
        Entry."Posting Date" := 20261202D;
        AssertReclassification(CostCloseCase, Entry, Source, Source."Item Code");
        CostCloseCase."Project Id" := CreateGuid();
        AssertReclassification(CostCloseCase, Entry, Source, Target."Item Code");
    end;

    local procedure CreateFixture(var CostCloseCase: Record "BP Cost Close Case" temporary; var Source: Record "BP Cost Close Item"; var Target: Record "BP Cost Close Item"; var Rule: Record "BP Cost Close Date Rule")
    begin
        CostCloseCase."Project Id" := CreateGuid();
        CostCloseCase."Cut-off Date" := 20261210D;
        Source."Chapter Code" := NewTestCode();
        Source."Item Code" := 'ORIGEN';
        Source.Description := 'PRUEBA · origen';
        Source.Insert(true);
        Target."Chapter Code" := Source."Chapter Code";
        Target."Item Code" := 'DESTINO';
        Target.Description := 'PRUEBA · destino';
        Target.Insert(true);
        Rule.Code := NewTestCode();
        Rule."Scope Project Id" := CostCloseCase."Project Id";
        Rule."Valid From" := 20261201D;
        Rule.Active := true;
        Rule.Source := 'PRUEBA · configuración sintética';
        Rule."Source Chapter" := Source."Chapter Code";
        Rule."Source Item" := Source."Item Code";
        Rule."Target Chapter" := Target."Chapter Code";
        Rule."Target Item" := Target."Item Code";
    end;

    local procedure AssertReclassification(CostCloseCase: Record "BP Cost Close Case" temporary; Entry: Record "Job Ledger Entry" temporary; Item: Record "BP Cost Close Item"; ExpectedItem: Code[20])
    var
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
        Trace: Text[250];
    begin
        DateRuleMgt.Reclassify(Entry, CostCloseCase, Item, Trace);
        if (Item."Item Code" <> ExpectedItem) or (Trace = '') then
            Error(UnexpectedReclassificationErr, Entry."Posting Date", ExpectedItem, Item."Item Code");
    end;

    local procedure NewTestCode(): Code[20]
    begin
        exit(CopyStr('T' + DelChr(Format(CreateGuid()), '=', '{}-'), 1, 20));
    end;

    var
        UnexpectedReclassificationErr: Label 'El gasto del %1 esperaba la partida «%2» con su traza; se obtuvo «%3».', Comment = '%1 = fecha de gasto; %2 = partida esperada; %3 = partida obtenida';
}
