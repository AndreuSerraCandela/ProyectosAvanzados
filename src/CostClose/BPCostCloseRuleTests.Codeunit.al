namespace MaybeCloud.BePremiere.CostClose;

codeunit 50416 "BP Cost Close Rule Tests"
{
    Subtype = Test;

    [Test]
    procedure PilotExpectedAmounts()
    var
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        Cap: Decimal;
        Excess: Decimal;
    begin
        Cap := RuleMgt.CalculateCap(65000 - 2000 + 37000, 7);
        Excess := RuleMgt.CalculateExcess(10000, Cap);
        AssertAmount(7000, Cap, 'tope del primer corte');
        AssertAmount(3000, Excess, 'exceso del primer corte');
        AssertAmount(117000, 124000 - 4000 - Excess, 'estimación del primer corte');

        Cap := RuleMgt.CalculateCap(65000 - 2000 + 37000 + 4000, 7);
        Excess := RuleMgt.CalculateExcess(10000, Cap);
        AssertAmount(7280, Cap, 'tope tras justificar el pendiente');
        AssertAmount(121280, 124000 - Excess, 'estimación del segundo corte');

        Cap := RuleMgt.CalculateCap(65000 - 2000 + 30000, 7);
        Excess := RuleMgt.CalculateExcess(10000, Cap);
        AssertAmount(6510, Cap, 'tope sin acreditar los 7.000 de SS');
        AssertAmount(109510, 124000 - 4000 - 7000 - Excess, 'estimación con SS y factura pendientes');
    end;

    [Test]
    procedure CreditsAndCentsReconcile()
    var
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        TargetNet: Decimal;
        PositiveTotal: Decimal;
        RunningPositive: Decimal;
        Allocated: Decimal;
        Excess: Decimal;
        Cap: Decimal;
    begin
        AssertAmount(0, RuleMgt.CalculateCap(-10, 7), 'tope con base neta negativa');
        AssertAmount(0, RuleMgt.CalculateExcess(-0.02, 0), 'exceso con objetivo neto negativo');
        Cap := RuleMgt.CalculateCap(0.10, 5);
        AssertAmount(0.01, Cap, 'redondeo de medio céntimo');
        PositiveTotal := 0.06;
        TargetNet := PositiveTotal - 0.03;
        Excess := RuleMgt.CalculateExcess(TargetNet, Cap);
        AssertAmount(0.01, RuleMgt.AllocateExcess(0.02, PositiveTotal, Excess, RunningPositive, Allocated), 'reparto partida A');
        AssertAmount(0, RuleMgt.AllocateExcess(-0.03, PositiveTotal, Excess, RunningPositive, Allocated), 'reparto del abono');
        AssertAmount(0, RuleMgt.AllocateExcess(0.02, PositiveTotal, Excess, RunningPositive, Allocated), 'reparto partida B');
        AssertAmount(0.01, RuleMgt.AllocateExcess(0.02, PositiveTotal, Excess, RunningPositive, Allocated), 'reparto partida C');
        AssertAmount(0.02, Allocated, 'exceso total repartido');
        AssertAmount(Cap, TargetNet - Allocated, 'estimación neta del objetivo');
    end;

    [Test]
    procedure RegisteredAndSupportedRoundIndependentlyAtTotal()
    var
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        RunningTotal: Decimal;
    begin
        AssertAmount(0, RuleMgt.RoundIncrement(RunningTotal, 0.004), 'primera partida subcéntimo');
        AssertAmount(0.01, RuleMgt.RoundIncrement(RunningTotal, 0.004), 'segunda partida completa el céntimo');
        AssertAmount(-0.01, RuleMgt.RoundIncrement(RunningTotal, -0.004), 'abono devuelve el céntimo');
        AssertAmount(0.01, RuleMgt.GetPendingRoundingResidual(0.008, 0.004), 'residuo de redondeo en la diferencia no acreditada');
        AssertAmount(-0.01, RuleMgt.GetPendingRoundingResidual(-0.008, -0.004), 'residuo negativo en la diferencia no acreditada');
    end;

    [Test]
    procedure OnlyDatedSignedEvidenceSupportsCost()
    var
        Review: Record "BP Cost Close Review";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        SupportedCost: Decimal;
    begin
        if RuleMgt.GetSupportedCost(Review, 0, 20261207D, SupportedCost) then
            Error(UnexpectedEvidenceErr, 'sin evidencia aunque el coste sea cero');
        Review."Evidence Reference" := 'PRUEBA-ABONO';
        Review."Evidence Date" := 20261208D;
        Review."Supported Cost (LCY)" := -2000;
        if RuleMgt.GetSupportedCost(Review, -2000, 20261207D, SupportedCost) then
            Error(UnexpectedEvidenceErr, 'fecha posterior al corte');
        if not RuleMgt.GetSupportedCost(Review, -2000, 20261208D, SupportedCost) then
            Error(MissingEvidenceErr);
        AssertAmount(-2000, SupportedCost, 'abono acreditado el mismo día del corte inclusivo');

        Review."Supported Cost (LCY)" := 2000;
        if RuleMgt.GetSupportedCost(Review, -2000, 20261208D, SupportedCost) then
            Error(UnexpectedEvidenceErr, 'signo incorrecto');
        Review."Supported Cost (LCY)" := -3000;
        if RuleMgt.GetSupportedCost(Review, -2000, 20261208D, SupportedCost) then
            Error(UnexpectedEvidenceErr, 'importe mayor que el abono');
        Review."Supported Cost (LCY)" := 4000;
        if not RuleMgt.GetSupportedCost(Review, 65000, 20261208D, SupportedCost) then
            Error(MissingEvidenceErr);
        AssertAmount(4000, SupportedCost, 'evidencia parcial de un gasto');
        Review."Related Vendor" := true;
        Review."Related Vendor Reason" := 'Referencia de prueba';
        if not RuleMgt.GetSupportedCost(Review, 65000, 20261208D, SupportedCost) then
            Error(MissingEvidenceErr);
        AssertAmount(4000, SupportedCost, 'la marca no cambia el coste respaldado');
        Review.Excluded := true;
        if RuleMgt.GetSupportedCost(Review, 65000, 20261208D, SupportedCost) then
            Error(UnexpectedEvidenceErr, 'movimiento excluido');
        AssertAmount(0, SupportedCost, 'la exclusión no aporta coste');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure ProjectLimitSupersedesOnlyTheSameTargetInItsOwnProjectAndValidity()
    var
        CompanyRule: Record "BP Cost Close Rule";
        OtherTargetRule: Record "BP Cost Close Rule";
        PilotRule: Record "BP Cost Close Rule";
        Candidates: Record "BP Cost Close Rule";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        CompanyId: Guid;
        PilotId: Guid;
        OtherProjectId: Guid;
        ChapterCode: Code[20];
    begin
        PilotId := CreateGuid();
        OtherProjectId := CreateGuid();
        ChapterCode := NewTestChapterCode();
        InsertLimitFixture(CompanyRule, ChapterCode + '-C', ChapterCode, 'P1', CompanyId, 20261201D, 0D);
        InsertLimitFixture(OtherTargetRule, ChapterCode + '-O', ChapterCode, 'P2', CompanyId, 20261201D, 0D);
        InsertLimitFixture(PilotRule, ChapterCode + '-P', ChapterCode, 'P1', PilotId, 20261207D, 20261207D);

        if RuleMgt.IsEffectiveRule(CompanyRule, PilotId, 20261207D) then
            Error(ScopeErr, 'se aplica un límite de empresa sustituido');
        if not RuleMgt.IsEffectiveRule(OtherTargetRule, PilotId, 20261207D) then
            Error(ScopeErr, 'se pierde un límite de empresa sobre otra partida');
        if not RuleMgt.IsEffectiveRule(PilotRule, PilotId, 20261207D) then
            Error(ScopeErr, 'no se aplica el límite piloto en su proyecto');
        if RuleMgt.IsEffectiveRule(PilotRule, OtherProjectId, 20261207D) then
            Error(ScopeErr, 'el límite piloto se aplica a otro proyecto');
        if not RuleMgt.IsEffectiveRule(CompanyRule, OtherProjectId, 20261207D) or
           not RuleMgt.IsEffectiveRule(CompanyRule, PilotId, 20261206D) or
           not RuleMgt.IsEffectiveRule(CompanyRule, PilotId, 20261208D)
        then
            Error(ScopeErr, 'se pierde el límite de empresa sin una sustitución vigente');

        Candidates.SetRange("Target Chapter Code", ChapterCode);
        RuleMgt.SetRuleCandidateFilters(Candidates, PilotId, 20261207D);
        AssertAmount(3, Candidates.Count(), 'candidatos de empresa y del piloto');
        RuleMgt.SetRuleCandidateFilters(Candidates, OtherProjectId, 20261207D);
        AssertAmount(2, Candidates.Count(), 'solo candidatos de empresa para otro proyecto');
        RuleMgt.SetRuleCandidateFilters(Candidates, CompanyId, 20261207D);
        AssertAmount(2, Candidates.Count(), 'ámbito vacío solo lee reglas de empresa');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure DateRuleUsesProjectBeforeCompanyAndItemBeforeChapter()
    var
        Rule: Record "BP Cost Close Date Rule";
        Item: Record "BP Cost Close Item";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
        CompanyId: Guid;
        PilotId: Guid;
        OtherProjectId: Guid;
        ChapterCode: Code[20];
    begin
        PilotId := CreateGuid();
        OtherProjectId := CreateGuid();
        ChapterCode := NewTestChapterCode();
        InsertDateFixture(ChapterCode + '-CI', ChapterCode, 'P1', CompanyId, 20261201D);
        InsertDateFixture(ChapterCode + '-CC', ChapterCode, '', CompanyId, 20261201D);
        InsertDateFixture(ChapterCode + '-PC', ChapterCode, '', PilotId, 20261207D);
        InsertDateFixture(ChapterCode + '-PI', ChapterCode, 'P2', PilotId, 20261207D);

        Item."Chapter Code" := ChapterCode;
        Item."Item Code" := 'P1';
        AssertDateRule(Item, PilotId, 20261207D, ChapterCode + '-PC');
        AssertDateRule(Item, PilotId, 20261206D, ChapterCode + '-CI');
        AssertDateRule(Item, OtherProjectId, 20261207D, ChapterCode + '-CI');
        AssertDateRule(Item, CompanyId, 20261207D, ChapterCode + '-CI');
        Item."Item Code" := 'P2';
        AssertDateRule(Item, PilotId, 20261207D, ChapterCode + '-PI');
        AssertDateRule(Item, OtherProjectId, 20261207D, ChapterCode + '-CC');

        Rule.SetRange("Source Chapter", ChapterCode);
        DateRuleMgt.SetRuleCandidateFilters(Rule, OtherProjectId, 20261207D);
        AssertAmount(2, Rule.Count(), 'reglas de fecha candidatas de empresa para otro proyecto');
    end;

    local procedure InsertLimitFixture(var Rule: Record "BP Cost Close Rule"; RuleCode: Code[20]; ChapterCode: Code[20]; ItemCode: Code[20]; ProjectId: Guid; ValidFrom: Date; ValidTo: Date)
    begin
        Rule.Init();
        Rule.Code := RuleCode;
        Rule.Active := true;
        Rule."Scope Project Id" := ProjectId;
        Rule."Target Chapter Code" := ChapterCode;
        Rule."Target Item Code" := ItemCode;
        Rule."Valid From" := ValidFrom;
        Rule."Valid To" := ValidTo;
        Rule.Insert(false); // Fixture for selection; independent of the activation catalogue and base.
    end;

    local procedure InsertDateFixture(RuleCode: Code[20]; ChapterCode: Code[20]; ItemCode: Code[20]; ProjectId: Guid; ValidFrom: Date)
    var
        Rule: Record "BP Cost Close Date Rule";
    begin
        Rule.Init();
        Rule.Code := RuleCode;
        Rule.Active := true;
        Rule."Scope Project Id" := ProjectId;
        Rule."Source Chapter" := ChapterCode;
        Rule."Source Item" := ItemCode;
        Rule."Valid From" := ValidFrom;
        Rule.Insert(false); // Fixture for selection; independent of the activation catalogue.
    end;

    local procedure AssertDateRule(Item: Record "BP Cost Close Item"; ProjectId: Guid; CutOffDate: Date; ExpectedCode: Code[20])
    var
        Rule: Record "BP Cost Close Date Rule";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
    begin
        if not DateRuleMgt.FindRule(Item, ProjectId, CutOffDate, Rule) then
            Error(DateRuleErr, ExpectedCode, '');
        if Rule.Code <> ExpectedCode then
            Error(DateRuleErr, ExpectedCode, Rule.Code);
    end;

    local procedure NewTestChapterCode(): Code[20]
    begin
        exit(CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 16));
    end;

    local procedure AssertAmount(Expected: Decimal; Actual: Decimal; Context: Text)
    begin
        if Actual <> Expected then
            Error(AmountErr, Context, Expected, Actual);
    end;

    var
        AmountErr: Label '%1: se esperaba %2, pero se obtuvo %3.', Comment = '%1 = caso de prueba, %2 = valor esperado, %3 = valor obtenido';
        UnexpectedEvidenceErr: Label 'No debería admitirse la evidencia: %1.', Comment = '%1 = motivo por el que no debe admitirse';
        MissingEvidenceErr: Label 'Debería admitirse la evidencia válida al corte.';
        ScopeErr: Label 'Ámbito inesperado: %1.', Comment = '%1 = resultado inesperado';
        DateRuleErr: Label 'Se esperaba seleccionar la regla de fecha %1, pero se obtuvo %2.', Comment = '%1 = código esperado; %2 = código obtenido';
}
