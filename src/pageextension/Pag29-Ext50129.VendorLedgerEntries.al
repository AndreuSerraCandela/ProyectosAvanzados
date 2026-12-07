/// <summary>
/// PageExtension Vendor Ledger Entries Ext (ID 50129) - Extiende Vendor Ledger Entries (29).
/// Añade acción para asociar documento a liquidar a los movimientos de Proyecto Movimiento Pago vinculados a los movimientos seleccionados.
/// </summary>
pageextension 50331 "Vendor Ledger Entries Ext" extends "Vendor Ledger Entries"
{
    actions
    {
        addfirst(Processing)
        {
            action(AsociarDocumentoLiquidar)
            {
                ApplicationArea = All;
                Caption = 'Asociar documento a liquidar';
                Image = ApplyEntries;
                ToolTip = 'Asocia un documento (pedido/factura) a liquidar a los movimientos de la tabla Proyecto Movimiento Pago vinculados a los movimientos de proveedor seleccionados.';

                trigger OnAction()
                var
                    PagosProyecto: Page "Pagos Proyecto";
                begin

                    PagosProyecto.SetDocumento(Rec."Document No.");
                    PagosProyecto.RunModal();

                    CurrPage.Update(false);
                end;
            }
            //Liquidar pago
            action(LiquidarPago)
            {
                ApplicationArea = All;
                Caption = 'Liquidar pago';
                Image = ApplyEntries;
                ToolTip = 'Actualiza los importes pagados y pendientes de los proyectos vinculados a las facturas y abonos seleccionados. No registra pagos.';

                trigger OnAction()
                var
                    GestionPagosProyecto: Codeunit "Gestión Pagos Proyecto";
                    VendorLedgerEntry: Record "Vendor Ledger Entry";
                begin
                    CurrPage.SetSelectionFilter(VendorLedgerEntry);
                    VendorLedgerEntry.SetFilter("Document Type", '%1|%2', VendorLedgerEntry."Document Type"::Invoice, VendorLedgerEntry."Document Type"::"Credit Memo");
                    if VendorLedgerEntry.FindSet() then begin
                        repeat
                            if VendorLedgerEntry.Open then
                                GestionPagosProyecto.ActualizarLiquidacionCompra(VendorLedgerEntry)
                            else begin
                                VendorLedgerEntry.CalcFields("Amount (LCY)");
                                GestionPagosProyecto.LiquidarPago(VendorLedgerEntry, VendorLedgerEntry."Amount (LCY)");
                            end;
                        until VendorLedgerEntry.Next() = 0;
                        CurrPage.Update(false);
                    end;
                end;
            }
        }
    }
}
