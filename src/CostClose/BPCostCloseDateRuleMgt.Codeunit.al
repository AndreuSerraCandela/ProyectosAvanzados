namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;
using Microsoft.Purchases.Payables;

codeunit 50430 "BP Cost Close Date Rule Mgt."
{
    Access = Internal;

    internal procedure Reclassify(ProjectEntry: Record "Job Ledger Entry"; CostCloseCase: Record "BP Cost Close Case"; var Item: Record "BP Cost Close Item"; var Trace: Text[250])
    var
        Rule: Record "BP Cost Close Date Rule";
        Target: Record "BP Cost Close Item";
        FirstDate: Date;
        LastDate: Date;
        ExpenseDate: Date;
        Scope: Text;
        InsideWindow: Boolean;
    begin
        Clear(Trace);
        if (Item."Chapter Code" = '') or (Item."Item Code" = '') then
            exit;
        if not FindRule(Item, CostCloseCase."Project Id", CostCloseCase."Cut-off Date", Rule) then
            exit;

        Scope := CompanyScopeLbl;
        if not IsNullGuid(Rule."Scope Project Id") then
            Scope := ProjectScopeLbl;
        if Rule."Keep Item" then begin
            Trace := CopyStr(StrSubstNo(KeptLbl, Rule.Code, Scope, Rule.Source), 1, MaxStrLen(Trace));
            exit;
        end;

        ExpenseDate := GetExpenseDate(ProjectEntry, Rule."Use Document Date");
        FirstDate := GetBound(CostCloseCase, Rule."From Anchor", Rule."From Offset");
        LastDate := GetBound(CostCloseCase, Rule."To Anchor", Rule."To Offset");
        if (ExpenseDate = 0D) or (ExpenseDate > CostCloseCase."Cut-off Date") or
           ((Rule."From Anchor" <> Rule."From Anchor"::None) and (FirstDate = 0D)) or
           ((Rule."To Anchor" <> Rule."To Anchor"::None) and (LastDate = 0D)) or
           ((FirstDate <> 0D) and (LastDate <> 0D) and (FirstDate > LastDate))
        then begin
            Clear(Item);
            Item.Description := PendingLbl;
            Trace := CopyStr(StrSubstNo(DateMissingLbl, Rule.Code, Scope, Rule.Source), 1, MaxStrLen(Trace));
            exit;
        end;

        InsideWindow := ((FirstDate = 0D) or (ExpenseDate >= FirstDate)) and
            ((LastDate = 0D) or (ExpenseDate <= LastDate));
        if InsideWindow <> Rule."Match Inside" then begin
            Trace := CopyStr(StrSubstNo(NoMatchLbl, Rule.Code, Scope, ExpenseDate, Rule.Source), 1, MaxStrLen(Trace));
            exit;
        end;

        if not Target.Get(Rule."Target Chapter", Rule."Target Item") then begin
            Clear(Item);
            Item.Description := PendingLbl;
            Trace := CopyStr(StrSubstNo(TargetMissingLbl, Rule.Code, Scope, Rule.Source), 1, MaxStrLen(Trace));
            exit;
        end;
        Trace := CopyStr(StrSubstNo(MovedLbl, Rule.Code, Scope, Item."Chapter Code", Item."Item Code", ExpenseDate, Rule.Source), 1, MaxStrLen(Trace));
        Item := Target;
    end;

    internal procedure SetRuleCandidateFilters(var Rule: Record "BP Cost Close Date Rule"; ProjectId: Guid; CutOffDate: Date)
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

    internal procedure FindRule(Item: Record "BP Cost Close Item"; ProjectId: Guid; CutOffDate: Date; var Rule: Record "BP Cost Close Date Rule"): Boolean
    var
        CompanyScopeId: Guid;
    begin
        Rule.SetCurrentKey("Source Chapter", "Source Item", Active, "Valid From");
        Rule.SetRange("Source Chapter", Item."Chapter Code");
        SetRuleCandidateFilters(Rule, ProjectId, CutOffDate);
        // Scope wins first. Within each scope an item rule wins over its chapter.
        if not IsNullGuid(ProjectId) then begin
            Rule.SetRange("Scope Project Id", ProjectId);
            if FindMostSpecificRule(Rule, Item."Item Code") then
                exit(true);
        end;

        Rule.SetRange("Scope Project Id", CompanyScopeId);
        exit(FindMostSpecificRule(Rule, Item."Item Code"));
    end;

    local procedure FindMostSpecificRule(var Rule: Record "BP Cost Close Date Rule"; ItemCode: Code[20]): Boolean
    begin
        Rule.SetRange("Source Item", ItemCode);
        if Rule.FindFirst() then
            exit(true);
        Rule.SetRange("Source Item", '');
        exit(Rule.FindFirst());
    end;

    local procedure GetExpenseDate(ProjectEntry: Record "Job Ledger Entry"; UseDocumentDate: Boolean): Date
    var
        VendorEntry: Record "Vendor Ledger Entry";
        BalanceMgt: Codeunit "BP Cost Close Balance Mgt.";
    begin
        if not UseDocumentDate then
            exit(ProjectEntry."Posting Date");
        if BalanceMgt.ResolveVendorEntry(ProjectEntry, VendorEntry) = 0 then
            exit(0D);
        exit(VendorEntry."Document Date");
    end;

    local procedure GetBound(CostCloseCase: Record "BP Cost Close Case"; Anchor: Enum "BP Cost Close Date Anchor"; Offset: DateFormula): Date
    var
        AnchorDate: Date;
    begin
        case Anchor of
            Anchor::"Shooting Start":
                AnchorDate := CostCloseCase."Shooting Start Date";
            Anchor::"Shooting End":
                AnchorDate := CostCloseCase."Shooting End Date";
            Anchor::Classification:
                AnchorDate := CostCloseCase."Classification Request Date";
        end;
        if (AnchorDate = 0D) or (Format(Offset) = '') then
            exit(AnchorDate);
        exit(CalcDate(Offset, AnchorDate));
    end;

    var
        PendingLbl: Label 'Sin equivalencia';
        CompanyScopeLbl: Label 'empresa';
        ProjectScopeLbl: Label 'proyecto';
        KeptLbl: Label 'Regla %1 (%2): excepción, se conserva la partida. %3', Comment = '%1 = código de la regla; %2 = ámbito; %3 = fuente';
        DateMissingLbl: Label 'Regla %1 (%2) pendiente: falta la fecha de gasto o un intervalo válido. %3', Comment = '%1 = código de la regla; %2 = ámbito; %3 = fuente';
        TargetMissingLbl: Label 'Regla %1 (%2) pendiente: falta la partida de destino. %3', Comment = '%1 = código de la regla; %2 = ámbito; %3 = fuente';
        NoMatchLbl: Label 'Regla %1 (%2): el gasto del %3 no cumple el intervalo configurado; se conserva la partida. %4', Comment = '%1 = código de la regla; %2 = ámbito; %3 = fecha de gasto; %4 = fuente';
        MovedLbl: Label 'Regla %1 (%2): reclasificado desde %3 / %4 (fecha %5). %6', Comment = '%1 = código de regla, %2 = ámbito, %3 = capítulo de origen, %4 = partida de origen, %5 = fecha de gasto, %6 = fuente';
}
