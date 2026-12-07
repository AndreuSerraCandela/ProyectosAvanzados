namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;
using Microsoft.Projects.Project.Ledger;

table 50410 "BP Cost Close Review"
{
    Access = Internal;
    Caption = 'Revisión de justificante de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Entry No."; Integer)
        {
            Caption = 'N.º movimiento de proyecto';
            TableRelation = "Job Ledger Entry"."Entry No." where("Entry Type" = const(Usage));
        }
        field(2; "Supported Cost (LCY)"; Decimal)
        {
            Caption = 'Coste respaldado (DL)';
            AutoFormatType = 1;
        }
        field(3; "Evidence Reference"; Text[250])
        {
            Caption = 'Referencia del justificante';
        }
        field(4; "Review Note"; Text[250])
        {
            Caption = 'Nota de revisión';
        }
        field(5; Excluded; Boolean)
        {
            Caption = 'Excluido de la liquidación';
        }
        field(6; "Evidence Date"; Date)
        {
            Caption = 'Fecha del justificante';
        }
        field(7; "Related Vendor"; Boolean)
        {
            Caption = 'Proveedor vinculado marcado para revisión';
        }
        field(8; "Related Vendor Reason"; Text[250])
        {
            Caption = 'Motivo o referencia de la vinculación';
        }
    }

    keys
    {
        key(PK; "Project Entry No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        CheckReview();
    end;

    trigger OnModify()
    begin
        CheckReview();
    end;

    trigger OnRename()
    begin
        Error(CannotChangeEntryErr);
    end;

    // El llamador aplica también el filtro de movimientos del expediente.
    procedure AppliesAtCut(CutOffDate: Date): Boolean
    begin
        if CutOffDate = 0D then
            exit(false);
        if "Evidence Date" <> 0D then
            exit("Evidence Date" <= CutOffDate);
        exit("Supported Cost (LCY)" = 0);
    end;

    local procedure CheckReview()
    var
        Project: Record Job;
        ProjectEntry: Record "Job Ledger Entry";
        CostCloseCase: Record "BP Cost Close Case";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        MinimumCost: Decimal;
        MaximumCost: Decimal;
    begin
        TestField("Project Entry No.");
        ProjectEntry.Get("Project Entry No.");
        Project.Get(ProjectEntry."Job No.");
        if not CostCloseCase.Get(Project.SystemId) then
            Error(MissingCaseErr);
        EvidenceMgt.FindCaseEntry(ProjectEntry, CostCloseCase, "Project Entry No.");
        if ProjectEntry."Total Cost (LCY)" < 0 then
            MinimumCost := ProjectEntry."Total Cost (LCY)"
        else
            MaximumCost := ProjectEntry."Total Cost (LCY)";

        if Excluded then begin
            TestField("Supported Cost (LCY)", 0);
            if "Review Note".Trim() = '' then
                Error(ExclusionReasonErr);
        end;

        if "Related Vendor" then begin
            if "Related Vendor Reason".Trim() = '' then
                Error(RelatedVendorReasonErr);
        end else
            Clear("Related Vendor Reason");

        if ("Supported Cost (LCY)" < MinimumCost) or ("Supported Cost (LCY)" > MaximumCost) then
            Error(SignedCostErr, MinimumCost, MaximumCost);
        if "Supported Cost (LCY)" <> 0 then begin
            TestField("Evidence Date");
            if "Evidence Reference".Trim() = '' then
                Error(EvidenceReferenceErr);
        end;
        if not AppliesAtCut(CostCloseCase."Cut-off Date") then
            Error(AfterCutErr, "Evidence Date", CostCloseCase."Cut-off Date");
    end;

    var
        CannotChangeEntryErr: Label 'No se puede cambiar el movimiento de proyecto de una revisión.';
        MissingCaseErr: Label 'El movimiento de proyecto no pertenece a un expediente de liquidación.';
        ExclusionReasonErr: Label 'Indica el motivo de la exclusión en la nota de revisión.';
        RelatedVendorReasonErr: Label 'Indica el motivo o la referencia que sustenta la marca de proveedor vinculado.';
        SignedCostErr: Label 'El coste respaldado debe estar entre %1 y %2 en divisa local, respetando el signo del coste registrado.', Comment = '%1 = mínimo; %2 = máximo';
        EvidenceReferenceErr: Label 'Indica la referencia del justificante para respaldar un importe distinto de cero.';
        AfterCutErr: Label 'La fecha del justificante (%1) no puede ser posterior al corte del expediente (%2).', Comment = '%1 = fecha del justificante; %2 = fecha de corte';
}
