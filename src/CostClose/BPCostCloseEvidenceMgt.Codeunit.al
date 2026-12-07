namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Foundation.Attachment;
using Microsoft.HumanResources.Payables;
using Microsoft.Projects.Project.Ledger;
using Microsoft.Purchases.History;
using Microsoft.Purchases.Payables;

codeunit 50410 "BP Cost Close Evidence Mgt."
{
    Access = Internal;

    procedure GetCase(ProjectId: Guid; var CostCloseCase: Record "BP Cost Close Case")
    begin
        if not CostCloseCase.Get(ProjectId) then
            Error(OpenFromCaseErr);
    end;

    procedure FindCaseEntry(var ProjectEntry: Record "Job Ledger Entry"; CostCloseCase: Record "BP Cost Close Case"; ProjectEntryNo: Integer)
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        ProjectEntry.Reset();
        CostClose.SetSourceFilters(ProjectEntry, CostCloseCase);
        ProjectEntry.SetRange("Entry No.", ProjectEntryNo);
        if not ProjectEntry.FindFirst() then
            Error(EntryOutsideCaseErr, ProjectEntryNo, CostCloseCase."Cut-off Date");
    end;

    procedure BuildEvidence(var Evidence: Record "BP Cost Close Evidence"; CostCloseCase: Record "BP Cost Close Case")
    var
        ProjectEntry: Record "Job Ledger Entry";
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.SetSourceFilters(ProjectEntry, CostCloseCase);
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.", "Posting Date", "Document No.", "Document Line No.",
            "Total Cost (LCY)", "Employee Entry No.");
        Evidence.Reset();
        Evidence.DeleteAll();
        if ProjectEntry.FindSet() then
            repeat
                Evidence.Init();
                Evidence."Project Entry No." := ProjectEntry."Entry No.";
                Evidence."Project Task No." := ProjectEntry."Job Task No.";
                Evidence."Posting Date" := ProjectEntry."Posting Date";
                Evidence."Document No." := ProjectEntry."Document No.";
                Evidence."Posted Cost (LCY)" := ProjectEntry."Total Cost (LCY)";
                SetAccountingEvidence(Evidence, ProjectEntry, CostCloseCase."Cut-off Date");
                SetReviewEvidence(Evidence, CostCloseCase."Cut-off Date");
                Evidence.Insert();
            until ProjectEntry.Next() = 0;
        if Evidence.FindFirst() then;
    end;

    procedure SetReviewEvidence(var Evidence: Record "BP Cost Close Evidence"; CutOffDate: Date)
    var
        Review: Record "BP Cost Close Review";
    begin
        Evidence."Review State" := Evidence."Review State"::Pending;
        Clear(Evidence."Supported Cost (LCY)");
        Clear(Evidence."Evidence Date");
        Clear(Evidence."Evidence Reference");
        Clear(Evidence."Review Note");
        if not Review.Get(Evidence."Project Entry No.") then
            exit;
        if not Review.AppliesAtCut(CutOffDate) then begin
            Evidence."Review State" := Evidence."Review State"::"After Cut";
            exit;
        end;

        Evidence."Supported Cost (LCY)" := Review."Supported Cost (LCY)";
        Evidence."Evidence Date" := Review."Evidence Date";
        Evidence."Evidence Reference" := Review."Evidence Reference";
        Evidence."Review Note" := Review."Review Note";
        case true of
            Review.Excluded:
                Evidence."Review State" := Evidence."Review State"::Excluded;
            Review."Supported Cost (LCY)" <> 0:
                Evidence."Review State" := Evidence."Review State"::Supported;
            else
                Evidence."Review State" := Evidence."Review State"::"No Support";
        end;
    end;

    procedure LoadReview(ProjectId: Guid; CutOffDate: Date; ProjectEntryNo: Integer; var ProjectEntry: Record "Job Ledger Entry"; var Review: Record "BP Cost Close Review"): Boolean
    var
        CostCloseCase: Record "BP Cost Close Case";
    begin
        GetCaseAtCut(ProjectId, CutOffDate, CostCloseCase);
        FindCaseEntry(ProjectEntry, CostCloseCase, ProjectEntryNo);
        Clear(Review);
        if not Review.Get(ProjectEntryNo) then begin
            Review.Init();
            Review."Project Entry No." := ProjectEntryNo;
            exit(false);
        end;
        CheckReviewAtCut(Review, CutOffDate);
        exit(true);
    end;

    procedure SaveReview(ProjectId: Guid; CutOffDate: Date; Draft: Record "BP Cost Close Review"; ReviewExists: Boolean)
    var
        CostCloseCase: Record "BP Cost Close Case";
        ProjectEntry: Record "Job Ledger Entry";
        Review: Record "BP Cost Close Review";
    begin
        CostCloseCase.LockTable();
        GetCaseAtCut(ProjectId, CutOffDate, CostCloseCase);
        FindCaseEntry(ProjectEntry, CostCloseCase, Draft."Project Entry No.");
        Review.LockTable();
        if Review.Get(Draft."Project Entry No.") then begin
            CheckReviewAtCut(Review, CutOffDate);
            if not ReviewExists or (Review.SystemRowVersion <> Draft.SystemRowVersion) then
                Error(ReviewChangedErr);
            Review.TransferFields(Draft, false);
            Review.Modify(true);
        end else begin
            if ReviewExists then
                Error(ReviewChangedErr);
            Review.Init();
            Review."Project Entry No." := Draft."Project Entry No.";
            Review.TransferFields(Draft, false);
            Review.Insert(true);
        end;
    end;

    procedure BuildDetails(var Detail: Record "BP Cost Close Evidence Detail"; ProjectId: Guid; CutOffDate: Date; ProjectEntryNo: Integer)
    var
        CostCloseCase: Record "BP Cost Close Case";
        ProjectEntry: Record "Job Ledger Entry";
        Evidence: Record "BP Cost Close Evidence";
    begin
        GetCaseAtCut(ProjectId, CutOffDate, CostCloseCase);
        FindCaseEntry(ProjectEntry, CostCloseCase, ProjectEntryNo);
        SetAccountingEvidence(Evidence, ProjectEntry, CutOffDate);
        Detail.Reset();
        Detail.DeleteAll();
        if Evidence."Ledger Entry No." = 0 then
            Error(NoLinkedEntryErr);
        if Evidence."Accounting Source" = Evidence."Accounting Source"::Purchase then
            AddVendorDetails(Detail, Evidence."Ledger Entry No.", CutOffDate)
        else
            AddEmployeeDetails(Detail, Evidence."Ledger Entry No.", CutOffDate);
    end;

    procedure OpenPostedPurchase(ProjectId: Guid; CutOffDate: Date; Evidence: Record "BP Cost Close Evidence"; ShowAttachments: Boolean)
    var
        CostCloseCase: Record "BP Cost Close Case";
        ProjectEntry: Record "Job Ledger Entry";
        VendorEntry: Record "Vendor Ledger Entry";
        Invoice: Record "Purch. Inv. Header";
        CreditMemo: Record "Purch. Cr. Memo Hdr.";
        PostedHeader: RecordRef;
    begin
        if (Evidence."Accounting Source" <> Evidence."Accounting Source"::Purchase) or (Evidence."Ledger Entry No." = 0) then
            Error(NoPostedPurchaseErr);
        GetCaseAtCut(ProjectId, CutOffDate, CostCloseCase);
        FindCaseEntry(ProjectEntry, CostCloseCase, Evidence."Project Entry No.");
        if not ResolvePurchaseEntry(ProjectEntry, VendorEntry) or
           (VendorEntry."Entry No." <> Evidence."Ledger Entry No.") or
           (VendorEntry."Document No." <> Evidence."Document No.") or
           (VendorEntry."Posting Date" <> Evidence."Posting Date")
        then
            Error(NoPostedPurchaseErr);

        if GetPostedInvoice(VendorEntry, Invoice) then begin
            if not ShowAttachments then begin
                Invoice.SetRecFilter();
                Page.Run(Page::"Posted Purchase Invoice", Invoice);
                exit;
            end;
            PostedHeader.GetTable(Invoice);
        end else begin
            if not GetPostedCreditMemo(VendorEntry, CreditMemo) then
                Error(NoPostedPurchaseErr);
            if not ShowAttachments then begin
                CreditMemo.SetRecFilter();
                Page.Run(Page::"Posted Purchase Credit Memo", CreditMemo);
                exit;
            end;
            PostedHeader.GetTable(CreditMemo);
        end;
        OpenPostedAttachments(PostedHeader);
    end;

    internal procedure ResolvePurchaseEntry(ProjectEntry: Record "Job Ledger Entry"; var VendorEntry: Record "Vendor Ledger Entry"): Boolean
    var
        BalanceMgt: Codeunit "BP Cost Close Balance Mgt.";
    begin
        // An employee reference disqualifies a purchase link, even when it cannot be confirmed.
        if ProjectEntry."Employee Entry No." <> 0 then
            exit(false);
        exit(BalanceMgt.ResolveVendorEntry(ProjectEntry, VendorEntry) <> 0);
    end;

    internal procedure GetPostedInvoice(VendorEntry: Record "Vendor Ledger Entry"; var Invoice: Record "Purch. Inv. Header"): Boolean
    begin
        if VendorEntry."Document Type" <> VendorEntry."Document Type"::Invoice then
            exit(false);
        if not Invoice.Get(VendorEntry."Document No.") then
            exit(false);
        exit(MatchesPostedHeader(VendorEntry, Invoice."Vendor Ledger Entry No.", Invoice."Pay-to Vendor No.", Invoice."Posting Date"));
    end;

    internal procedure GetPostedCreditMemo(VendorEntry: Record "Vendor Ledger Entry"; var CreditMemo: Record "Purch. Cr. Memo Hdr."): Boolean
    begin
        if VendorEntry."Document Type" <> VendorEntry."Document Type"::"Credit Memo" then
            exit(false);
        if not CreditMemo.Get(VendorEntry."Document No.") then
            exit(false);
        exit(MatchesPostedHeader(VendorEntry, CreditMemo."Vendor Ledger Entry No.", CreditMemo."Pay-to Vendor No.", CreditMemo."Posting Date"));
    end;

    local procedure MatchesPostedHeader(VendorEntry: Record "Vendor Ledger Entry"; LinkedEntryNo: Integer; PayToVendorNo: Code[20]; PostingDate: Date): Boolean
    begin
        exit((LinkedEntryNo <> 0) and (LinkedEntryNo = VendorEntry."Entry No.") and
            (PayToVendorNo = VendorEntry."Vendor No.") and (PostingDate = VendorEntry."Posting Date"));
    end;

    local procedure OpenPostedAttachments(PostedHeader: RecordRef)
    var
        Attachments: Page "Document Attachment Details";
    begin
        Attachments.OpenForRecRef(PostedHeader);
        Attachments.RunModal();
    end;

    local procedure GetCaseAtCut(ProjectId: Guid; CutOffDate: Date; var CostCloseCase: Record "BP Cost Close Case")
    begin
        GetCase(ProjectId, CostCloseCase);
        if CostCloseCase."Cut-off Date" <> CutOffDate then
            Error(CutChangedErr);
    end;

    local procedure CheckReviewAtCut(Review: Record "BP Cost Close Review"; CutOffDate: Date)
    begin
        if not Review.AppliesAtCut(CutOffDate) then
            Error(ReviewAfterCutErr);
    end;

    local procedure SetAccountingEvidence(var Evidence: Record "BP Cost Close Evidence"; ProjectEntry: Record "Job Ledger Entry"; CutOffDate: Date)
    var
        VendorEntry: Record "Vendor Ledger Entry";
        EmployeeEntry: Record "Employee Ledger Entry";
        BalanceMgt: Codeunit "BP Cost Close Balance Mgt.";
        VendorEntryNo: Integer;
    begin
        Evidence."Employee Entry No." := ProjectEntry."Employee Entry No.";
        VendorEntryNo := BalanceMgt.ResolveVendorEntry(ProjectEntry, VendorEntry);
        if Evidence."Employee Entry No." <> 0 then begin
            if not MatchEmployeeEntry(ProjectEntry, EmployeeEntry) then begin
                Evidence."Accounting Source" := Evidence."Accounting Source"::"Unconfirmed Employee";
                exit;
            end;
            if VendorEntryNo <> 0 then begin
                Evidence."Accounting Source" := Evidence."Accounting Source"::Conflict;
                exit;
            end;
            SetEmployeeAmounts(Evidence, EmployeeEntry, CutOffDate);
        end else begin
            if VendorEntryNo = 0 then
                exit;
            SetVendorAmounts(Evidence, VendorEntry, CutOffDate);
        end;
        if Evidence."Remaining Amount" = 0 then
            Evidence."Balance State" := Evidence."Balance State"::"No Outstanding Balance"
        else
            Evidence."Balance State" := Evidence."Balance State"::Outstanding;
    end;

    local procedure MatchEmployeeEntry(ProjectEntry: Record "Job Ledger Entry"; var EmployeeEntry: Record "Employee Ledger Entry"): Boolean
    begin
        if ProjectEntry."Document No." = '' then
            exit(false);
        EmployeeEntry.SetLoadFields("Employee No.", "Document No.", "Posting Date", "Currency Code", "Tipo Mov. Empleado");
        if not EmployeeEntry.Get(ProjectEntry."Employee Entry No.") then
            exit(false);
        exit((EmployeeEntry."Employee No." <> '') and
            (EmployeeEntry."Document No." = ProjectEntry."Document No.") and
            (EmployeeEntry."Posting Date" = ProjectEntry."Posting Date"));
    end;

    local procedure SetVendorAmounts(var Evidence: Record "BP Cost Close Evidence"; var VendorEntry: Record "Vendor Ledger Entry"; CutOffDate: Date)
    begin
        VendorEntry.SetRange("Date Filter", 0D, CutOffDate);
        VendorEntry.CalcFields("Original Amount", "Remaining Amount");
        Evidence."Accounting Source" := Evidence."Accounting Source"::Purchase;
        Evidence."Ledger Entry No." := VendorEntry."Entry No.";
        Evidence."Currency Code" := VendorEntry."Currency Code";
        Evidence."Original Amount" := -VendorEntry."Original Amount";
        Evidence."Remaining Amount" := -VendorEntry."Remaining Amount";
    end;

    local procedure SetEmployeeAmounts(var Evidence: Record "BP Cost Close Evidence"; var EmployeeEntry: Record "Employee Ledger Entry"; CutOffDate: Date)
    begin
        EmployeeEntry.SetRange("Date Filter", 0D, CutOffDate);
        EmployeeEntry.CalcFields("Original Amount", "Remaining Amount");
        case EmployeeEntry."Tipo Mov. Empleado" of
            EmployeeEntry."Tipo Mov. Empleado"::Nomina:
                Evidence."Accounting Source" := Evidence."Accounting Source"::Payroll;
            EmployeeEntry."Tipo Mov. Empleado"::"Seg. Social":
                Evidence."Accounting Source" := Evidence."Accounting Source"::"Social Security";
            EmployeeEntry."Tipo Mov. Empleado"::IRPF:
                Evidence."Accounting Source" := Evidence."Accounting Source"::Withholding;
            else
                Evidence."Accounting Source" := Evidence."Accounting Source"::Employee;
        end;
        Evidence."Ledger Entry No." := EmployeeEntry."Entry No.";
        Evidence."Currency Code" := EmployeeEntry."Currency Code";
        Evidence."Original Amount" := -EmployeeEntry."Original Amount";
        Evidence."Remaining Amount" := -EmployeeEntry."Remaining Amount";
    end;

    local procedure AddVendorDetails(var Detail: Record "BP Cost Close Evidence Detail"; VendorEntryNo: Integer; CutOffDate: Date)
    var
        VendorDetail: Record "Detailed Vendor Ledg. Entry";
    begin
        VendorDetail.SetRange("Vendor Ledger Entry No.", VendorEntryNo);
        VendorDetail.SetRange("Posting Date", 0D, CutOffDate);
        VendorDetail.SetLoadFields("Posting Date", "Entry Type", "Document Type", "Document No.", "Currency Code", Amount,
            "Amount (LCY)", "Applied Vend. Ledger Entry No.", "Vendor Ledger Entry No.", "Unapplied by Entry No.");
        if VendorDetail.FindSet() then
            repeat
                Detail.Init();
                Detail."Entry No." := VendorDetail."Entry No.";
                Detail."Posting Date" := VendorDetail."Posting Date";
                Detail."Entry Type" := VendorDetail."Entry Type";
                Detail."Document Type" := VendorDetail."Document Type";
                Detail."Document No." := VendorDetail."Document No.";
                Detail."Currency Code" := VendorDetail."Currency Code";
                Detail.Amount := VendorDetail.Amount;
                Detail."Amount (LCY)" := VendorDetail."Amount (LCY)";
                Detail."Applied Entry No." := VendorDetail."Applied Vend. Ledger Entry No.";
                Detail."Reverses Detail Entry No." := FindReversedVendorDetail(VendorDetail, CutOffDate);
                Detail.Insert();
            until VendorDetail.Next() = 0;
    end;

    local procedure AddEmployeeDetails(var Detail: Record "BP Cost Close Evidence Detail"; EmployeeEntryNo: Integer; CutOffDate: Date)
    var
        EmployeeDetail: Record "Detailed Employee Ledger Entry";
    begin
        EmployeeDetail.SetRange("Employee Ledger Entry No.", EmployeeEntryNo);
        EmployeeDetail.SetRange("Posting Date", 0D, CutOffDate);
        EmployeeDetail.SetLoadFields("Posting Date", "Entry Type", "Document Type", "Document No.", "Currency Code", Amount,
            "Amount (LCY)", "Applied Empl. Ledger Entry No.", "Employee Ledger Entry No.", "Unapplied by Entry No.");
        if EmployeeDetail.FindSet() then
            repeat
                Detail.Init();
                Detail."Entry No." := EmployeeDetail."Entry No.";
                Detail."Posting Date" := EmployeeDetail."Posting Date";
                Detail."Entry Type" := EmployeeDetail."Entry Type";
                Detail."Document Type" := EmployeeDetail."Document Type";
                Detail."Document No." := EmployeeDetail."Document No.";
                Detail."Currency Code" := EmployeeDetail."Currency Code";
                Detail.Amount := EmployeeDetail.Amount;
                Detail."Amount (LCY)" := EmployeeDetail."Amount (LCY)";
                Detail."Applied Entry No." := EmployeeDetail."Applied Empl. Ledger Entry No.";
                Detail."Reverses Detail Entry No." := FindReversedEmployeeDetail(EmployeeDetail, CutOffDate);
                Detail.Insert();
            until EmployeeDetail.Next() = 0;
    end;

    local procedure FindReversedVendorDetail(VendorDetail: Record "Detailed Vendor Ledg. Entry"; CutOffDate: Date): Integer
    var
        OriginalDetail: Record "Detailed Vendor Ledg. Entry";
    begin
        // BC enlaza ambos apuntes de forma recíproca. La contrapartida se crea después del detalle original.
        if (VendorDetail."Unapplied by Entry No." = 0) or (VendorDetail."Unapplied by Entry No." >= VendorDetail."Entry No.") then
            exit(0);
        OriginalDetail.SetLoadFields("Vendor Ledger Entry No.", "Posting Date", "Unapplied by Entry No.");
        if not OriginalDetail.Get(VendorDetail."Unapplied by Entry No.") then
            exit(0);
        if (OriginalDetail."Vendor Ledger Entry No." = VendorDetail."Vendor Ledger Entry No.") and
            (OriginalDetail."Posting Date" <= CutOffDate) and (OriginalDetail."Unapplied by Entry No." = VendorDetail."Entry No.")
        then
            exit(OriginalDetail."Entry No.");
        exit(0);
    end;

    local procedure FindReversedEmployeeDetail(EmployeeDetail: Record "Detailed Employee Ledger Entry"; CutOffDate: Date): Integer
    var
        OriginalDetail: Record "Detailed Employee Ledger Entry";
    begin
        if (EmployeeDetail."Unapplied by Entry No." = 0) or (EmployeeDetail."Unapplied by Entry No." >= EmployeeDetail."Entry No.") then
            exit(0);
        OriginalDetail.SetLoadFields("Employee Ledger Entry No.", "Posting Date", "Unapplied by Entry No.");
        if not OriginalDetail.Get(EmployeeDetail."Unapplied by Entry No.") then
            exit(0);
        if (OriginalDetail."Employee Ledger Entry No." = EmployeeDetail."Employee Ledger Entry No.") and
            (OriginalDetail."Posting Date" <= CutOffDate) and (OriginalDetail."Unapplied by Entry No." = EmployeeDetail."Entry No.")
        then
            exit(OriginalDetail."Entry No.");
        exit(0);
    end;

    var
        OpenFromCaseErr: Label 'Abre la evidencia de pago desde un expediente de liquidación de coste.';
        EntryOutsideCaseErr: Label 'El movimiento de proyecto %1 no es un coste de este expediente al corte %2.', Comment = '%1 = número de movimiento; %2 = fecha de corte';
        CutChangedErr: Label 'El corte del expediente ha cambiado. Cierra y vuelve a abrir la evidencia para continuar.';
        ReviewAfterCutErr: Label 'La revisión guardada corresponde a un justificante posterior al corte. No se puede editar desde este corte.';
        ReviewChangedErr: Label 'Otra sesión ha cambiado la revisión. Ciérrala y vuelve a abrirla para continuar.';
        NoLinkedEntryErr: Label 'No hay un movimiento de proveedor o empleado confirmado para este coste.';
        NoPostedPurchaseErr: Label 'No se ha podido confirmar la factura o el abono de compra asociado a este coste. Vuelve a abrir la evidencia para actualizarla.';
}
