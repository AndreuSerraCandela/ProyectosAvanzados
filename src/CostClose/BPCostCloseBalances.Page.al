namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Purchases.Payables;

page 50406 "BP Cost Close Balances"
{
    Caption = 'Saldos de compras al corte';
    PageType = List;
    SourceTable = "BP Cost Close Balance";
    DataCaptionExpression = StrSubstNo(CaseCaptionLbl, ProjectNo, CutOffDate);
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Balances)
            {
                field(Status; Rec.Status)
                {
                    ToolTip = 'Indica si se ha comprobado el vínculo con un documento de compra y si tiene saldo al corte. Un saldo cero no acredita el pago.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Indica el documento de origen. Se muestra una fila por movimiento de proveedor vinculado y una por movimiento de proyecto sin vínculo confirmado.';
                }
                field("Vendor No."; Rec."Vendor No.")
                {
                    ToolTip = 'Indica el proveedor del documento de compra. Queda vacío en los movimientos sin vínculo confirmado.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Indica la fecha de registro del documento o del movimiento de proyecto sin vínculo.';
                }
                field("Currency Code"; Rec."Currency Code")
                {
                    ToolTip = 'Indica la divisa del documento vinculado. Si está vacía en una compra vinculada, el importe está en moneda local.';
                }
                field("Document Amount"; Rec."Document Amount")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el importe original de todo el documento, en su divisa. Incluye importes ajenos al proyecto si el documento es compartido. Las facturas suelen ser positivas y los abonos, negativos.';
                }
                field("Remaining Amount"; Rec."Remaining Amount")
                {
                    BlankZero = true;
                    ToolTip = 'Indica el saldo de todo el documento al corte, en su divisa. Si el estado es Sin saldo pendiente, el importe es cero. En los movimientos sin vínculo, no se conoce.';
                }
                field("Posted Cost (LCY)"; Rec."Posted Cost (LCY)")
                {
                    ToolTip = 'Indica solo el coste imputado al proyecto, en moneda local. No es el importe pagado ni el saldo del documento.';
                }
                field("Entry Count"; Rec."Entry Count")
                {
                    ToolTip = 'Indica cuántos movimientos de proyecto están incluidos en el coste de esta fila.';
                }
                field("Vendor Entry No."; Rec."Vendor Entry No.")
                {
                    BlankZero = true;
                    Visible = false;
                    ToolTip = 'Indica el movimiento de proveedor vinculado.';
                }
                field("Project Entry No."; Rec."Project Entry No.")
                {
                    BlankZero = true;
                    Visible = false;
                    ToolTip = 'Indica el movimiento de proyecto de las filas sin vínculo de compra confirmado.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DetailedEntries)
            {
                Caption = 'Detalle de proveedor al corte';
                Image = LedgerEntries;
                Enabled = HasVendorEntry;
                ToolTip = 'Abre los movimientos detallados de proveedor hasta la fecha de corte. Incluye el importe inicial, aplicaciones, ajustes y desliquidaciones. No equivale a un justificante de pago.';

                trigger OnAction()
                var
                    DetailedEntry: Record "Detailed Vendor Ledg. Entry";
                begin
                    if Rec."Vendor Entry No." = 0 then
                        exit;
                    DetailedEntry.FilterGroup(2);
                    DetailedEntry.SetRange("Vendor Ledger Entry No.", Rec."Vendor Entry No.");
                    DetailedEntry.SetRange("Posting Date", 0D, CutOffDate);
                    DetailedEntry.FilterGroup(0);
                    Page.Run(Page::"Detailed Vendor Ledg. Entries", DetailedEntry);
                end;
            }
            action(SourceEntries)
            {
                Caption = 'Movimientos de origen';
                Image = Navigate;
                ToolTip = 'Abre solamente los movimientos de proyecto que forman el coste de esta fila.';

                trigger OnAction()
                var
                    SourcePage: Page "BP Cost Close Entries";
                begin
                    if Rec."Entry Count" = 0 then
                        exit;
                    SourcePage.SetBalanceGroup(CaseProjectId, CutOffDate, Rec);
                    SourcePage.Run();
                end;
            }
        }
        area(Promoted)
        {
            actionref(DetailedEntries_Promoted; DetailedEntries)
            {
            }
            actionref(SourceEntries_Promoted; SourceEntries)
            {
            }
        }
    }

    trigger OnOpenPage()
    var
        CostCloseCase: Record "BP Cost Close Case";
        BalanceMgt: Codeunit "BP Cost Close Balance Mgt.";
    begin
        if not CostCloseCase.Get(CaseProjectId) then
            Error(OpenFromCaseErr);
        CostCloseCase.CalcFields("Project No.");
        ProjectNo := CostCloseCase."Project No.";
        CutOffDate := CostCloseCase."Cut-off Date";
        BalanceMgt.BuildBalances(Rec, CostCloseCase);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        HasVendorEntry := Rec."Vendor Entry No." <> 0;
    end;

    procedure SetCase(ProjectId: Guid)
    begin
        CaseProjectId := ProjectId;
    end;

    var
        CaseProjectId: Guid;
        ProjectNo: Code[20];
        CutOffDate: Date;
        HasVendorEntry: Boolean;
        CaseCaptionLbl: Label 'Proyecto %1 · Corte %2', Comment = '%1 = número de proyecto; %2 = fecha de corte';
        OpenFromCaseErr: Label 'Abre los saldos de compras desde un expediente de liquidación de coste.';
}
