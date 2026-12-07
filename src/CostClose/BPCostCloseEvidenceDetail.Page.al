namespace MaybeCloud.BePremiere.CostClose;

page 50412 "BP Cost Close Evidence Detail"
{
    Caption = 'Detalle contable al corte';
    PageType = List;
    SourceTable = "BP Cost Close Evidence Detail";
    SourceTableView = sorting("Posting Date", "Entry No.");
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    DataCaptionExpression = StrSubstNo(DetailCaptionLbl, ProjectEntryNo, CutOffDate);

    layout
    {
        area(Content)
        {
            repeater(Details)
            {
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Indica la fecha de registro del movimiento detallado. No se muestran movimientos posteriores al corte.';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ToolTip = 'Indica el tipo contable estándar. Se incluyen movimientos iniciales, aplicaciones, ajustes y contrapartidas de desliquidación registradas al corte.';
                }
                field("Document Type"; Rec."Document Type")
                {
                    ToolTip = 'Indica el tipo de documento registrado en el detalle. Un pago contable no es un justificante bancario.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Indica el número de documento del detalle contable.';
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ToolTip = 'Indica la divisa del apunte. En blanco significa divisa local.';
                }
                field(Amount; Rec.Amount)
                {
                    ToolTip = 'Indica el importe del detalle en su divisa con el signo original de la contabilidad.';
                }
                field("Amount (LCY)"; Rec."Amount (LCY)")
                {
                    ToolTip = 'Indica el importe del detalle en divisa local con el signo original de la contabilidad. No es un coste adicional del proyecto.';
                }
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Indica el identificador de este registro detallado de proveedor o empleado.';
                }
                field("Applied Entry No."; Rec."Applied Entry No.")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el movimiento de contrapartida que figura en la aplicación estándar, si está informado.';
                }
                field("Reverses Detail Entry No."; Rec."Reverses Detail Entry No.")
                {
                    BlankZero = true;
                    ToolTip = 'Identifica el detalle original si este apunte es la contrapartida de una desliquidación y ambos se han registrado hasta el corte.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
    begin
        EvidenceMgt.BuildDetails(Rec, CaseProjectId, CutOffDate, ProjectEntryNo);
    end;

    procedure SetSource(ProjectId: Guid; ADate: Date; EntryNo: Integer)
    begin
        CaseProjectId := ProjectId;
        CutOffDate := ADate;
        ProjectEntryNo := EntryNo;
    end;

    var
        CaseProjectId: Guid;
        CutOffDate: Date;
        ProjectEntryNo: Integer;
        DetailCaptionLbl: Label 'Movimiento de proyecto %1 · Corte %2', Comment = '%1 = número de movimiento de proyecto; %2 = fecha de corte';
}
