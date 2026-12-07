namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Projects.Project.Ledger;
using Microsoft.Purchases.History;
using Microsoft.Purchases.Payables;

codeunit 50420 "BP Cost Close Revision Mgt."
{
    Access = Internal;
    Permissions =
        tabledata "BP Cost Close Revision" = i,
        tabledata "BP Cost Close Revision Line" = i,
        tabledata "BP Cost Close Revision Total" = i,
        tabledata "BP Cost Close Revision Doc." = i,
        tabledata "BP Cost Close Revision Appl." = i,
        tabledata "BP Cost Close Revision Rule" = i,
        tabledata "BP Cost Close Revision Date" = i;

    [CommitBehavior(CommitBehavior::Error)]
    procedure CreateRevision(CostCloseCase: Record "BP Cost Close Case")
    var
        LockedCase: Record "BP Cost Close Case";
        Revision: Record "BP Cost Close Revision";
        CostClose: Codeunit "BP Cost Close Mgt.";
        TempLine: Record "BP Cost Close Revision Line" temporary;
        TempRule: Record "BP Cost Close Revision Rule" temporary;
        TempDateRule: Record "BP Cost Close Revision Date" temporary;
        DetailTotals: Record "BP Cost Close Summary";
        Analysis: Record "BP Cost Close Summary";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
    begin
        CostClose.CheckEnabled();
        // The case row is the serialization point for all revisions of this project.
        LockedCase.ReadIsolation := IsolationLevel::UpdLock;
        LockedCase.Get(CostCloseCase."Project Id");
        LockedCase.TestField("Cut-off Date");
        if LockedCase."Workflow State" = LockedCase."Workflow State"::Resolved then
            Error(ResolvedErr);
        InitializeRevision(Revision, LockedCase);
        LockRuleConfiguration();
        CaptureRules(Revision, TempRule);
        CaptureDateRules(Revision, TempDateRule);
        CaptureEntries(Revision, LockedCase, TempLine, DetailTotals);
        RuleMgt.BuildAnalysis(Analysis, LockedCase);
        PersistVerifiedRules(Revision, TempRule);
        PersistVerifiedDateRules(Revision, TempDateRule);
        VerifyAndCaptureTotals(Revision, DetailTotals, Analysis);
        PersistDetail(TempLine, DetailTotals, Analysis);
        // Children can only be inserted before the header seals the snapshot.
        Revision.Insert(true);
    end;

    local procedure InitializeRevision(var Revision: Record "BP Cost Close Revision"; var LockedCase: Record "BP Cost Close Case")
    var
        PreviousRevision: Record "BP Cost Close Revision";
        GLSetup: Record "General Ledger Setup";
    begin
        PreviousRevision.ReadIsolation := IsolationLevel::ReadCommitted;
        PreviousRevision.SetRange("Project Id", LockedCase."Project Id");
        Revision.Init();
        Revision."Project Id" := LockedCase."Project Id";
        Revision."Revision No." := 1;
        if PreviousRevision.FindLast() then
            Revision."Revision No." := PreviousRevision."Revision No." + 1;
        LockedCase.CalcFields("Project No.", "Project Description");
        Revision."Project No." := LockedCase."Project No.";
        Revision."Project Description" := LockedCase."Project Description";
        Revision."Cut-off Date" := LockedCase."Cut-off Date";
        Revision."Shooting Start Date" := LockedCase."Shooting Start Date";
        Revision."Shooting End Date" := LockedCase."Shooting End Date";
        Revision."Classification Request Date" := LockedCase."Classification Request Date";
        Revision."Classification Date" := LockedCase."Classification Date";
        Revision."Nationality Date" := LockedCase."Nationality Date";
        Revision."Deadline Start Date" := LockedCase."Deadline Start Date";
        Revision."Deadline Formula" := LockedCase."Deadline Formula";
        Revision."Deadline Reference" := LockedCase."Deadline Reference";
        Revision."Deadline Date" := LockedCase.GetDeadlineDate();
        Revision."Extended Evidence" := true;
        Revision."Frozen At" := CurrentDateTime();
        Revision."Frozen By" := CopyStr(UserId(), 1, MaxStrLen(Revision."Frozen By"));
        Revision."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Revision."Company Name"));
        if GLSetup.Get() then
            Revision."Currency Code" := GLSetup."LCY Code";
    end;

    local procedure CaptureEntries(Revision: Record "BP Cost Close Revision"; CostCloseCase: Record "BP Cost Close Case"; var TempLine: Record "BP Cost Close Revision Line" temporary; var DetailTotals: Record "BP Cost Close Summary")
    var
        ProjectEntry: Record "Job Ledger Entry";
        Item: Record "BP Cost Close Item";
        VendorEntry: Record "Vendor Ledger Entry";
        CostClose: Codeunit "BP Cost Close Mgt.";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
    begin
        ProjectEntry.ReadIsolation := IsolationLevel::RepeatableRead;
        CostClose.SetSourceFilters(ProjectEntry, CostCloseCase);
        if ProjectEntry.FindSet() then
            repeat
                TempLine.Init();
                TempLine."Project Id" := Revision."Project Id";
                TempLine."Revision No." := Revision."Revision No.";
                TempLine."Project Entry No." := ProjectEntry."Entry No.";
                TempLine."Job Task No." := ProjectEntry."Job Task No.";
                TempLine."Document No." := ProjectEntry."Document No.";
                TempLine."Document Line No." := ProjectEntry."Document Line No.";
                TempLine."Posting Date" := ProjectEntry."Posting Date";
                TempLine.Description := ProjectEntry.Description;
                TempLine."Source Cost (LCY)" := ProjectEntry."Total Cost (LCY)";
                CostClose.ResolveItem(ProjectEntry, Item);
                DateRuleMgt.Reclassify(ProjectEntry, CostCloseCase, Item, TempLine."Date Rule Trace");
                TempLine."Chapter Code" := Item."Chapter Code";
                TempLine."Item Code" := Item."Item Code";
                TempLine."Item Description" := Item.Description;
                CaptureReview(TempLine, Revision."Cut-off Date");
                if EvidenceMgt.ResolvePurchaseEntry(ProjectEntry, VendorEntry) then
                    if CaptureDocument(Revision, VendorEntry) then
                        TempLine."Vendor Entry No." := VendorEntry."Entry No.";
                TempLine.Insert();
                AccumulateDetail(DetailTotals, TempLine);
            until ProjectEntry.Next() = 0;
    end;

    local procedure CaptureReview(var Line: Record "BP Cost Close Revision Line"; CutOffDate: Date)
    var
        Review: Record "BP Cost Close Review";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
    begin
        Review.ReadIsolation := IsolationLevel::RepeatableRead;
        if not Review.Get(Line."Project Entry No.") then begin
            Line."Evidence Exception" := NoReviewLbl;
            exit;
        end;

        Line."Review Exists" := true;
        Line."Evidence Date" := Review."Evidence Date";
        Line."Review Applies" := Review.AppliesAtCut(CutOffDate);
        if not Line."Review Applies" then begin
            Line."Evidence Exception" := OutsideCutLbl;
            exit;
        end;

        Line."Reviewed Cost (LCY)" := Review."Supported Cost (LCY)";
        Line."Evidence Reference" := Review."Evidence Reference";
        Line."Review Note" := Review."Review Note";
        Line.Excluded := Review.Excluded;
        Line."Related Vendor" := Review."Related Vendor";
        Line."Related Vendor Reason" := Review."Related Vendor Reason";
        if not Line.Excluded and (Line."Item Code" <> '') then
            Line."Evidence Accepted" := RuleMgt.GetSupportedCost(Review, Line."Source Cost (LCY)", CutOffDate, Line."Accepted Cost (LCY)");
        case true of
            Line.Excluded:
                Line."Evidence Exception" := ExcludedLbl;
            Line."Item Code" = '':
                Line."Evidence Exception" := UnmappedLbl;
            not Line."Evidence Accepted" or (Line."Accepted Cost (LCY)" <> Line."Source Cost (LCY)"):
                Line."Evidence Exception" := UnsubstantiatedLbl;
        end;
    end;

    local procedure PersistDetail(var TempLine: Record "BP Cost Close Revision Line" temporary; var DetailTotals: Record "BP Cost Close Summary"; var Analysis: Record "BP Cost Close Summary")
    var
        Line: Record "BP Cost Close Revision Line";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        RunningPendingCost: Decimal;
        RunningSupportedCost: Decimal;
        GroupPending: Decimal;
        ExpectedPending: Decimal;
        GroupPostedCheck: Decimal;
        GroupSupportedCheck: Decimal;
        RoundedPending: Decimal;
        RawPending: Decimal;
        Residual: Decimal;
    begin
        // Distribute each verified subtotal over its signed lines and preserve the original amounts.
        TempLine.SetCurrentKey("Project Id", "Revision No.", "Chapter Code", "Item Code", "Project Entry No.");
        if Analysis.FindSet() then
            repeat
                DetailTotals.Get(Analysis."Chapter Code", Analysis."Item Code");
                GroupPending := DetailTotals."Posted Cost (LCY)" - DetailTotals."Supported Cost (LCY)";
                ExpectedPending := Analysis."Posted Cost (LCY)" - Analysis."Supported Cost (LCY)";
                Residual := ExpectedPending - (Round(RunningPendingCost + GroupPending, 0.01, '=') - Round(RunningPendingCost, 0.01, '='));
                GroupPostedCheck := 0;
                GroupSupportedCheck := 0;
                TempLine.SetRange("Chapter Code", Analysis."Chapter Code");
                TempLine.SetRange("Item Code", Analysis."Item Code");
                if TempLine.FindSet() then
                    repeat
                        Line.Init();
                        Line.TransferFields(TempLine);
                        RawPending := Line."Source Cost (LCY)" - Line."Accepted Cost (LCY)";
                        RoundedPending := RuleMgt.RoundIncrement(RunningPendingCost, RawPending);
                        AllocatePendingResidual(RoundedPending, RawPending, Residual);
                        Line."Supported Cost (LCY)" := RuleMgt.RoundIncrement(RunningSupportedCost, Line."Accepted Cost (LCY)");
                        Line."Posted Cost (LCY)" := Line."Supported Cost (LCY)" + RoundedPending;
                        Line.Insert(true);
                        GroupPostedCheck += Line."Posted Cost (LCY)";
                        GroupSupportedCheck += Line."Supported Cost (LCY)";
                    until TempLine.Next() = 0;
                if (GroupPostedCheck <> Analysis."Posted Cost (LCY)") or (GroupSupportedCheck <> Analysis."Supported Cost (LCY)") then
                    Error(InconsistentErr, Analysis."Chapter Code", Analysis."Item Code");
            until Analysis.Next() = 0;
    end;

    local procedure AccumulateDetail(var DetailTotals: Record "BP Cost Close Summary"; Line: Record "BP Cost Close Revision Line")
    begin
        if not DetailTotals.Get(Line."Chapter Code", Line."Item Code") then begin
            DetailTotals.Init();
            DetailTotals."Chapter Code" := Line."Chapter Code";
            DetailTotals."Item Code" := Line."Item Code";
            DetailTotals.Description := Line."Item Description";
            DetailTotals.Insert();
        end;
        if DetailTotals.Description <> Line."Item Description" then
            Error(InconsistentErr, DetailTotals."Chapter Code", DetailTotals."Item Code");
        DetailTotals."Entry Count" += 1;
        DetailTotals."Posted Cost (LCY)" += Line."Source Cost (LCY)";
        DetailTotals."Supported Cost (LCY)" += Line."Accepted Cost (LCY)";
        if not Line."Evidence Accepted" or (Line."Accepted Cost (LCY)" <> Line."Source Cost (LCY)") then
            DetailTotals."Pending Entry Count" += 1;
        DetailTotals.Modify();
    end;

    local procedure VerifyAndCaptureTotals(var Revision: Record "BP Cost Close Revision"; var DetailTotals: Record "BP Cost Close Summary"; var Analysis: Record "BP Cost Close Summary")
    var
        Total: Record "BP Cost Close Revision Total";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
        RunningPending: Decimal;
        RunningSupported: Decimal;
        RawPending: Decimal;
        RoundedPending: Decimal;
        RoundedSupported: Decimal;
        Residual: Decimal;
    begin
        DetailTotals.Reset();
        Analysis.Reset();
        DetailTotals.CalcSums("Posted Cost (LCY)", "Supported Cost (LCY)");
        Residual := RuleMgt.GetPendingRoundingResidual(DetailTotals."Posted Cost (LCY)", DetailTotals."Supported Cost (LCY)");
        if DetailTotals.Count() <> Analysis.Count() then
            Error(InconsistentGroupingErr);
        if Analysis.FindSet() then
            repeat
                if not DetailTotals.Get(Analysis."Chapter Code", Analysis."Item Code") then
                    Error(InconsistentErr, Analysis."Chapter Code", Analysis."Item Code");
                RawPending := DetailTotals."Posted Cost (LCY)" - DetailTotals."Supported Cost (LCY)";
                RoundedPending := RuleMgt.RoundIncrement(RunningPending, RawPending);
                AllocatePendingResidual(RoundedPending, RawPending, Residual);
                RoundedSupported := RuleMgt.RoundIncrement(RunningSupported, DetailTotals."Supported Cost (LCY)");
                if (DetailTotals."Entry Count" <> Analysis."Entry Count") or
                   (DetailTotals."Pending Entry Count" <> Analysis."Pending Entry Count") or
                   (DetailTotals.Description <> Analysis.Description) or
                   ((RoundedPending + RoundedSupported) <> Analysis."Posted Cost (LCY)") or
                   (RoundedSupported <> Analysis."Supported Cost (LCY)") or
                   (Analysis."Eligible Cost (LCY)" + Analysis."Excess (LCY)" <> Analysis."Supported Cost (LCY)")
                then
                    Error(InconsistentErr, Analysis."Chapter Code", Analysis."Item Code");

                Total.Init();
                Total."Project Id" := Revision."Project Id";
                Total."Revision No." := Revision."Revision No.";
                Total."Chapter Code" := Analysis."Chapter Code";
                Total."Item Code" := Analysis."Item Code";
                Total.Description := Analysis.Description;
                Total."Entry Count" := Analysis."Entry Count";
                Total."Pending Entry Count" := Analysis."Pending Entry Count";
                Total."Posted Cost (LCY)" := Analysis."Posted Cost (LCY)";
                Total."Supported Cost (LCY)" := Analysis."Supported Cost (LCY)";
                Total."Excess (LCY)" := Analysis."Excess (LCY)";
                Total."Eligible Cost (LCY)" := Analysis."Eligible Cost (LCY)";
                Total."Rule Trace" := Analysis."Rule Trace";
                Total.Insert(true);
                Revision."Entry Count" += Total."Entry Count";
                Revision."Pending Entry Count" += Total."Pending Entry Count";
                Revision."Posted Cost (LCY)" += Total."Posted Cost (LCY)";
                Revision."Supported Cost (LCY)" += Total."Supported Cost (LCY)";
                Revision."Excess (LCY)" += Total."Excess (LCY)";
                Revision."Eligible Cost (LCY)" += Total."Eligible Cost (LCY)";
            until Analysis.Next() = 0;
    end;

    local procedure AllocatePendingResidual(var RoundedPending: Decimal; RawPending: Decimal; var Residual: Decimal)
    begin
        if ((Residual > 0) and ((RawPending > 0) or (RoundedPending < 0))) or
           ((Residual < 0) and ((RawPending < 0) or (RoundedPending > 0)))
        then begin
            RoundedPending += Residual;
            Residual := 0;
        end;
    end;

    local procedure LockRuleConfiguration()
    var
        Rule: Record "BP Cost Close Rule";
        RuleBase: Record "BP Cost Close Rule Base";
        DateRule: Record "BP Cost Close Date Rule";
    begin
        Rule.LockTable();
        RuleBase.LockTable();
        DateRule.LockTable();
    end;

    local procedure CaptureRules(Revision: Record "BP Cost Close Revision"; var RuleSnapshot: Record "BP Cost Close Revision Rule" temporary)
    var
        Rule: Record "BP Cost Close Rule";
        RuleBase: Record "BP Cost Close Rule Base";
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
    begin
        Rule.SetCurrentKey(Active, Priority, Code);
        RuleMgt.SetRuleCandidateFilters(Rule, Revision."Project Id", Revision."Cut-off Date");
        if Rule.FindSet() then
            repeat
                if RuleMgt.IsEffectiveRule(Rule, Revision."Project Id", Revision."Cut-off Date") then begin
                    RuleBase.SetRange("Rule Code", Rule.Code);
                    if RuleBase.FindSet() then
                        repeat
                            AddLimitRule(Revision, RuleSnapshot, Rule, RuleBase."Base Chapter Code", RuleBase."Base Item Code");
                        until RuleBase.Next() = 0
                    else
                        AddLimitRule(Revision, RuleSnapshot, Rule, '', '');
                end;
            until Rule.Next() = 0;
    end;

    local procedure CaptureDateRules(Revision: Record "BP Cost Close Revision"; var RuleSnapshot: Record "BP Cost Close Revision Date" temporary)
    var
        DateRule: Record "BP Cost Close Date Rule";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
    begin
        DateRuleMgt.SetRuleCandidateFilters(DateRule, Revision."Project Id", Revision."Cut-off Date");
        if DateRule.FindSet() then
            repeat
                RuleSnapshot.Init();
                RuleSnapshot."Project Id" := Revision."Project Id";
                RuleSnapshot."Revision No." := Revision."Revision No.";
                RuleSnapshot."Rule Code" := DateRule.Code;
                RuleSnapshot."Source Chapter Code" := DateRule."Source Chapter";
                RuleSnapshot."Source Item Code" := DateRule."Source Item";
                RuleSnapshot."Valid From" := DateRule."Valid From";
                RuleSnapshot."Valid To" := DateRule."Valid To";
                RuleSnapshot.Source := DateRule.Source;
                RuleSnapshot."Target Chapter Code" := DateRule."Target Chapter";
                RuleSnapshot."Target Item Code" := DateRule."Target Item";
                RuleSnapshot."From Anchor" := CopyStr(Format(DateRule."From Anchor"), 1, MaxStrLen(RuleSnapshot."From Anchor"));
                RuleSnapshot."From Offset" := DateRule."From Offset";
                RuleSnapshot."To Anchor" := CopyStr(Format(DateRule."To Anchor"), 1, MaxStrLen(RuleSnapshot."To Anchor"));
                RuleSnapshot."To Offset" := DateRule."To Offset";
                RuleSnapshot."Match Inside" := DateRule."Match Inside";
                RuleSnapshot."Use Document Date" := DateRule."Use Document Date";
                RuleSnapshot."Keep Item" := DateRule."Keep Item";
                RuleSnapshot."Scope Description" := GetRuleScope(DateRule."Scope Project Id", Revision."Project No.");
                RuleSnapshot.Insert();
            until DateRule.Next() = 0;
    end;

    local procedure AddLimitRule(Revision: Record "BP Cost Close Revision"; var RuleSnapshot: Record "BP Cost Close Revision Rule" temporary; Rule: Record "BP Cost Close Rule"; BaseChapter: Code[20]; BaseItem: Code[20])
    begin
        RuleSnapshot.Init();
        RuleSnapshot."Project Id" := Revision."Project Id";
        RuleSnapshot."Revision No." := Revision."Revision No.";
        RuleSnapshot."Rule Code" := Rule.Code;
        RuleSnapshot."Base Chapter Code" := BaseChapter;
        RuleSnapshot."Base Item Code" := BaseItem;
        RuleSnapshot."Valid From" := Rule."Valid From";
        RuleSnapshot."Valid To" := Rule."Valid To";
        RuleSnapshot.Source := Rule.Source;
        RuleSnapshot."Target Chapter Code" := Rule."Target Chapter Code";
        RuleSnapshot."Target Item Code" := Rule."Target Item Code";
        RuleSnapshot."Limit Percent" := Rule."Limit Percent";
        RuleSnapshot.Priority := Rule.Priority;
        RuleSnapshot."Scope Description" := GetRuleScope(Rule."Scope Project Id", Revision."Project No.");
        RuleSnapshot.Insert();
    end;

    local procedure GetRuleScope(ScopeProjectId: Guid; ProjectNo: Code[20]): Text[50]
    var
        CompanyScopeLbl: Label 'Empresa';
        ProjectScopeLbl: Label 'Proyecto %1', Comment = '%1 = número de proyecto congelado';
    begin
        if IsNullGuid(ScopeProjectId) then
            exit(CompanyScopeLbl);
        exit(CopyStr(StrSubstNo(ProjectScopeLbl, ProjectNo), 1, 50));
    end;

    local procedure PersistVerifiedRules(Revision: Record "BP Cost Close Revision"; var BeforeAnalysis: Record "BP Cost Close Revision Rule" temporary)
    var
        AfterAnalysis: Record "BP Cost Close Revision Rule" temporary;
        RuleSnapshot: Record "BP Cost Close Revision Rule";
    begin
        // Check for new rows as well as edited rows. A concurrent change rolls back the entire snapshot.
        CaptureRules(Revision, AfterAnalysis);
        if AfterAnalysis.Count() <> BeforeAnalysis.Count() then
            Error(RulesChangedErr);
        if BeforeAnalysis.FindSet() then
            repeat
                if not AfterAnalysis.Get(Revision."Project Id", Revision."Revision No.",
                    BeforeAnalysis."Rule Code", BeforeAnalysis."Base Chapter Code", BeforeAnalysis."Base Item Code")
                then
                    Error(RulesChangedErr);
                if (AfterAnalysis."Valid From" <> BeforeAnalysis."Valid From") or
                   (AfterAnalysis."Valid To" <> BeforeAnalysis."Valid To") or
                   (AfterAnalysis.Source <> BeforeAnalysis.Source) or
                   (AfterAnalysis."Target Chapter Code" <> BeforeAnalysis."Target Chapter Code") or
                   (AfterAnalysis."Target Item Code" <> BeforeAnalysis."Target Item Code") or
                   (AfterAnalysis."Limit Percent" <> BeforeAnalysis."Limit Percent") or
                   (AfterAnalysis.Priority <> BeforeAnalysis.Priority) or
                   (AfterAnalysis."Scope Description" <> BeforeAnalysis."Scope Description")
                then
                    Error(RulesChangedErr);
                RuleSnapshot.Init();
                RuleSnapshot.TransferFields(BeforeAnalysis);
                RuleSnapshot.Insert(true);
            until BeforeAnalysis.Next() = 0;
    end;

    local procedure PersistVerifiedDateRules(Revision: Record "BP Cost Close Revision"; var BeforeAnalysis: Record "BP Cost Close Revision Date" temporary)
    var
        AfterAnalysis: Record "BP Cost Close Revision Date" temporary;
        RuleSnapshot: Record "BP Cost Close Revision Date";
    begin
        CaptureDateRules(Revision, AfterAnalysis);
        if AfterAnalysis.Count() <> BeforeAnalysis.Count() then
            Error(RulesChangedErr);
        if BeforeAnalysis.FindSet() then
            repeat
                if not AfterAnalysis.Get(Revision."Project Id", Revision."Revision No.", BeforeAnalysis."Rule Code") then
                    Error(RulesChangedErr);
                if (AfterAnalysis."Valid From" <> BeforeAnalysis."Valid From") or
                   (AfterAnalysis."Valid To" <> BeforeAnalysis."Valid To") or
                   (AfterAnalysis.Source <> BeforeAnalysis.Source) or
                   (AfterAnalysis."Source Chapter Code" <> BeforeAnalysis."Source Chapter Code") or
                   (AfterAnalysis."Source Item Code" <> BeforeAnalysis."Source Item Code") or
                   (AfterAnalysis."Target Chapter Code" <> BeforeAnalysis."Target Chapter Code") or
                   (AfterAnalysis."Target Item Code" <> BeforeAnalysis."Target Item Code") or
                   (AfterAnalysis."From Anchor" <> BeforeAnalysis."From Anchor") or
                   (Format(AfterAnalysis."From Offset") <> Format(BeforeAnalysis."From Offset")) or
                   (AfterAnalysis."To Anchor" <> BeforeAnalysis."To Anchor") or
                   (Format(AfterAnalysis."To Offset") <> Format(BeforeAnalysis."To Offset")) or
                   (AfterAnalysis."Match Inside" <> BeforeAnalysis."Match Inside") or
                   (AfterAnalysis."Use Document Date" <> BeforeAnalysis."Use Document Date") or
                   (AfterAnalysis."Keep Item" <> BeforeAnalysis."Keep Item") or
                   (AfterAnalysis."Scope Description" <> BeforeAnalysis."Scope Description")
                then
                    Error(RulesChangedErr);
                RuleSnapshot.Init();
                RuleSnapshot.TransferFields(BeforeAnalysis);
                RuleSnapshot.Insert(true);
            until BeforeAnalysis.Next() = 0;
    end;

    local procedure CaptureDocument(Revision: Record "BP Cost Close Revision"; VendorEntry: Record "Vendor Ledger Entry"): Boolean
    var
        Document: Record "BP Cost Close Revision Doc.";
        Invoice: Record "Purch. Inv. Header";
        CreditMemo: Record "Purch. Cr. Memo Hdr.";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        DocumentKind: Text[30];
    begin
        DocumentKind := CopyStr(Format(VendorEntry."Document Type"), 1, MaxStrLen(DocumentKind));
        if Document.Get(Revision."Project Id", Revision."Revision No.", VendorEntry."Entry No.") then
            exit((Document."Document No." = VendorEntry."Document No.") and
                (Document."Document Kind" = DocumentKind) and (Document."Vendor No." = VendorEntry."Vendor No.") and
                (Document."Posting Date" = VendorEntry."Posting Date"));

        Document.Init();
        Document."Project Id" := Revision."Project Id";
        Document."Revision No." := Revision."Revision No.";
        Document."Vendor Entry No." := VendorEntry."Entry No.";
        Document."Document No." := VendorEntry."Document No.";
        Document."External Document No." := VendorEntry."External Document No.";
        Document."Posting Date" := VendorEntry."Posting Date";
        Document."Document Date" := VendorEntry."Document Date";
        Document."Vendor No." := VendorEntry."Vendor No.";
        Document."Document Kind" := DocumentKind;
        Document."Currency Code" := VendorEntry."Currency Code";
        if Document."Currency Code" = '' then
            Document."Currency Code" := Revision."Currency Code";

        Invoice.ReadIsolation := IsolationLevel::RepeatableRead;
        CreditMemo.ReadIsolation := IsolationLevel::RepeatableRead;
        if EvidenceMgt.GetPostedInvoice(VendorEntry, Invoice) then begin
            Document."Posted Header SystemId" := Invoice.SystemId;
            Invoice.SetRecFilter();
            Document."Posted Document URL" := CopyStr(GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"Posted Purchase Invoice", Invoice, true), 1, MaxStrLen(Document."Posted Document URL"));
            Document."Fiscal Vendor No." := Invoice."Buy-from Vendor No.";
            Document."Vendor Name" := Invoice."Buy-from Vendor Name";
            Document."VAT Registration No." := Invoice."VAT Registration No.";
            Document."Fiscal Country/Region Code" := Invoice."Buy-from Country/Region Code";
            if Invoice."Vendor Invoice No." <> '' then
                Document."External Document No." := Invoice."Vendor Invoice No.";
            if Invoice."Document Date" <> 0D then
                Document."Document Date" := Invoice."Document Date";
        end else begin
            if not EvidenceMgt.GetPostedCreditMemo(VendorEntry, CreditMemo) then
                exit(false);
            Document."Posted Header SystemId" := CreditMemo.SystemId;
            CreditMemo.SetRecFilter();
            Document."Posted Document URL" := CopyStr(GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"Posted Purchase Credit Memo", CreditMemo, true), 1, MaxStrLen(Document."Posted Document URL"));
            Document."Fiscal Vendor No." := CreditMemo."Buy-from Vendor No.";
            Document."Vendor Name" := CreditMemo."Buy-from Vendor Name";
            Document."VAT Registration No." := CreditMemo."VAT Registration No.";
            Document."Fiscal Country/Region Code" := CreditMemo."Buy-from Country/Region Code";
            if CreditMemo."Vendor Cr. Memo No." <> '' then
                Document."External Document No." := CreditMemo."Vendor Cr. Memo No.";
            if CreditMemo."Document Date" <> 0D then
                Document."Document Date" := CreditMemo."Document Date";
        end;

        // Use the posted ledger only as a fallback; never join to today's vendor card.
        if Document."Fiscal Vendor No." = '' then
            Document."Fiscal Vendor No." := VendorEntry."Buy-from Vendor No.";
        if (Document."Vendor Name" = '') and (Document."Fiscal Vendor No." <> '') and
           (Document."Fiscal Vendor No." = VendorEntry."Vendor No.")
        then
            Document."Vendor Name" := VendorEntry."Vendor Name";
        if (Document."Fiscal Vendor No." = '') or (Document."Vendor Name" = '') or (Document."VAT Registration No." = '') or
           (Document."External Document No." = '') or (Document."Document Date" = 0D)
        then
            Document."Identity Exception" := IncompleteDocumentLbl;
        CaptureDocumentDetails(Revision, Document);
        Document.Insert(true);
        exit(true);
    end;

    local procedure CaptureDocumentDetails(Revision: Record "BP Cost Close Revision"; var Document: Record "BP Cost Close Revision Doc.")
    var
        DetailedEntry: Record "Detailed Vendor Ledg. Entry";
    begin
        DetailedEntry.ReadIsolation := IsolationLevel::RepeatableRead;
        DetailedEntry.SetRange("Vendor Ledger Entry No.", Document."Vendor Entry No.");
        DetailedEntry.SetRange("Posting Date", 0D, Revision."Cut-off Date");
        if DetailedEntry.FindSet() then
            repeat
                // Use the same selection as the standard flowfields, from the same read as the trace.
                if not DetailedEntry."Excluded from calculation" then
                    Document."Remaining Amount" -= DetailedEntry.Amount;
                case DetailedEntry."Entry Type" of
                    DetailedEntry."Entry Type"::"Initial Entry":
                        begin
                            Document."Initial Entry Found" := true;
                            Document."Document Amount" -= DetailedEntry.Amount;
                        end;
                    DetailedEntry."Entry Type"::Application:
                        CaptureApplication(Revision, Document, DetailedEntry);
                end;
            until DetailedEntry.Next() = 0;
        if not Document."Initial Entry Found" then
            Document."Accounting Exception" := MissingInitialEntryLbl;
    end;

    local procedure CaptureApplication(Revision: Record "BP Cost Close Revision"; Document: Record "BP Cost Close Revision Doc."; DetailedEntry: Record "Detailed Vendor Ledg. Entry")
    var
        Application: Record "BP Cost Close Revision Appl.";
    begin
        Application.Init();
        Application."Project Id" := Revision."Project Id";
        Application."Revision No." := Revision."Revision No.";
        Application."Vendor Entry No." := Document."Vendor Entry No.";
        Application."Detailed Entry No." := DetailedEntry."Entry No.";
        Application."Application Date" := DetailedEntry."Posting Date";
        Application."Currency Code" := DetailedEntry."Currency Code";
        if Application."Currency Code" = '' then
            Application."Currency Code" := Revision."Currency Code";
        Application.Amount := DetailedEntry.Amount;
        Application."Amount (LCY)" := DetailedEntry."Amount (LCY)";
        Application."Included in Balance" := not DetailedEntry."Excluded from calculation";
        SetApplicationStatus(Application, DetailedEntry, Revision."Cut-off Date");
        if Application."Reverses Entry No." = 0 then
            CaptureCounterpart(Application, DetailedEntry, Document."Vendor No.", Revision."Cut-off Date");
        Application.Insert(true);
    end;

    local procedure SetApplicationStatus(var Application: Record "BP Cost Close Revision Appl."; DetailedEntry: Record "Detailed Vendor Ledg. Entry"; CutOffDate: Date)
    var
        RelatedEntry: Record "Detailed Vendor Ledg. Entry";
    begin
        Application."Application Kind" := ApplicationLbl;
        if DetailedEntry."Unapplied by Entry No." = 0 then
            exit;
        RelatedEntry.ReadIsolation := IsolationLevel::RepeatableRead;
        if not RelatedEntry.Get(DetailedEntry."Unapplied by Entry No.") or
           (RelatedEntry."Vendor Ledger Entry No." <> DetailedEntry."Vendor Ledger Entry No.") or
           (RelatedEntry."Unapplied by Entry No." <> DetailedEntry."Entry No.")
        then begin
            Application."Application Exception" := MissingReversalLbl;
            exit;
        end;
        if RelatedEntry."Posting Date" > CutOffDate then
            exit;
        if RelatedEntry."Entry No." > DetailedEntry."Entry No." then begin
            Application."Application Kind" := ReversedApplicationLbl;
            Application."Unapplied by Entry No." := RelatedEntry."Entry No.";
        end else begin
            Application."Application Kind" := ReversalLbl;
            Application."Reverses Entry No." := RelatedEntry."Entry No.";
        end;
    end;

    local procedure CaptureCounterpart(var Application: Record "BP Cost Close Revision Appl."; DetailedEntry: Record "Detailed Vendor Ledg. Entry"; VendorNo: Code[20]; CutOffDate: Date)
    var
        Counterpart: Record "Vendor Ledger Entry";
        CounterpartNo: Integer;
    begin
        Counterpart.ReadIsolation := IsolationLevel::RepeatableRead;
        CounterpartNo := FindCounterpartNo(DetailedEntry, CutOffDate);
        if (CounterpartNo = 0) or not Counterpart.Get(CounterpartNo) then begin
            AddApplicationException(Application, MissingCounterpartLbl);
            exit;
        end;
        if (Counterpart."Vendor No." <> VendorNo) or (Counterpart."Posting Date" > CutOffDate) then begin
            AddApplicationException(Application, MissingCounterpartLbl);
            exit;
        end;
        Application."Counterpart Entry No." := CounterpartNo;
        Application."Counterpart Document No." := Counterpart."Document No.";
        Application."Counterpart Kind" := CopyStr(Format(Counterpart."Document Type"), 1, MaxStrLen(Application."Counterpart Kind"));
        if Counterpart."Document Type" <> Counterpart."Document Type"::Payment then
            exit;
        Application."Payment Date" := Counterpart."Posting Date";
        Application."Payment Method Code" := Counterpart."Payment Method Code";
        if Application."Payment Method Code" = '' then
            AddApplicationException(Application, MissingMethodLbl);
    end;

    local procedure FindCounterpartNo(DetailedEntry: Record "Detailed Vendor Ledg. Entry"; CutOffDate: Date): Integer
    var
        OtherDetail: Record "Detailed Vendor Ledg. Entry";
        CandidateNo: Integer;
    begin
        if DetailedEntry."Applied Vend. Ledger Entry No." <> DetailedEntry."Vendor Ledger Entry No." then
            exit(DetailedEntry."Applied Vend. Ledger Entry No.");
        if DetailedEntry."Application No." = 0 then
            exit(0);

        OtherDetail.ReadIsolation := IsolationLevel::RepeatableRead;
        OtherDetail.SetCurrentKey("Applied Vend. Ledger Entry No.", "Entry Type");
        OtherDetail.SetRange("Applied Vend. Ledger Entry No.", DetailedEntry."Vendor Ledger Entry No.");
        OtherDetail.SetRange("Entry Type", OtherDetail."Entry Type"::Application);
        OtherDetail.SetRange("Application No.", DetailedEntry."Application No.");
        OtherDetail.SetRange("Posting Date", 0D, CutOffDate);
        OtherDetail.SetFilter("Vendor Ledger Entry No.", '<>%1', DetailedEntry."Vendor Ledger Entry No.");
        if OtherDetail.FindSet() then
            repeat
                if (CandidateNo <> 0) and (CandidateNo <> OtherDetail."Vendor Ledger Entry No.") then
                    exit(0);
                CandidateNo := OtherDetail."Vendor Ledger Entry No.";
            until OtherDetail.Next() = 0;
        exit(CandidateNo);
    end;

    local procedure AddApplicationException(var Application: Record "BP Cost Close Revision Appl."; ExceptionText: Text)
    begin
        if Application."Application Exception" = '' then
            Application."Application Exception" := CopyStr(ExceptionText, 1, MaxStrLen(Application."Application Exception"))
        else
            Application."Application Exception" := CopyStr(Application."Application Exception" + ' ' + ExceptionText, 1, MaxStrLen(Application."Application Exception"));
    end;

    var
        ResolvedErr: Label 'El expediente está resuelto. Las revisiones existentes siguen disponibles.';
        NoReviewLbl: Label 'Sin revisión manual del justificante.';
        OutsideCutLbl: Label 'La revisión guardada no es aplicable al corte. No se incorpora su justificante ni su importe.';
        ExcludedLbl: Label 'Movimiento excluido en revisión manual.';
        UnmappedLbl: Label 'Sin equivalencia: la revisión manual no se incorpora al cálculo.';
        UnsubstantiatedLbl: Label 'Coste no acreditado en su totalidad.';
        InconsistentErr: Label 'El detalle no cuadra exactamente con el análisis de capítulo %1, partida %2. No se ha creado ninguna revisión; inténtalo de nuevo.', Comment = '%1 = capítulo; %2 = partida';
        InconsistentGroupingErr: Label 'Las partidas del detalle no coinciden con el análisis. No se ha creado ninguna revisión; inténtalo de nuevo.';
        RulesChangedErr: Label 'La configuración de reglas cambió durante el cálculo. No se ha creado ninguna revisión; inténtalo de nuevo.';
        IncompleteDocumentLbl: Label 'Faltan datos de identificación en el documento registrado.';
        MissingInitialEntryLbl: Label 'Sin movimiento inicial de proveedor localizado al corte; no se presenta el importe ni el saldo.';
        ApplicationLbl: Label 'Aplicación';
        ReversedApplicationLbl: Label 'Aplicación deshecha al corte';
        ReversalLbl: Label 'Desliquidación';
        MissingReversalLbl: Label 'No se ha podido confirmar la desliquidación.';
        MissingCounterpartLbl: Label 'Sin vínculo inequívoco con una contrapartida al corte.';
        MissingMethodLbl: Label 'El movimiento de pago no indica un medio.';
}
