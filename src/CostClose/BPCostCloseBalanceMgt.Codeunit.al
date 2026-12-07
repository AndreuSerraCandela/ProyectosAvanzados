namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Finance.GeneralLedger.Journal;
using Microsoft.Projects.Project.Ledger;
using Microsoft.Purchases.History;
using Microsoft.Purchases.Payables;

codeunit 50402 "BP Cost Close Balance Mgt."
{
    Access = Internal;

    procedure BuildBalances(var Balance: Record "BP Cost Close Balance"; CostCloseCase: Record "BP Cost Close Case")
    var
        ProjectEntry: Record "Job Ledger Entry";
        VendorEntry: Record "Vendor Ledger Entry";
        CostClose: Codeunit "BP Cost Close Mgt.";
        VendorEntryNo: Integer;
        ProjectEntryNo: Integer;
    begin
        CostClose.SetSourceFilters(ProjectEntry, CostCloseCase);
        Balance.Reset();
        Balance.DeleteAll();
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.", "Posting Date", "Document No.", "Document Line No.", "Total Cost (LCY)");
        if ProjectEntry.FindSet() then
            repeat
                VendorEntryNo := ResolveVendorEntry(ProjectEntry, VendorEntry);
                ProjectEntryNo := 0;
                if VendorEntryNo = 0 then
                    ProjectEntryNo := ProjectEntry."Entry No.";
                if not Balance.Get(VendorEntryNo, ProjectEntryNo) then begin
                    Balance.Init();
                    Balance."Vendor Entry No." := VendorEntryNo;
                    Balance."Project Entry No." := ProjectEntryNo;
                    Balance."Document No." := ProjectEntry."Document No.";
                    Balance."Posting Date" := ProjectEntry."Posting Date";
                    if VendorEntryNo <> 0 then
                        SetDocumentAmounts(Balance, VendorEntry, CostCloseCase."Cut-off Date");
                    Balance.Insert();
                end;
                Balance."Posted Cost (LCY)" += ProjectEntry."Total Cost (LCY)";
                Balance."Entry Count" += 1;
                Balance.Modify();
            until ProjectEntry.Next() = 0;
        Balance.SetCurrentKey(Status, "Posting Date", "Document No.");
        if Balance.FindFirst() then;
    end;

    procedure MarkDocumentSource(var ProjectEntry: Record "Job Ledger Entry"; VendorEntryNo: Integer)
    var
        VendorEntry: Record "Vendor Ledger Entry";
    begin
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.", "Posting Date", "Document No.", "Document Line No.");
        if ProjectEntry.FindSet() then
            repeat
                if ResolveVendorEntry(ProjectEntry, VendorEntry) = VendorEntryNo then
                    ProjectEntry.Mark(true);
            until ProjectEntry.Next() = 0;
        ProjectEntry.SetLoadFields();
        ProjectEntry.MarkedOnly(true);
    end;

    internal procedure ResolveVendorEntry(ProjectEntry: Record "Job Ledger Entry"; var VendorEntry: Record "Vendor Ledger Entry"): Integer
    var
        InvoiceEntry: Record "Vendor Ledger Entry";
        CreditMemoEntry: Record "Vendor Ledger Entry";
        InvoiceMatch: Boolean;
        CreditMemoMatch: Boolean;
    begin
        if (ProjectEntry."Document No." = '') or (ProjectEntry."Document Line No." = 0) then
            exit(0);

        InvoiceMatch := FindInvoiceEntry(ProjectEntry, InvoiceEntry);
        CreditMemoMatch := FindCreditMemoEntry(ProjectEntry, CreditMemoEntry);
        if InvoiceMatch = CreditMemoMatch then
            exit(0);
        if InvoiceMatch then
            VendorEntry := InvoiceEntry
        else
            VendorEntry := CreditMemoEntry;
        exit(VendorEntry."Entry No.");
    end;

    local procedure FindInvoiceEntry(ProjectEntry: Record "Job Ledger Entry"; var VendorEntry: Record "Vendor Ledger Entry"): Boolean
    var
        Header: Record "Purch. Inv. Header";
        Line: Record "Purch. Inv. Line";
    begin
        Line.SetLoadFields("Job No.", "Job Task No.");
        if not Line.Get(ProjectEntry."Document No.", ProjectEntry."Document Line No.") then
            exit(false);
        if (Line."Job No." <> ProjectEntry."Job No.") or (Line."Job Task No." <> ProjectEntry."Job Task No.") then
            exit(false);
        Header.SetLoadFields("Pay-to Vendor No.", "Vendor Ledger Entry No.", "Posting Date");
        if not Header.Get(Line."Document No.") then
            exit(false);
        if Header."Posting Date" <> ProjectEntry."Posting Date" then
            exit(false);
        exit(MatchVendorEntry(VendorEntry, Header."Vendor Ledger Entry No.", Header."Pay-to Vendor No.",
            VendorEntry."Document Type"::Invoice, ProjectEntry));
    end;

    local procedure FindCreditMemoEntry(ProjectEntry: Record "Job Ledger Entry"; var VendorEntry: Record "Vendor Ledger Entry"): Boolean
    var
        Header: Record "Purch. Cr. Memo Hdr.";
        Line: Record "Purch. Cr. Memo Line";
    begin
        Line.SetLoadFields("Job No.", "Job Task No.");
        if not Line.Get(ProjectEntry."Document No.", ProjectEntry."Document Line No.") then
            exit(false);
        if (Line."Job No." <> ProjectEntry."Job No.") or (Line."Job Task No." <> ProjectEntry."Job Task No.") then
            exit(false);
        Header.SetLoadFields("Pay-to Vendor No.", "Vendor Ledger Entry No.", "Posting Date");
        if not Header.Get(Line."Document No.") then
            exit(false);
        if Header."Posting Date" <> ProjectEntry."Posting Date" then
            exit(false);
        exit(MatchVendorEntry(VendorEntry, Header."Vendor Ledger Entry No.", Header."Pay-to Vendor No.",
            VendorEntry."Document Type"::"Credit Memo", ProjectEntry));
    end;

    local procedure MatchVendorEntry(var VendorEntry: Record "Vendor Ledger Entry"; VendorEntryNo: Integer; VendorNo: Code[20]; DocumentType: Enum "Gen. Journal Document Type"; ProjectEntry: Record "Job Ledger Entry"): Boolean
    begin
        if VendorEntryNo = 0 then
            exit(false);
        VendorEntry.SetLoadFields("Vendor No.", "Document Type", "Document No.", "Posting Date", "Currency Code");
        if not VendorEntry.Get(VendorEntryNo) then
            exit(false);
        exit((VendorEntry."Vendor No." = VendorNo) and (VendorEntry."Document Type" = DocumentType) and
            (VendorEntry."Document No." = ProjectEntry."Document No.") and (VendorEntry."Posting Date" = ProjectEntry."Posting Date"));
    end;

    local procedure SetDocumentAmounts(var Balance: Record "BP Cost Close Balance"; var VendorEntry: Record "Vendor Ledger Entry"; CutOffDate: Date)
    begin
        VendorEntry.SetRange("Date Filter", 0D, CutOffDate);
        VendorEntry.CalcFields("Original Amount", "Remaining Amount");
        Balance."Vendor No." := VendorEntry."Vendor No.";
        Balance."Currency Code" := VendorEntry."Currency Code";
        Balance."Document Amount" := -VendorEntry."Original Amount";
        Balance."Remaining Amount" := -VendorEntry."Remaining Amount";
        if Balance."Remaining Amount" = 0 then
            Balance.Status := Balance.Status::"No Outstanding Balance"
        else
            Balance.Status := Balance.Status::Outstanding;
    end;
}
