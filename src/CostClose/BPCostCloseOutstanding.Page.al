namespace MaybeCloud.BePremiere.CostClose;

page 50451 "BP Cost Close Outstanding"
{
    Caption = 'Saldos pendientes al cierre';
    PageType = List;
    SourceTable = "BP Cost Close Outstanding";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    DataCaptionExpression = StrSubstNo(CutCaptionLbl, ProjectNo, CutOffDate);

    layout
    {
        area(Content)
        {
            repeater(Outstanding)
            {
                field(Source; Rec."Accounting Source")
                {
                    ToolTip = 'Indica el origen del saldo confirmado. Los movimientos sin vínculo contable quedan fuera; revísalos en Evidencia de pago.';
                }
                field(AccountNo; Rec."Account No.") { ToolTip = 'Indica el número de proveedor o empleado del movimiento contable.'; }
                field(DocumentNo; Rec."Document No.") { ToolTip = 'Indica el documento con saldo distinto de cero al corte. Pueden aparecer abonos de signo negativo.'; }
                field(PostingDate; Rec."Posting Date") { ToolTip = 'Indica la fecha de registro del movimiento contable.'; }
                field(Currency; Rec."Currency Code") { ToolTip = 'Indica la divisa del saldo. Si está vacía, el saldo está en moneda local.'; }
                field(Remaining; Rec."Remaining Amount") { ToolTip = 'Indica el saldo de todo el documento al corte, en su divisa. No se prorratea entre los proyectos que comparten un documento.'; }
                field(Cost; Rec."Project Cost (LCY)") { ToolTip = 'Indica el coste de los movimientos imputados a este proyecto que enlazan con el documento. No es el importe que queda por pagar.'; }
                field(LedgerEntryNo; Rec."Ledger Entry No.") { ToolTip = 'Identifica el movimiento de proveedor o empleado sin duplicarlo por cada línea.'; }
            }
        }
    }

    internal procedure SetCase(CostCloseCase: Record "BP Cost Close Case")
    begin
        ProjectId := CostCloseCase."Project Id";
    end;

    trigger OnOpenPage()
    var
        CostCloseCase: Record "BP Cost Close Case";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        OutstandingMgt: Codeunit "BP Cost Close Outstanding Mgt.";
    begin
        EvidenceMgt.GetCase(ProjectId, CostCloseCase);
        CostCloseCase.CalcFields("Project No.");
        ProjectNo := CostCloseCase."Project No.";
        CutOffDate := CostCloseCase."Cut-off Date";
        OutstandingMgt.BuildOutstanding(Rec, CostCloseCase);
    end;

    var
        ProjectId: Guid;
        ProjectNo: Code[20];
        CutOffDate: Date;
        CutCaptionLbl: Label 'Proyecto %1 · Corte %2', Comment = '%1 = número de proyecto; %2 = fecha de corte';
}
