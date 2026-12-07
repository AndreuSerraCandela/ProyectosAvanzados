namespace MaybeCloud.BePremiere.CostClose;

page 50410 "BP Cost Close Evidence"
{
    Caption = 'Evidencia contable y revisión de pago';
    PageType = List;
    SourceTable = "BP Cost Close Evidence";
    DataCaptionExpression = StrSubstNo(CaseCaptionLbl, ProjectNo, CutOffDate);
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Evidence)
            {
                field("Project Entry No."; Rec."Project Entry No.")
                {
                    ToolTip = 'Indica el movimiento de proyecto. Cada fila representa un solo movimiento, aunque comparta documento con otras filas.';
                }
                field("Project Task No."; Rec."Project Task No.")
                {
                    ToolTip = 'Indica la tarea registrada en el movimiento de proyecto.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Indica la fecha de registro del coste. Solo se incluyen costes registrados hasta el corte.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Indica el documento de origen del coste registrado.';
                }
                field("Posted Cost (LCY)"; Rec."Posted Cost (LCY)")
                {
                    ToolTip = 'Indica el coste imputado al proyecto, con su signo y en divisa local.';
                }
                field("Accounting Source"; Rec."Accounting Source")
                {
                    ToolTip = 'Identifica la compra, la nómina, la Seguridad Social u otro origen contable vinculado, si puede confirmarse.';
                }
                field("Employee Entry No."; Rec."Employee Entry No.")
                {
                    BlankZero = true;
                    Visible = false;
                    ToolTip = 'Indica el número de movimiento de empleado anotado en el origen, incluso si no ha podido confirmarse.';
                }
                field("Ledger Entry No."; Rec."Ledger Entry No.")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el movimiento de proveedor o empleado cuyo vínculo se ha comprobado.';
                }
                field("Balance State"; Rec."Balance State")
                {
                    ToolTip = 'Indica el estado del saldo contable al corte. Las aplicaciones y las cuentas puente no acreditan el pago, aunque el saldo sea cero.';
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ToolTip = 'Indica la divisa del movimiento contable vinculado. Si hay vínculo y la divisa está vacía, se usa la divisa local.';
                }
                field("Original Amount"; Rec."Original Amount")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el importe original del movimiento contable completo. Puede repetirse si varias filas comparten movimiento: no lo sumes ni lo utilices como importe respaldado.';
                }
                field("Remaining Amount"; Rec."Remaining Amount")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el saldo al corte del movimiento contable completo, sin prorrateo. El estado distingue entre saldo cero y saldo no determinado.';
                }
                field("Review State"; Rec."Review State")
                {
                    ToolTip = 'Indica el resultado de la revisión manual al corte, con independencia del saldo contable.';
                }
                field("Supported Cost (LCY)"; Rec."Supported Cost (LCY)")
                {
                    ToolTip = 'Indica solo el coste que se confirmó manualmente con justificante, con su signo y en divisa local. Nunca se rellena con el saldo contable.';
                }
                field("Evidence Date"; Rec."Evidence Date")
                {
                    ToolTip = 'Indica la fecha del justificante de la revisión aplicable a este corte.';
                }
                field("Evidence Reference"; Rec."Evidence Reference")
                {
                    ToolTip = 'Identifica el justificante comprobado por el revisor.';
                }
                field("Review Note"; Rec."Review Note")
                {
                    Visible = false;
                    ToolTip = 'Describe la revisión manual o el motivo de la exclusión.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PostedPurchase)
            {
                Caption = 'Compra registrada';
                Image = Invoice;
                Enabled = HasPostedPurchase;
                ToolTip = 'Abre la factura o el abono de compra registrado cuyo vínculo con el movimiento de proyecto se ha confirmado.';

                trigger OnAction()
                begin
                    EvidenceMgt.OpenPostedPurchase(CaseProjectId, CutOffDate, Rec, false);
                end;
            }
            action(PostedPurchaseAttachments)
            {
                Caption = 'Adjuntos de la compra';
                Image = Attach;
                Enabled = HasPostedPurchase;
                ToolTip = 'Abre los adjuntos estándar de la cabecera de la compra registrada. No acredita el pago ni valida el justificante.';

                trigger OnAction()
                begin
                    EvidenceMgt.OpenPostedPurchase(CaseProjectId, CutOffDate, Rec, true);
                end;
            }
            action(AccountingDetails)
            {
                Caption = 'Detalle contable al corte';
                Image = LedgerEntries;
                Enabled = HasAccountingDetails;
                ToolTip = 'Muestra los movimientos detallados estándar de proveedor o empleado, en solo lectura y hasta el corte. No muestra un justificante de pago.';

                trigger OnAction()
                var
                    DetailPage: Page "BP Cost Close Evidence Detail";
                begin
                    DetailPage.SetSource(CaseProjectId, CutOffDate, Rec."Project Entry No.");
                    DetailPage.Run();
                end;
            }
            action(ReviewEvidence)
            {
                Caption = 'Revisar justificante';
                Image = EditLines;
                Enabled = CanReview;
                ToolTip = 'Confirma manualmente el importe respaldado, registra la referencia y fecha del justificante o indica el motivo de exclusión.';

                trigger OnAction()
                var
                    ReviewPage: Page "BP Cost Close Review";
                begin
                    ReviewPage.SetSource(CaseProjectId, CutOffDate, Rec."Project Entry No.");
                    if ReviewPage.RunModal() = Action::OK then begin
                        EvidenceMgt.SetReviewEvidence(Rec, CutOffDate);
                        Rec.Modify();
                        CurrPage.Update(false);
                    end;
                end;
            }
        }
        area(Promoted)
        {
            actionref(PostedPurchase_Promoted; PostedPurchase) { }
            actionref(PostedPurchaseAttachments_Promoted; PostedPurchaseAttachments) { }
            actionref(AccountingDetails_Promoted; AccountingDetails) { }
            actionref(ReviewEvidence_Promoted; ReviewEvidence) { }
        }
    }

    trigger OnOpenPage()
    var
        CostCloseCase: Record "BP Cost Close Case";
    begin
        EvidenceMgt.GetCase(CaseProjectId, CostCloseCase);
        CostCloseCase.CalcFields("Project No.");
        ProjectNo := CostCloseCase."Project No.";
        CutOffDate := CostCloseCase."Cut-off Date";
        EvidenceMgt.BuildEvidence(Rec, CostCloseCase);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        HasAccountingDetails := Rec."Ledger Entry No." <> 0;
        HasPostedPurchase := HasAccountingDetails and (Rec."Accounting Source" = Rec."Accounting Source"::Purchase);
        CanReview := (Rec."Project Entry No." <> 0) and (Rec."Review State" <> Rec."Review State"::"After Cut");
    end;

    procedure SetCase(ProjectId: Guid)
    begin
        CaseProjectId := ProjectId;
    end;

    var
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        CaseProjectId: Guid;
        ProjectNo: Code[20];
        CutOffDate: Date;
        HasAccountingDetails: Boolean;
        HasPostedPurchase: Boolean;
        CanReview: Boolean;
        CaseCaptionLbl: Label 'Proyecto %1 · Corte %2', Comment = '%1 = número de proyecto; %2 = fecha de corte';
}
