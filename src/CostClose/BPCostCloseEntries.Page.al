namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Foundation.Navigate;
using Microsoft.Projects.Project.Ledger;

page 50402 "BP Cost Close Entries"
{
    Caption = 'Movimientos de origen de liquidación de coste de BePremiere';
    PageType = List;
    SourceTable = "Job Ledger Entry";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Job Task No."; Rec."Job Task No.")
                {
                    ToolTip = 'Indica la tarea del proyecto a la que se imputó el coste.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Indica la fecha de registro del movimiento de uso.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Indica el número de documento del movimiento de origen.';
                }
                field("Document Line No."; Rec."Document Line No.")
                {
                    ToolTip = 'Indica el número de línea del documento, si consta en el movimiento de origen.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Indica la descripción del movimiento de origen.';
                }
                field("Total Cost (LCY)"; Rec."Total Cost (LCY)")
                {
                    ToolTip = 'Indica el coste registrado con su signo en moneda local.';
                }
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Indica el número único del movimiento de proyecto.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FindSourceDocument)
            {
                Caption = 'Buscar documento de origen';
                Image = Navigate;
                ToolTip = 'Busca los movimientos y documentos registrados por número de documento y fecha de registro.';

                trigger OnAction()
                var
                    CostClose: Codeunit "BP Cost Close Mgt.";
                    Navigate: Page Navigate;
                begin
                    CostClose.CheckEnabled();
                    Rec.TestField("Document No.");
                    Navigate.SetDoc(Rec."Posting Date", Rec."Document No.");
                    Navigate.Run();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        CostCloseCase: Record "BP Cost Close Case";
        CostClose: Codeunit "BP Cost Close Mgt.";
        BalanceMgt: Codeunit "BP Cost Close Balance Mgt.";
    begin
        CostClose.CheckEnabled();
        if not CostCloseCase.Get(CaseProjectId) then
            Error(OpenFromCaseErr);

        if FilterBySummaryGroup or FilterByBalanceGroup then
            CostCloseCase."Cut-off Date" := DetailCutOffDate;
        Rec.FilterGroup(2);
        CostClose.SetSourceFilters(Rec, CostCloseCase);
        if FilterByBalanceGroup then
            if BalanceProjectEntryNo <> 0 then
                Rec.SetRange("Entry No.", BalanceProjectEntryNo)
            else begin
                Rec.SetRange("Document No.", BalanceDocumentNo);
                Rec.SetRange("Posting Date", BalancePostingDate);
            end;
        Rec.FilterGroup(0);
        if FilterBySummaryGroup then
            if UseReclassifiedItems then
                CostClose.MarkAnalysisEntries(Rec, CostCloseCase, SummaryChapterCode, SummaryItemCode)
            else
                CostClose.MarkSummaryEntries(Rec, SummaryChapterCode, SummaryItemCode);
        if FilterByBalanceGroup and (BalanceVendorEntryNo <> 0) then
            BalanceMgt.MarkDocumentSource(Rec, BalanceVendorEntryNo);
    end;

    procedure SetCase(ProjectId: Guid)
    begin
        CaseProjectId := ProjectId;
    end;

    procedure SetSummaryGroup(ProjectId: Guid; CutOffDate: Date; ChapterCode: Code[20]; ItemCode: Code[20])
    begin
        SetCase(ProjectId);
        FilterBySummaryGroup := true;
        DetailCutOffDate := CutOffDate;
        SummaryChapterCode := ChapterCode;
        SummaryItemCode := ItemCode;
    end;

    internal procedure SetAnalysisGroup(ProjectId: Guid; CutOffDate: Date; ChapterCode: Code[20]; ItemCode: Code[20])
    begin
        SetSummaryGroup(ProjectId, CutOffDate, ChapterCode, ItemCode);
        UseReclassifiedItems := true;
    end;

    internal procedure SetBalanceGroup(ProjectId: Guid; CutOffDate: Date; Balance: Record "BP Cost Close Balance")
    begin
        SetCase(ProjectId);
        FilterByBalanceGroup := true;
        DetailCutOffDate := CutOffDate;
        BalanceVendorEntryNo := Balance."Vendor Entry No.";
        BalanceProjectEntryNo := Balance."Project Entry No.";
        BalanceDocumentNo := Balance."Document No.";
        BalancePostingDate := Balance."Posting Date";
    end;

    var
        CaseProjectId: Guid;
        DetailCutOffDate: Date;
        FilterBySummaryGroup: Boolean;
        UseReclassifiedItems: Boolean;
        SummaryChapterCode: Code[20];
        SummaryItemCode: Code[20];
        FilterByBalanceGroup: Boolean;
        BalanceVendorEntryNo: Integer;
        BalanceProjectEntryNo: Integer;
        BalanceDocumentNo: Code[20];
        BalancePostingDate: Date;
        OpenFromCaseErr: Label 'Abre los movimientos de origen desde un expediente de liquidación de coste.';
}
