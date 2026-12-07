namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;

codeunit 50415 "BP Cost Close Rule Mgt."
{
    Access = Internal;

    procedure BuildAnalysis(var Summary: Record "BP Cost Close Summary"; CostCloseCase: Record "BP Cost Close Case")
    begin
        CollectCosts(Summary, CostCloseCase);
        FinalizeCosts(Summary);
        ApplyRules(Summary, CostCloseCase."Project Id", CostCloseCase."Cut-off Date");
        Summary.Reset();
        if Summary.FindFirst() then;
    end;

    local procedure CollectCosts(var Summary: Record "BP Cost Close Summary"; CostCloseCase: Record "BP Cost Close Case")
    var
        Item: Record "BP Cost Close Item";
        MappedItem: Record "BP Cost Close Item";
        Review: Record "BP Cost Close Review";
        ProjectEntry: Record "Job Ledger Entry";
        CostClose: Codeunit "BP Cost Close Mgt.";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
        PreviousTaskNo: Code[20];
        DateTrace: Text[250];
        SupportedCost: Decimal;
        FirstEntry: Boolean;
        HasEvidence: Boolean;
    begin
        CostClose.SetSourceFilters(ProjectEntry, CostCloseCase);
        Summary.Reset();
        Summary.DeleteAll();

        ProjectEntry.SetCurrentKey("Job No.", "Job Task No.");
        ProjectEntry.SetLoadFields("Entry No.", "Job No.", "Job Task No.", "Posting Date", "Document No.", "Document Line No.", "Total Cost (LCY)");
        Review.SetLoadFields("Supported Cost (LCY)", "Evidence Date", "Evidence Reference", Excluded);
        FirstEntry := true;
        if ProjectEntry.FindSet() then
            repeat
                if FirstEntry or (PreviousTaskNo <> ProjectEntry."Job Task No.") then begin
                    CostClose.ResolveItem(ProjectEntry, MappedItem);
                    PreviousTaskNo := ProjectEntry."Job Task No.";
                    FirstEntry := false;
                end;

                Item := MappedItem;
                DateRuleMgt.Reclassify(ProjectEntry, CostCloseCase, Item, DateTrace);
                SupportedCost := 0;
                HasEvidence := false;
                if Item."Item Code" <> '' then
                    if Review.Get(ProjectEntry."Entry No.") then
                        HasEvidence := GetSupportedCost(Review, ProjectEntry."Total Cost (LCY)", CostCloseCase."Cut-off Date", SupportedCost);
                AddCost(Summary, Item, ProjectEntry."Total Cost (LCY)", SupportedCost, HasEvidence);
            until ProjectEntry.Next() = 0;
    end;

    internal procedure GetSupportedCost(Review: Record "BP Cost Close Review"; PostedCost: Decimal; CutOffDate: Date; var SupportedCost: Decimal): Boolean
    begin
        SupportedCost := 0;
        if Review.Excluded or (Review."Evidence Date" = 0D) or (Review."Evidence Date" > CutOffDate) or
           (Review."Evidence Reference".Trim() = '')
        then
            exit(false);
        if PostedCost >= 0 then begin
            if (Review."Supported Cost (LCY)" < 0) or (Review."Supported Cost (LCY)" > PostedCost) then
                exit(false);
        end else
            if (Review."Supported Cost (LCY)" < PostedCost) or (Review."Supported Cost (LCY)" > 0) then
                exit(false);
        SupportedCost := Review."Supported Cost (LCY)";
        exit(true);
    end;

    local procedure AddCost(var Summary: Record "BP Cost Close Summary"; Item: Record "BP Cost Close Item"; PostedCost: Decimal; SupportedCost: Decimal; HasEvidence: Boolean)
    begin
        if not Summary.Get(Item."Chapter Code", Item."Item Code") then begin
            Summary.Init();
            Summary."Chapter Code" := Item."Chapter Code";
            Summary."Item Code" := Item."Item Code";
            Summary.Description := Item.Description;
            Summary.Insert();
        end;

        Summary."Posted Cost (LCY)" += PostedCost;
        Summary."Supported Cost (LCY)" += SupportedCost;
        Summary."Entry Count" += 1;
        if not HasEvidence or (SupportedCost <> PostedCost) then
            Summary."Pending Entry Count" += 1;
        Summary.Modify();
    end;

    local procedure FinalizeCosts(var Summary: Record "BP Cost Close Summary")
    var
        RawPendingCost: Decimal;
        RoundedPendingCost: Decimal;
        PendingTotal: Decimal;
        SupportedTotal: Decimal;
        Residual: Decimal;
    begin
        Summary.CalcSums("Posted Cost (LCY)", "Supported Cost (LCY)");
        Residual := GetPendingRoundingResidual(Summary."Posted Cost (LCY)", Summary."Supported Cost (LCY)");
        if Summary.FindSet() then
            repeat
                RawPendingCost := Summary."Posted Cost (LCY)" - Summary."Supported Cost (LCY)";
                RoundedPendingCost := RoundIncrement(PendingTotal, RawPendingCost);
                // Apply the one-cent reconciliation only to an uncredited amount, without reversing its sign.
                if ((Residual > 0) and ((RawPendingCost > 0) or (RoundedPendingCost < 0))) or
                   ((Residual < 0) and ((RawPendingCost < 0) or (RoundedPendingCost > 0)))
                then begin
                    RoundedPendingCost += Residual;
                    Residual := 0;
                end;
                Summary."Supported Cost (LCY)" := RoundIncrement(SupportedTotal, Summary."Supported Cost (LCY)");
                Summary."Posted Cost (LCY)" := Summary."Supported Cost (LCY)" + RoundedPendingCost;
                Summary."Eligible Cost (LCY)" := Summary."Supported Cost (LCY)";
                if Summary."Item Code" = '' then
                    Summary."Rule Trace" := UnmappedLbl
                else
                    Summary."Rule Trace" := NoLimitLbl;
                Summary.Modify();
            until Summary.Next() = 0;
    end;

    internal procedure GetPendingRoundingResidual(PostedTotal: Decimal; SupportedTotal: Decimal): Decimal
    begin
        exit(Round(PostedTotal, 0.01, '=') - Round(SupportedTotal, 0.01, '=') - Round(PostedTotal - SupportedTotal, 0.01, '='));
    end;

    internal procedure RoundIncrement(var RunningTotal: Decimal; Amount: Decimal): Decimal
    var
        PreviousRoundedTotal: Decimal;
    begin
        // Keep displayed subtotals reconciled to the rounded global total, even for sub-cent source amounts.
        PreviousRoundedTotal := Round(RunningTotal, 0.01, '=');
        RunningTotal += Amount;
        exit(Round(RunningTotal, 0.01, '=') - PreviousRoundedTotal);
    end;

    local procedure ApplyRules(var Summary: Record "BP Cost Close Summary"; ProjectId: Guid; CutOffDate: Date)
    var
        Rule: Record "BP Cost Close Rule";
    begin
        Rule.SetCurrentKey(Active, Priority, Code);
        SetRuleCandidateFilters(Rule, ProjectId, CutOffDate);
        if Rule.FindSet() then
            repeat
                if IsEffectiveRule(Rule, ProjectId, CutOffDate) then
                    ApplyRule(Summary, Rule);
            until Rule.Next() = 0;
    end;

    internal procedure SetRuleCandidateFilters(var Rule: Record "BP Cost Close Rule"; ProjectId: Guid; CutOffDate: Date)
    var
        CompanyScopeId: Guid;
    begin
        Rule.SetRange(Active, true);
        Rule.SetRange("Valid From", 0D, CutOffDate);
        Rule.SetFilter("Valid To", '%1|>=%2', 0D, CutOffDate);
        if IsNullGuid(ProjectId) then
            Rule.SetRange("Scope Project Id", CompanyScopeId)
        else
            Rule.SetFilter("Scope Project Id", '%1|%2', CompanyScopeId, ProjectId);
    end;

    internal procedure IsEffectiveRule(Rule: Record "BP Cost Close Rule"; ProjectId: Guid; CutOffDate: Date): Boolean
    var
        ProjectRule: Record "BP Cost Close Rule";
    begin
        if not Rule.Active or (Rule."Valid From" > CutOffDate) or ((Rule."Valid To" <> 0D) and (Rule."Valid To" < CutOffDate)) then
            exit(false);
        if not IsNullGuid(Rule."Scope Project Id") then
            exit(Rule."Scope Project Id" = ProjectId);
        if IsNullGuid(ProjectId) then
            exit(true);

        SetRuleCandidateFilters(ProjectRule, ProjectId, CutOffDate);
        ProjectRule.SetRange("Scope Project Id", ProjectId);
        ProjectRule.SetRange("Target Chapter Code", Rule."Target Chapter Code");
        ProjectRule.SetRange("Target Item Code", Rule."Target Item Code");
        exit(ProjectRule.IsEmpty());
    end;

    local procedure ApplyRule(var Summary: Record "BP Cost Close Summary"; Rule: Record "BP Cost Close Rule")
    var
        Target: Record "BP Cost Close Summary";
        BaseAmount: Decimal;
        TargetNet: Decimal;
        TargetPositiveTotal: Decimal;
        Cap: Decimal;
        Excess: Decimal;
        RunningPositive: Decimal;
        AllocatedExcess: Decimal;
        Trace: Text[250];
    begin
        Target.Copy(Summary, true);
        FilterSelection(Target, Rule."Target Chapter Code", Rule."Target Item Code");
        if not Target.FindSet() then
            exit;
        repeat
            TargetNet += Target."Supported Cost (LCY)";
            if Target."Supported Cost (LCY)" > 0 then
                TargetPositiveTotal += Target."Supported Cost (LCY)";
        until Target.Next() = 0;

        if GetBaseAmount(Summary, Rule, BaseAmount) then begin
            Cap := CalculateCap(BaseAmount, Rule."Limit Percent");
            Excess := CalculateExcess(TargetNet, Cap);
            Trace := FormatTrace(Rule, BaseAmount, Cap);
        end else
            Trace := CopyStr(StrSubstNo(MissingBaseLbl, Rule.Code, FormatScope(Rule."Scope Project Id")), 1, MaxStrLen(Trace));

        if Target.FindSet() then
            repeat
                Target."Excess (LCY)" := AllocateExcess(Target."Supported Cost (LCY)", TargetPositiveTotal, Excess, RunningPositive, AllocatedExcess);
                Target."Eligible Cost (LCY)" := Target."Supported Cost (LCY)" - Target."Excess (LCY)";
                if Target."Item Code" <> '' then
                    Target."Rule Trace" := Trace;
                Target.Modify();
            until Target.Next() = 0;
    end;

    local procedure GetBaseAmount(var Summary: Record "BP Cost Close Summary"; Rule: Record "BP Cost Close Rule"; var BaseAmount: Decimal): Boolean
    var
        RuleBase: Record "BP Cost Close Rule Base";
        BaseSummary: Record "BP Cost Close Summary";
    begin
        RuleBase.SetRange("Rule Code", Rule.Code);
        if not RuleBase.FindSet() then
            exit(false);

        BaseSummary.Copy(Summary, true);
        BaseAmount := 0;
        repeat
            FilterSelection(BaseSummary, RuleBase."Base Chapter Code", RuleBase."Base Item Code");
            BaseSummary.CalcSums("Supported Cost (LCY)");
            BaseAmount += BaseSummary."Supported Cost (LCY)";
        until RuleBase.Next() = 0;
        exit(true);
    end;

    local procedure FilterSelection(var Summary: Record "BP Cost Close Summary"; ChapterCode: Code[20]; ItemCode: Code[20])
    begin
        Summary.Reset();
        Summary.SetRange("Chapter Code", ChapterCode);
        if ItemCode <> '' then
            Summary.SetRange("Item Code", ItemCode);
    end;

    internal procedure CalculateCap(BaseAmount: Decimal; LimitPercent: Decimal): Decimal
    begin
        if BaseAmount <= 0 then
            exit(0);
        exit(Round(BaseAmount * LimitPercent / 100, 0.01, '='));
    end;

    internal procedure CalculateExcess(TargetNet: Decimal; Cap: Decimal): Decimal
    begin
        if TargetNet <= Cap then
            exit(0);
        exit(TargetNet - Cap);
    end;

    internal procedure AllocateExcess(SupportedCost: Decimal; PositiveTotal: Decimal; Excess: Decimal; var RunningPositive: Decimal; var AllocatedExcess: Decimal): Decimal
    var
        RoundedAllocation: Decimal;
        PreviousAllocation: Decimal;
    begin
        if (SupportedCost <= 0) or (Excess = 0) then
            exit(0);

        // Credits reduce net target cost. Allocate excess only to positive balances, at a cent per increment.
        RunningPositive += SupportedCost;
        PreviousAllocation := AllocatedExcess;
        if RunningPositive = PositiveTotal then
            RoundedAllocation := Excess
        else
            RoundedAllocation := Round(Excess * (RunningPositive / PositiveTotal), 0.01, '=');
        AllocatedExcess := RoundedAllocation;
        exit(RoundedAllocation - PreviousAllocation);
    end;

    local procedure FormatTrace(Rule: Record "BP Cost Close Rule"; BaseAmount: Decimal; Cap: Decimal): Text[250]
    var
        ValidToText: Text;
        Trace: Text[250];
    begin
        ValidToText := NoEndDateLbl;
        if Rule."Valid To" <> 0D then
            ValidToText := Format(Rule."Valid To", 0, 9);
        Trace := CopyStr(StrSubstNo(RuleTraceLbl, Rule.Code, FormatScope(Rule."Scope Project Id"), Rule.Priority, Format(Rule."Valid From", 0, 9), ValidToText,
            Format(Rule."Limit Percent", 0, 9), Format(BaseAmount, 0, 9), Format(Cap, 0, 9), Rule.Source), 1, MaxStrLen(Trace));
        exit(Trace);
    end;

    local procedure FormatScope(ProjectId: Guid): Text
    begin
        if IsNullGuid(ProjectId) then
            exit(CompanyScopeLbl);
        exit(ProjectScopeLbl);
    end;

    var
        UnmappedLbl: Label 'Sin equivalencia: no computable. Pendiente de asignar partida y revisar la evidencia.';
        NoLimitLbl: Label 'Estimación sin límite configurado para la partida al corte. No contempla ámbitos especiales pendientes de validación.';
        MissingBaseLbl: Label 'Estimación sin límite: la regla %1 (%2) no tiene base configurada.', Comment = '%1 = código de la regla; %2 = ámbito';
        NoEndDateLbl: Label 'sin fin';
        CompanyScopeLbl: Label 'empresa';
        ProjectScopeLbl: Label 'proyecto';
        RuleTraceLbl: Label '%1 (%2; p. %3; %4 a %5): %6 % de %7; tope %8. Fuente: %9', Comment = '%1 = versión, %2 = ámbito, %3 = prioridad, %4 = inicio de vigencia, %5 = fin de vigencia, %6 = porcentaje, %7 = importe de la base, %8 = tope, %9 = fuente';
}
