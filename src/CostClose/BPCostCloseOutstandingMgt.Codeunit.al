namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.HumanResources.Payables;
using Microsoft.Purchases.Payables;

codeunit 50451 "BP Cost Close Outstanding Mgt."
{
    Access = Internal;

    procedure BuildOutstanding(var Outstanding: Record "BP Cost Close Outstanding"; CostCloseCase: Record "BP Cost Close Case")
    var
        Evidence: Record "BP Cost Close Evidence";
        CostCloseMgt: Codeunit "BP Cost Close Mgt.";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
    begin
        CostCloseMgt.CheckEnabled();
        Outstanding.Reset();
        Outstanding.DeleteAll();
        EvidenceMgt.BuildEvidence(Evidence, CostCloseCase);
        Evidence.SetRange("Balance State", Evidence."Balance State"::Outstanding);
        if Evidence.FindSet() then
            repeat
                AddBalance(Outstanding, Evidence);
            until Evidence.Next() = 0;
        if Outstanding.FindFirst() then;
    end;

    local procedure AddBalance(var Outstanding: Record "BP Cost Close Outstanding"; Evidence: Record "BP Cost Close Evidence")
    var
        VendorEntry: Record "Vendor Ledger Entry";
        EmployeeEntry: Record "Employee Ledger Entry";
        IsPurchase: Boolean;
    begin
        if Evidence."Ledger Entry No." = 0 then
            exit;

        IsPurchase := Evidence."Accounting Source" = Evidence."Accounting Source"::Purchase;
        if not Outstanding.Get(IsPurchase, Evidence."Ledger Entry No.") then begin
            Outstanding.Init();
            Outstanding."Is Purchase" := IsPurchase;
            Outstanding."Ledger Entry No." := Evidence."Ledger Entry No.";
            Outstanding."Accounting Source" := Evidence."Accounting Source";
            if IsPurchase then begin
                VendorEntry.SetLoadFields("Vendor No.", "Document No.", "Posting Date");
                VendorEntry.Get(Evidence."Ledger Entry No.");
                Outstanding."Account No." := VendorEntry."Vendor No.";
                Outstanding."Document No." := VendorEntry."Document No.";
                Outstanding."Posting Date" := VendorEntry."Posting Date";
            end else begin
                EmployeeEntry.SetLoadFields("Employee No.", "Document No.", "Posting Date");
                EmployeeEntry.Get(Evidence."Ledger Entry No.");
                Outstanding."Account No." := EmployeeEntry."Employee No.";
                Outstanding."Document No." := EmployeeEntry."Document No.";
                Outstanding."Posting Date" := EmployeeEntry."Posting Date";
            end;
            Outstanding."Currency Code" := Evidence."Currency Code";
            Outstanding."Remaining Amount" := Evidence."Remaining Amount";
            Outstanding.Insert();
        end;
        Outstanding."Project Cost (LCY)" += Evidence."Posted Cost (LCY)";
        Outstanding.Modify();
    end;
}
