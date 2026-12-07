codeunit 50102 "Gestión Pagos Proyecto"
{
    Permissions = tableData "Job Ledger Entry" = rimd, TableData "Job Register" = rimd, TableData "Job Usage Link" = rimd, TableData "Detailed Employee Ledger Entry" = r,
                  tableData "Proyecto Movimiento Pago" = rim;
    // // Evento cuando se registra una línea de factura de compra
    // [EventSubscriber(ObjectType::Table, Database::"Purch. Inv. Line", 'OnAfterInsertEvent', '', false, false)]
    // local procedure OnAfterPurchInvLineInsert(var Rec: Record "Purch. Inv. Line")
    // var
    //     ProyectoFacturaCompra: Record "Proyecto Movimiento Pago";
    //     PurchInvHeader: Record "Purch. Inv. Header";
    //     VendorNo: Code[20];
    //     PurchaseLine: Record "Purchase Line";
    //     PreassignedNo: Code[20];
    //     JobAssignmentPercentage: Decimal;
    //     JobAssignmentAmount: Decimal;
    // begin

    //     // Si la línea tiene Job No., crear asignación automática
    //     if Rec."Job No." <> '' then begin
    //         if PurchInvHeader.Get(Rec."Document No.") then begin
    //             VendorNo := PurchInvHeader."Buy-from Vendor No.";
    //             PreassignedNo := PurchInvHeader."Pre-Assigned No.";
    //         end;

    //         ProyectoFacturaCompra.Init();
    //         ProyectoFacturaCompra."Document Type" := ProyectoFacturaCompra."Document Type"::Invoice;
    //         ProyectoFacturaCompra."Document No." := PurchInvHeader."Pre-Assigned No.";
    //         ProyectoFacturaCompra."Line No." := Rec."Line No.";
    //         ProyectoFacturaCompra."Job No." := Rec."Job No.";
    //         ProyectoFacturaCompra."Job Task No." := Rec."Job Task No.";
    //         ProyectoFacturaCompra."Job Planning Line No." := Rec."Job Planning Line No.";
    //         ProyectoFacturaCompra."Vendor No." := VendorNo;
    //         ProyectoFacturaCompra."Posted Document No." := Rec."Document No.";

    //         // Si hay campos de asignación, usarlos
    //         PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Invoice);
    //         PurchaseLine.SetRange("Document No.", PreassignedNo);
    //         PurchaseLine.SetRange("Line No.", Rec."Line No.");
    //         if PurchaseLine.FindFirst() then begin
    //             JobAssignmentPercentage := PurchaseLine."Job Assignment Percentage";
    //             JobAssignmentAmount := PurchaseLine."Job Assignment Amount";
    //         end else
    //             JobAssignmentAmount := Rec."Amount Including VAT";
    //         if JobAssignmentPercentage <> 0 then begin
    //             ProyectoFacturaCompra."Percentage" := JobAssignmentPercentage;
    //             JobAssignmentAmount := Rec."Amount Including VAT" * JobAssignmentPercentage / 100;
    //         end;
    //         if JobAssignmentAmount <> 0 then begin
    //             ProyectoFacturaCompra."Amount" := JobAssignmentAmount;
    //             ProyectoFacturaCompra."Base Amount" := JobAssignmentAmount / (1 + Rec."VAT %" / 100);
    //         end else begin
    //             // Si no hay asignación específica, asignar el 100% o el importe completo
    //             ProyectoFacturaCompra."Amount" := Rec."Amount Including VAT";
    //             ProyectoFacturaCompra."Base Amount" := Rec.Amount;

    //         end;
    //         ProyectoFacturaCompra.Insert(true);
    //     end;
    // end;
    // Evento cuando se registra una línea de factura de compra
    // [EventSubscriber(ObjectType::Table, Database::"Purch. Cr. Memo Line", 'OnAfterInsertEvent', '', false, false)]
    // local procedure OnAfterPurchCrMemoLineInsert(var Rec: Record "Purch. Cr. Memo Line")
    // var
    //     PurchaseLine: Record "Purchase Line";
    //     ProyectoFacturaCompra: Record "Proyecto Movimiento Pago";
    //     PurchCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
    //     VendorNo: Code[20];
    //     JobAssignmentAmount: Decimal;
    //     JobAssignmentPercentage: Decimal;
    //     PreassignedNo: Code[20];
    // begin
    //     if PurchCrMemoHeader.Get(Rec."Document No.") then
    //         PreassignedNo := PurchCrMemoHeader."Pre-Assigned No.";
    //     // Buscar la línea de compra original
    //     PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::"Credit Memo");
    //     PurchaseLine.SetRange("Document No.", PreassignedNo);
    //     PurchaseLine.SetRange("Line No.", Rec."Line No.");

    //     if PurchaseLine.FindFirst() then begin
    //         "JobAssignmentAmount" := PurchaseLine."Job Assignment Amount";
    //         JobAssignmentPercentage := PurchaseLine."Job Assignment Percentage";
    //     end else
    //         JobAssignmentAmount := -PurchCrMemoHeader."Amount Including VAT";

    //     // Si la línea tiene Job No., crear asignación automática
    //     if PurchaseLine."Job No." <> '' then begin
    //         if PurchCrMemoHeader.Get(Rec."Document No.") then
    //             VendorNo := PurchCrMemoHeader."Buy-from Vendor No.";

    //         ProyectoFacturaCompra.Init();
    //         ProyectoFacturaCompra."Document Type" := ProyectoFacturaCompra."Document Type"::"Credit Memo";
    //         ProyectoFacturaCompra."Document No." := PurchCrMemoHeader."Pre-Assigned No.";
    //         ProyectoFacturaCompra."Line No." := PurchaseLine."Line No.";
    //         ProyectoFacturaCompra."Job No." := PurchaseLine."Job No.";
    //         ProyectoFacturaCompra."Job Task No." := PurchaseLine."Job Task No.";
    //         ProyectoFacturaCompra."Job Planning Line No." := PurchaseLine."Job Planning Line No.";
    //         ProyectoFacturaCompra."Vendor No." := VendorNo;
    //         ProyectoFacturaCompra."Posted Document No." := Rec."Document No.";

    //         // Si hay campos de asignación, usarlos
    //         if JobAssignmentPercentage <> 0 then begin
    //             ProyectoFacturaCompra."Percentage" := JobAssignmentPercentage;
    //             JobAssignmentAmount := -Rec."Amount Including VAT" * JobAssignmentPercentage / 100;
    //         end;
    //         if JobAssignmentAmount <> 0 then begin
    //             ProyectoFacturaCompra."Amount" := -JobAssignmentAmount;
    //             ProyectoFacturaCompra."Base Amount" := -JobAssignmentAmount / (1 + Rec."VAT %" / 100);
    //         end else begin
    //             // Si no hay asignación específica, asignar el 100% o el importe completo
    //             ProyectoFacturaCompra."Amount" := -Rec."Amount Including VAT";
    //             ProyectoFacturaCompra."Base Amount" := -Rec.Amount;
    //         end;

    //         ProyectoFacturaCompra.Insert(true);
    //     end;
    // end;
    procedure LiquidarPago(var ProyectoFacturaCompra: Record "Proyecto Movimiento Pago")
    var
        JobLedgerEntry: Record "Job Ledger Entry";
    begin
        JobLedgerEntry.Get(ProyectoFacturaCompra."Job Entry No.");
        JobLedgerEntry.CalcFields("Amount Paid", "Base Amount Paid");
        JobLedgerEntry."Amount Pending" := JobLedgerEntry."Bruto Factura" - JobLedgerEntry."Amount Paid";
        JobLedgerEntry."Base Amount Pending" := JobLedgerEntry."Neto Factura" - JobLedgerEntry."Base Amount Paid";
        JobLedgerEntry.Modify();
    end;

    /// <summary>
    /// Recalcula Amount Pending y Base Amount Pending para los Job Ledger Entries pasados (p. ej. selección en página).
    /// Usa Bruto Factura / Neto Factura y los campos calculados Amount Paid / Base Amount Paid.
    /// </summary>
    procedure RecalcularImportePendiente(var JobLedgerEntry: Record "Job Ledger Entry")
    var
        PurchInvLine: Record "Purch. Inv. Line";
        PurchCrMemoLine: Record "Purch. Cr. Memo Line";
    begin
        if JobLedgerEntry.FindSet() then
            repeat
                JobLedgerEntry.CalcFields("Amount Paid", "Base Amount Paid");
                if jobledgerentry."Neto Factura" = 0 Then
                    JobLedgerEntry."Neto Factura" := JobLedgerEntry."Total Cost (LCY)";
                if jobledgerentry."Bruto Factura" = 0 Then begin
                    If PurchInvLine.Get(jobledgerentry."Document No.", jobledgerentry."Document Line No.") then begin
                        PurchInvLine.SetRange("Document No.", jobledgerentry."Document No.");
                        if PurchInvLine.FindFirst() then begin
                            JobLedgerEntry."Bruto Factura" := PurchInvLine."Amount Including VAT" - PurchInvLine."Retention Amount (IRPF)";
                            JobLedgerEntry."IGIC O IVA" := PurchInvLine."VAT %";
                            JobLedgerEntry."Importe IGIC O IVA" := PurchInvLine."Amount Including VAT" - PurchInvLine.Amount;
                            JobLedgerEntry.IRPF := PurchInvLine."Retention Amount (IRPF)";
                        end;
                    end else begin
                        if PurchCrMemoLine.Get(jobledgerentry."Document No.", jobledgerentry."Document Line No.") then begin
                            PurchCrMemoLine.SetRange("Document No.", jobledgerentry."Document No.");
                            if PurchCrMemoLine.FindFirst() then
                                JobLedgerEntry."Bruto Factura" := PurchCrMemoLine."Amount Including VAT" - PurchCrMemoLine."Retention Amount (IRPF)";
                            JobLedgerEntry."IGIC O IVA" := PurchCrMemoLine."VAT %";
                            JobLedgerEntry."Importe IGIC O IVA" := PurchCrMemoLine."Amount Including VAT" - PurchCrMemoLine.Amount;
                            JobLedgerEntry.IRPF := PurchCrMemoLine."Retention Amount (IRPF)";
                        end;
                    end;
                end;
                JobLedgerEntry."Amount Pending" := JobLedgerEntry."Bruto Factura" - JobLedgerEntry."Amount Paid";
                JobLedgerEntry."Base Amount Pending" := JobLedgerEntry."Neto Factura" - JobLedgerEntry."Base Amount Paid";
                JobLedgerEntry.Modify();
            until JobLedgerEntry.Next() = 0;
    end;

    /// <summary>
    /// Liquida uno o varios movimientos de empleado de proyecto: crea registros en Proyecto Movimiento Pago
    /// que relacionan cada Employee Ledger Entry seleccionado (con Job No. informado) con su Job Ledger Entry.
    /// </summary>
    procedure CrearProyectoMovimientoPagoDesdeEmpleado(var EmployeeLedgerEntry: Record "Employee Ledger Entry")
    var
        ProyectoMovimientoPago: Record "Proyecto Movimiento Pago";
        JobLedgerEntry: Record "Job Ledger Entry";
        AmountToApply: Decimal;
        ImporteTotal: Decimal;
    begin
        if not EmployeeLedgerEntry.FindSet() then
            exit;
        repeat
            if true then begin
                // Evitar duplicados: ya existe un pago para este movimiento de empleado (Entry No. = Employee Ledger Entry = G/L Entry)
                ProyectoMovimientoPago.Reset();
                ProyectoMovimientoPago.SetRange("Document Type", ProyectoMovimientoPago."Document Type"::" ");
                ProyectoMovimientoPago.SetRange("Entry No.", EmployeeLedgerEntry."Entry No.");
                if not ProyectoMovimientoPago.FindFirst() then begin
                    // Buscar el Job Ledger Entry: primero por Employee Entry No., luego por Job/Task/Planning Line
                    JobLedgerEntry.Reset();
                    JobLedgerEntry.SetRange("Employee Entry No.", EmployeeLedgerEntry."Entry No.");
                    if not JobLedgerEntry.FindFirst() then begin
                        JobLedgerEntry.Reset();
                        JobLedgerEntry.SetRange("Job No.", EmployeeLedgerEntry."Job No.");
                        JobLedgerEntry.SetRange("Job Task No.", EmployeeLedgerEntry."Job Task No.");
                        JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
                    end;
                    if JobLedgerEntry.FindFirst() then begin
                        ImporteTotal := JobLedgerEntry."Bruto Factura";
                        // Importe a liquidar: valor absoluto del movimiento de empleado
                        EmployeeLedgerEntry.CalcFields("Original Amount");
                        AmountToApply := Abs(EmployeeLedgerEntry."Original Amount");
                        if AmountToApply = 0 then
                            AmountToApply := Abs(EmployeeLedgerEntry.Amount);
                        If EmployeeLedgerEntry."Tipo Mov. Empleado" = EmployeeLedgerEntry."Tipo Mov. Empleado"::Nomina Then begin
                            AmountToApply := ImporteTotal - Irpf(EmployeeLedgerEntry);

                        end;
                        if EmployeeLedgerEntry."Tipo Mov. Empleado" = EmployeeLedgerEntry."Tipo Mov. Empleado"::IRPF Then begin
                            AmountToApply := Irpf(EmployeeLedgerEntry);
                        end;
                        // Crear Proyecto Movimiento Pago (documento blanco = origen empleado)
                        ProyectoMovimientoPago.Init();
                        ProyectoMovimientoPago."Document Type" := ProyectoMovimientoPago."Document Type"::" ";
                        ProyectoMovimientoPago."Document No." := EmployeeLedgerEntry."Document No.";
                        ProyectoMovimientoPago."Line No." := EmployeeLedgerEntry."Entry No.";
                        ProyectoMovimientoPago."Job No." := EmployeeLedgerEntry."Job No.";
                        ProyectoMovimientoPago."Job Task No." := EmployeeLedgerEntry."Job Task No.";
                        ProyectoMovimientoPago."Job Planning Line No." := EmployeeLedgerEntry."Job Planning Line No.";
                        ProyectoMovimientoPago."Entry No." := EmployeeLedgerEntry."Entry No.";
                        ProyectoMovimientoPago."Job Entry No." := JobLedgerEntry."Entry No.";
                        ProyectoMovimientoPago."Amount Paid" := AmountToApply;
                        ProyectoMovimientoPago."Base Amount Paid" := AmountToApply;
                        ProyectoMovimientoPago."Posted Document No." := EmployeeLedgerEntry."Document No.";
                        ProyectoMovimientoPago.Producción := JobLedgerEntry.Producción;
                        ProyectoMovimientoPago.ValidatePaymentAmounts();
                        If ProyectoMovimientoPago.Insert(true) Then;
                    end;
                end;
            end;
        until EmployeeLedgerEntry.Next() = 0;
    end;

    procedure LiquidarPago(var VendorLedgerEntry: Record "Vendor Ledger Entry"; PaymentAmount: Decimal)
    begin
        if ActualizarLiquidacionCompra(VendorLedgerEntry) then
            exit;
        LiquidarDocumentoAsociado(VendorLedgerEntry, PaymentAmount);
    end;

    procedure ActualizarLiquidacionCompra(VendorLedgerEntry: Record "Vendor Ledger Entry"): Boolean
    var
        PurchInvHeader: Record "Purch. Inv. Header";
        PurchInvLine: Record "Purch. Inv. Line";
        PurchCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
        PurchCrMemoLine: Record "Purch. Cr. Memo Line";
        LiquidatedRatio: Decimal;
        Updated: Boolean;
    begin
        if not (VendorLedgerEntry."Document Type" in [VendorLedgerEntry."Document Type"::Invoice, VendorLedgerEntry."Document Type"::"Credit Memo"]) then
            exit(false);

        VendorLedgerEntry.SetRange("Date Filter");
        VendorLedgerEntry.CalcFields("Original Amount", "Remaining Amount");
        if VendorLedgerEntry."Original Amount" = 0 then
            exit(false);

        // Saldo acumulado en divisa del documento: incluye las aplicaciones y sus desliquidaciones.
        // No equivale a un justificante de pago: también incluye abonos y otros ajustes de liquidación.
        LiquidatedRatio := 1 - VendorLedgerEntry."Remaining Amount" / VendorLedgerEntry."Original Amount";
        if LiquidatedRatio < 0 then
            LiquidatedRatio := 0;
        if LiquidatedRatio > 1 then
            LiquidatedRatio := 1;
        case VendorLedgerEntry."Document Type" of
            VendorLedgerEntry."Document Type"::Invoice:
                begin
                    if not PurchInvHeader.Get(VendorLedgerEntry."Document No.") then
                        exit(false);
                    if PurchInvHeader."Pay-to Vendor No." <> VendorLedgerEntry."Vendor No." then
                        exit(false);
                    PurchInvLine.SetRange("Document No.", PurchInvHeader."No.");
                    PurchInvLine.SetFilter("Job No.", '<>%1', '');
                    if PurchInvLine.FindSet() then
                        repeat
                            if ActualizarLiquidacionLineaCompra(VendorLedgerEntry, PurchInvLine."Line No.", PurchInvLine."Job No.", PurchInvLine."Job Task No.",
                                PurchInvLine."Job Planning Line No.", PurchInvLine."Amount Including VAT" - PurchInvLine."Retention Amount (IRPF)",
                                PurchInvLine.Amount, LiquidatedRatio)
                            then
                                Updated := true;
                        until PurchInvLine.Next() = 0;
                end;
            VendorLedgerEntry."Document Type"::"Credit Memo":
                begin
                    if not PurchCrMemoHeader.Get(VendorLedgerEntry."Document No.") then
                        exit(false);
                    if PurchCrMemoHeader."Pay-to Vendor No." <> VendorLedgerEntry."Vendor No." then
                        exit(false);
                    PurchCrMemoLine.SetRange("Document No.", PurchCrMemoHeader."No.");
                    PurchCrMemoLine.SetFilter("Job No.", '<>%1', '');
                    if PurchCrMemoLine.FindSet() then
                        repeat
                            if ActualizarLiquidacionLineaCompra(VendorLedgerEntry, PurchCrMemoLine."Line No.", PurchCrMemoLine."Job No.", PurchCrMemoLine."Job Task No.",
                                PurchCrMemoLine."Job Planning Line No.", -(PurchCrMemoLine."Amount Including VAT" - PurchCrMemoLine."Retention Amount (IRPF)"),
                                -PurchCrMemoLine.Amount, LiquidatedRatio)
                            then
                                Updated := true;
                        until PurchCrMemoLine.Next() = 0;
                end;
        end;
        exit(Updated);
    end;

    local procedure ActualizarLiquidacionLineaCompra(VendorLedgerEntry: Record "Vendor Ledger Entry"; LineNo: Integer; JobNo: Code[20]; JobTaskNo: Code[20]; JobPlanningLineNo: Integer; GrossAmount: Decimal; BaseAmount: Decimal; LiquidatedRatio: Decimal): Boolean
    var
        JobLedgerEntry: Record "Job Ledger Entry";
        ProjectPayment: Record "Proyecto Movimiento Pago";
        PaidAmount: Decimal;
        BasePaidAmount: Decimal;
        Exists: Boolean;
    begin
        JobLedgerEntry.SetRange("Job No.", JobNo);
        JobLedgerEntry.SetRange("Job Task No.", JobTaskNo);
        JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
        JobLedgerEntry.SetRange("Document No.", VendorLedgerEntry."Document No.");
        JobLedgerEntry.SetRange("Document Line No.", LineNo);
        if not JobLedgerEntry.FindFirst() then
            exit(false);

        PaidAmount := GrossAmount * LiquidatedRatio;
        BasePaidAmount := BaseAmount * LiquidatedRatio;

        // Mantener la clave histórica: una fila por línea de compra y movimiento de proveedor.
        Exists := ProjectPayment.Get(VendorLedgerEntry."Document Type", VendorLedgerEntry."Document No.", LineNo, JobNo, JobPlanningLineNo, VendorLedgerEntry."Entry No.");
        if not Exists then begin
            ProjectPayment.Init();
            ProjectPayment."Document Type" := VendorLedgerEntry."Document Type";
            ProjectPayment."Document No." := VendorLedgerEntry."Document No.";
            ProjectPayment."Line No." := LineNo;
            ProjectPayment."Job No." := JobNo;
            ProjectPayment."Job Planning Line No." := JobPlanningLineNo;
            ProjectPayment."Entry No." := VendorLedgerEntry."Entry No.";
        end;
        if Exists or (PaidAmount <> 0) or (BasePaidAmount <> 0) then
            if not Exists or (ProjectPayment."Amount Paid" <> PaidAmount) or (ProjectPayment."Base Amount Paid" <> BasePaidAmount) or
                (ProjectPayment."Posted Document No." <> VendorLedgerEntry."Document No.") or (ProjectPayment."Job Entry No." <> JobLedgerEntry."Entry No.") or
                (ProjectPayment."Vendor No." <> VendorLedgerEntry."Vendor No.") or (ProjectPayment."Job Task No." <> JobTaskNo)
            then begin
                ProjectPayment."Job Task No." := JobTaskNo;
                ProjectPayment."Job Entry No." := JobLedgerEntry."Entry No.";
                ProjectPayment."Vendor No." := VendorLedgerEntry."Vendor No.";
                ProjectPayment."Posted Document No." := VendorLedgerEntry."Document No.";
                ProjectPayment.Producción := JobLedgerEntry.Producción;
                ProjectPayment."Amount Paid" := PaidAmount;
                ProjectPayment."Base Amount Paid" := BasePaidAmount;
                // Reflejar una liquidación registrada no crea una asignación manual ni exige reabrir el proyecto.
                if Exists then
                    ProjectPayment.Modify(false)
                else
                    ProjectPayment.Insert(false);
            end;

        JobLedgerEntry.CalcFields("Amount Paid", "Base Amount Paid");
        if (JobLedgerEntry."Amount Pending" <> JobLedgerEntry."Bruto Factura" - JobLedgerEntry."Amount Paid") or
            (JobLedgerEntry."Base Amount Pending" <> JobLedgerEntry."Neto Factura" - JobLedgerEntry."Base Amount Paid")
        then begin
            JobLedgerEntry."Amount Pending" := JobLedgerEntry."Bruto Factura" - JobLedgerEntry."Amount Paid";
            JobLedgerEntry."Base Amount Pending" := JobLedgerEntry."Neto Factura" - JobLedgerEntry."Base Amount Paid";
            JobLedgerEntry.Modify(false);
        end;
        exit(true);
    end;

    local procedure LiquidarDocumentoAsociado(var VendorLedgerEntry: Record "Vendor Ledger Entry"; PaymentAmount: Decimal)
    var
        ProyectoFacturaCompra: Record "Proyecto Movimiento Pago";
        PurchInvLine: Record "Purch. Inv. Line";
        TotalInvoiceAmount: Decimal;
        ProjectPaymentAmount: Decimal;
        JobLedgerEntry: Record "Job Ledger Entry";
        Salir: Boolean;
    begin
        Case VendorLedgerEntry."Document Type" of
            VendorLedgerEntry."Document Type"::Bill:
                begin
                    TotalInvoiceAmount := 0;
                    PurchInvLine.SetRange("Document No.", VendorLedgerEntry."Document No.");
                    if PurchInvLine.FindSet() then
                        repeat
                            TotalInvoiceAmount += PurchInvLine."Amount Including VAT" - PurchInvLine."Retention Amount (IRPF)";

                        until PurchInvLine.Next() = 0;
                    if TotalInvoiceAmount = 0 then
                        exit;
                    ProjectPaymentAmount := abs(PaymentAmount / TotalInvoiceAmount);
                    If ProjectPaymentAmount > 0.9999 then ProjectPaymentAmount := 1;
                    If ProjectPaymentAmount > 1 then ProjectPaymentAmount := 1;
                    if PurchInvLine.FindFirst() then
                        repeat
                            jobledgerentry.SetRange("Entry Type", jobledgerentry."Entry Type"::Usage);
                            jobledgerentry.SetRange("Document No.", VendorLedgerEntry."Document No.");
                            jobledgerentry.SetRange("Document Line No.", PurchInvLine."Line No.");
                            If jobledgerentry.FindFirst() then begin
                                ProyectoFacturaCompra.Init();
                                ProyectoFacturaCompra."Document Type" := ProyectoFacturaCompra."Document Type"::Invoice;
                                ProyectoFacturaCompra."Document No." := VendorLedgerEntry."Document No.";
                                ProyectoFacturaCompra."Line No." := PurchInvLine."Line No.";
                                ProyectoFacturaCompra."Job No." := PurchInvLine."Job No.";
                                ProyectoFacturaCompra."Job Task No." := PurchInvLine."Job Task No.";
                                ProyectoFacturaCompra."Job Planning Line No." := PurchInvLine."Job Planning Line No.";
                                ProyectoFacturaCompra."Vendor No." := VendorLedgerEntry."Vendor No.";
                                ProyectoFacturaCompra."Entry No." := VendorLedgerEntry."Entry No.";
                                ProyectoFacturaCompra."Amount Paid" := -ProjectPaymentAmount * (PurchInvLine."Amount Including VAT" - PurchInvLine."Retention Amount (IRPF)");
                                ProyectoFacturaCompra."Base Amount Paid" := -ProjectPaymentAmount * PurchInvLine.Amount;
                                ProyectoFacturaCompra."Job Entry No." := jobledgerentry."Entry No.";
                                ProyectoFacturaCompra."Job Planning Line No." := PurchInvLine."Job Planning Line No.";
                                ProyectoFacturaCompra.Producción := jobledgerentry.Producción;
                                If ProyectoFacturaCompra.Insert(true) Then;
                                Salir := true;
                            end;
                        until PurchInvLine.Next() = 0;

                end;
        end;
        if Salir then begin
            jobledgerentry.Reset();
            jobledgerentry.SetRange("Entry Type", jobledgerentry."Entry Type"::Usage);
            jobledgerentry.SetRange("Document No.", VendorLedgerEntry."Document No.");
            jobledgerentry.CalcFields("Amount Paid", "Base Amount Paid");
            if jobledgerentry.FindFirst() then begin
                jobledgerentry.CalcFields("Amount Paid", "Base Amount Paid");
                jobledgerentry."Amount Pending" := jobledgerentry."Bruto Factura" - jobledgerentry."Amount Paid";
                jobledgerentry."Base Amount Pending" := jobledgerentry."Neto Factura" - jobledgerentry."Base Amount Paid";
                jobledgerentry.Modify();
            end;
            exit;
        end;

        //Buscar el documento a liquidar
        TotalInvoiceAmount := 0;
        JobLedgerEntry.SetRange("Document to Liquidate", VendorLedgerEntry."Document No.");
        if JobLedgerEntry.FindSet() then
            repeat
                TotalInvoiceAmount += JobLedgerEntry."Bruto Factura";
            until JobLedgerEntry.Next() = 0;
        if TotalInvoiceAmount = 0 then
            exit;
        ProjectPaymentAmount := abs(TotalInvoiceAmount) / TotalInvoiceAmount;
        if JobLedgerEntry.FindFirst() then
            repeat
                ProyectoFacturaCompra.Init();
                ProyectoFacturaCompra."Document No." := VendorLedgerEntry."Document No.";
                ProyectoFacturaCompra."Line No." := JobLedgerEntry."Document Line No.";
                ProyectoFacturaCompra."Job No." := JobLedgerEntry."Job No.";
                ProyectoFacturaCompra."Job Task No." := JobLedgerEntry."Job Task No.";
                ProyectoFacturaCompra."Vendor No." := VendorLedgerEntry."Vendor No.";
                ProyectoFacturaCompra."Entry No." := VendorLedgerEntry."Entry No.";
                ProyectoFacturaCompra."Amount Paid" := -ProjectPaymentAmount * JobLedgerEntry."Bruto Factura";
                ProyectoFacturaCompra."Base Amount Paid" := -ProjectPaymentAmount * JobLedgerEntry."Neto Factura";
                ProyectoFacturaCompra."Job Entry No." := JobLedgerEntry."Entry No.";
                ProyectoFacturaCompra.Producción := JobLedgerEntry.Producción;
                If ProyectoFacturaCompra.Insert(true) Then;
                Salir := true;
            until JobLedgerEntry.Next() = 0;


    end;
    //Evento cuando se registra un pago
    [EventSubscriber(ObjectType::Table, Database::"Detailed Vendor Ledg. Entry", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterDetailedVendorLedgEntryInsert(var Rec: Record "Detailed Vendor Ledg. Entry")
    var
        VendorLedgerEntry: Record "Vendor Ledger Entry";
    begin
        if Rec.IsTemporary() or (Rec.Amount = 0) then
            exit;
        if not VendorLedgerEntry.Get(Rec."Vendor Ledger Entry No.") then
            exit;

        if Rec."Entry Type" <> Rec."Entry Type"::"Initial Entry" then
            if ActualizarLiquidacionCompra(VendorLedgerEntry) then
                exit;

        // Conservar el circuito anterior para efectos y para documentos asociados manualmente.
        if (VendorLedgerEntry."Document Type" = VendorLedgerEntry."Document Type"::Bill) or
            ((Rec."Entry Type" = Rec."Entry Type"::Application) and not Rec.Unapplied)
        then
            LiquidarDocumentoAsociado(VendorLedgerEntry, -Rec.Amount);
    end;

    // Procedimiento para crear asignación manual desde línea de compra
    // procedure CreateProjectAssignment(PurchaseLine: Record "Purch. Inv. Line"; JobNo: Code[20]; JobTaskNo: Code[20]; JobPlanningLineNo: Integer; Percentage: Decimal; Amount: Decimal; BaseAmount: Decimal; EntryNo: Integer)
    // var
    //     ProyectoFacturaCompra: Record "Proyecto Movimiento Pago";
    //     ProyectoFacturaCompraOld: Record "Proyecto Movimiento Pago";
    //     PurchaseHeader: Record "Purch. Inv. Header";
    //     VendorNo: Code[20];
    //     Importe: Decimal;
    //     JobPlaningLine: Record "Job Planning Line";
    //     NewProyectoFacturaCompra: Record "Proyecto Movimiento Pago" temporary;
    //     AmoindPaid: Decimal;
    // begin
    //     if JobNo = '' then
    //         exit;

    //     if PurchaseHeader.Get(PurchaseLine."Document No.") then
    //         VendorNo := PurchaseHeader."Buy-from Vendor No.";
    //     ProyectoFacturaCompra.SetRange("Document Type", ProyectoFacturaCompra."Document Type"::Invoice);
    //     ProyectoFacturaCompra.SetRange("Document No.", PurchaseLine."Document No.");
    //     ProyectoFacturaCompra.Setrange("Line No.", PurchaseLine."Line No.");
    //     ProyectoFacturaCompra.Setrange("Job No.", JobNo);
    //     ProyectoFacturaCompra.Setrange("Job Task No.", JobTaskNo);
    //     ProyectoFacturaCompra.Setrange("Job Planning Line No.", JobPlanningLineNo);
    //     ProyectoFacturaCompra.SetRange("Entry No.", EntryNo);
    //     ProyectoFacturaCompra.DeleteAll();
    //     ProyectoFacturaCompra.SetRange("Entry No.", 0);
    //     If ProyectoFacturaCompra.FindSet() Then begin

    //         NewProyectoFacturaCompra.TransferFields(ProyectoFacturaCompra);
    //         NewProyectoFacturaCompra.Insert();
    //     end;
    //     ProyectoFacturaCompra.DeleteAll();
    //     ProyectoFacturaCompra.Init();
    //     ProyectoFacturaCompra := NewProyectoFacturaCompra;

    //     ProyectoFacturaCompra."Document Type" := ProyectoFacturaCompra."Document Type"::Invoice;
    //     If ProyectoFacturaCompra."Document No." = '' Then
    //         ProyectoFacturaCompra."Document No." := PurchaseLine."Document No.";
    //     ProyectoFacturaCompra."Line No." := PurchaseLine."Line No.";
    //     ProyectoFacturaCompra."Job No." := JobNo;
    //     ProyectoFacturaCompra."Job Task No." := JobTaskNo;
    //     ProyectoFacturaCompra."Job Planning Line No." := JobPlanningLineNo;
    //     ProyectoFacturaCompra."Vendor No." := VendorNo;
    //     ProyectoFacturaCompra."Entry No." := EntryNo;


    //     if Percentage <> 0 then
    //         ProyectoFacturaCompra.Validate("Percentage", Percentage)

    //     else if Amount <> 0 then
    //         ProyectoFacturaCompra.Validate("Amount", Amount)
    //     else
    //         Error('Debe especificar un porcentaje o un importe.');
    //     ProyectoFacturaCompra."Amount Paid" := Amount;
    //     ProyectoFacturaCompra."Base Amount" := BaseAmount;
    //     ProyectoFacturaCompraOld.SetRange("Document Type", ProyectoFacturaCompra."Document Type");
    //     ProyectoFacturaCompraOld.SetRange("Document No.", ProyectoFacturaCompra."Document No.");
    //     ProyectoFacturaCompraOld.Setrange("Line No.", PurchaseLine."Line No.");
    //     ProyectoFacturaCompraOld.Setrange("Job No.", JobNo);
    //     ProyectoFacturaCompraOld.Setrange("Job Task No.", JobTaskNo);
    //     ProyectoFacturaCompraOld.Setrange("Job Planning Line No.", JobPlanningLineNo);
    //     ProyectoFacturaCompraOld.SetFilter("Entry No.", '<>%1', EntryNo);
    //     If ProyectoFacturaCompraOld.FindFirst() Then
    //         repeat
    //             Importe += ProyectoFacturaCompraOld."Amount Paid";
    //         Until ProyectoFacturaCompraOld.Next() = 0;
    //     AmoindPaid += Importe;
    //     If JobPlaningLine.Get(JobNo, JobTaskNo, JobPlanningLineNo) Then
    //         ProyectoFacturaCompra."Amount Pending" := JobPlaningLine."total Cost" - AmoindPaid;
    //     ProyectoFacturaCompra."Base Amount Pending" := ProyectoFacturaCompra."Base Amount" - ProyectoFacturaCompra."Base Amount Paid";
    //     ProyectoFacturaCompra.Insert;
    // end;

    /// <summary>
    /// Genera movimientos de empleado para líneas de planificación de proyecto relacionadas con el recurso del empleado
    /// </summary>
    // procedure GenerateEmployeeEntriesForJobPlanningLines(EmployeeLedgerEntry: Record "Employee Ledger Entry")
    // var
    //     Employee: Record Employee;
    //     JobPlanningLine: Record "Job Planning Line";
    // begin
    //     if not Employee.Get(EmployeeLedgerEntry."Employee No.") then
    //         exit;

    //     if Employee."Resource No." = '' then
    //         exit;

    //     // Buscar líneas de planificación de tipo Resource relacionadas con el recurso del empleado
    //     // que sean de tipo Billable o Both Budget and Billable y que no tengan Employee Entry No. asignado
    //     JobPlanningLine.SetRange("No.", Employee."Resource No.");
    //     JobPlanningLine.SetRange(Type, JobPlanningLine.Type::Resource);
    //     JobPlanningLine.SetFilter("Line Type", '%1|%2', JobPlanningLine."Line Type"::Billable, JobPlanningLine."Line Type"::"Both Budget and Billable");
    //     JobPlanningLine.SetRange("Employee Entry No.", 0);
    //     JobPlanningLine.SetRange("Usage Link", true);

    //     if JobPlanningLine.FindSet() then
    //         repeat
    //             // Crear movimiento de empleado para esta línea de planificación
    //             CreateEmployeeEntryFromJobPlanningLine(JobPlanningLine, EmployeeLedgerEntry);
    //         until JobPlanningLine.Next() = 0;
    // end;

    /// <summary>
    /// Crea un movimiento de empleado desde una línea de planificación y un registro en ProyectoFacturaCompra
    /// </summary>
    // local procedure CreateEmployeeEntryFromJobPlanningLine(JobPlanningLine: Record "Job Planning Line"; SourceEmployeeLedgerEntry: Record "Employee Ledger Entry")
    // var
    //     NewEmployeeLedgerEntry: Record "Employee Ledger Entry";
    // begin
    //     // Verificar que no exista ya un movimiento para esta línea
    //     if JobPlanningLine."Employee Entry No." <> 0 then
    //         exit;

    //     // Crear nuevo movimiento de empleado basado en el movimiento fuente
    //     NewEmployeeLedgerEntry.Init();
    //     NewEmployeeLedgerEntry."Employee No." := SourceEmployeeLedgerEntry."Employee No.";
    //     NewEmployeeLedgerEntry."Posting Date" := SourceEmployeeLedgerEntry."Posting Date";
    //     NewEmployeeLedgerEntry."Document Type" := SourceEmployeeLedgerEntry."Document Type";
    //     NewEmployeeLedgerEntry."Document No." := SourceEmployeeLedgerEntry."Document No.";
    //     NewEmployeeLedgerEntry."Currency Code" := SourceEmployeeLedgerEntry."Currency Code";
    //     NewEmployeeLedgerEntry.Amount := JobPlanningLine."Total Cost (LCY)";
    //     NewEmployeeLedgerEntry."Remaining Amount" := NewEmployeeLedgerEntry.Amount;
    //     NewEmployeeLedgerEntry."Original Amount" := NewEmployeeLedgerEntry.Amount;
    //     NewEmployeeLedgerEntry."Job No." := JobPlanningLine."Job No.";
    //     NewEmployeeLedgerEntry."Job Task No." := JobPlanningLine."Job Task No.";
    //     NewEmployeeLedgerEntry."Job Planning Line No." := JobPlanningLine."Line No.";
    //     NewEmployeeLedgerEntry.Insert(true);

    //     // Actualizar la línea de planificación con el número de movimiento de empleado
    //     JobPlanningLine."Employee Entry No." := NewEmployeeLedgerEntry."Entry No.";
    //     JobPlanningLine.Modify();

    //     // Crear registro en ProyectoFacturaCompra para esta línea
    //     //CreateProyectoFacturaCompraFromEmployeeEntry(NewEmployeeLedgerEntry, JobPlanningLine);
    // end;

    /// <summary>
    /// Crea un registro en ProyectoFacturaCompra desde un movimiento de empleado
    /// </summary>
    // local procedure CreateProyectoFacturaCompraFromEmployeeEntry(EmployeeLedgerEntry: Record "Employee Ledger Entry"; JobPlanningLine: Record "Job Planning Line")
    // var
    //     ProyectoFacturaCompra: Record "Proyecto Movimiento Pago";
    // begin
    //     // Verificar que no exista ya un registro para esta combinación
    //     ProyectoFacturaCompra.SetRange("Document Type", ProyectoFacturaCompra."Document Type"::" ");
    //     ProyectoFacturaCompra.SetRange("Document No.", EmployeeLedgerEntry."Document No.");
    //     ProyectoFacturaCompra.SetRange("Line No.", 0);
    //     ProyectoFacturaCompra.SetRange("Job No.", JobPlanningLine."Job No.");
    //     ProyectoFacturaCompra.SetRange("Job Task No.", JobPlanningLine."Job Task No.");
    //     ProyectoFacturaCompra.SetRange("Job Planning Line No.", JobPlanningLine."Line No.");
    //     ProyectoFacturaCompra.SetRange("Entry No.", EmployeeLedgerEntry."Entry No.");

    //     if ProyectoFacturaCompra.FindFirst() then
    //         exit;

    //     // Crear nuevo registro
    //     ProyectoFacturaCompra.Init();
    //     ProyectoFacturaCompra."Document Type" := ProyectoFacturaCompra."Document Type"::" ";
    //     ProyectoFacturaCompra."Document No." := EmployeeLedgerEntry."Document No.";
    //     ProyectoFacturaCompra."Line No." := 0;
    //     ProyectoFacturaCompra."Job No." := JobPlanningLine."Job No.";
    //     ProyectoFacturaCompra."Job Task No." := JobPlanningLine."Job Task No.";
    //     ProyectoFacturaCompra."Job Planning Line No." := JobPlanningLine."Line No.";
    //     ProyectoFacturaCompra."Entry No." := EmployeeLedgerEntry."Entry No.";
    //     ProyectoFacturaCompra."Amount" := JobPlanningLine."Total Cost (LCY)";
    //     ProyectoFacturaCompra."Amount Paid" := 0;
    //     ProyectoFacturaCompra."Amount Pending" := ProyectoFacturaCompra."Amount";
    //     ProyectoFacturaCompra."Base Amount" := JobPlanningLine."Total Cost (LCY)";
    //     ProyectoFacturaCompra."Base Amount Paid" := 0;
    //     ProyectoFacturaCompra."Base Amount Pending" := ProyectoFacturaCompra."Amount";
    //     ProyectoFacturaCompra.Insert(true);
    // end;

    /// <summary>
    /// Procesa un movimiento de empleado que está relacionado con un proyecto
    /// </summary>
    // local procedure ProcessEmployeeEntryForProject(EmployeeLedgerEntry: Record "Employee Ledger Entry")
    // var
    //     JobPlanningLine: Record "Job Planning Line";
    // begin
    //     if not JobPlanningLine.Get(EmployeeLedgerEntry."Job No.", EmployeeLedgerEntry."Job Task No.", EmployeeLedgerEntry."Job Planning Line No.") then
    //         exit;

    //     // Actualizar la línea de planificación con el número de movimiento de empleado si no está asignado
    //     if JobPlanningLine."Employee Entry No." = 0 then begin
    //         JobPlanningLine."Employee Entry No." := EmployeeLedgerEntry."Entry No.";
    //         JobPlanningLine.Modify();
    //     end;

    //     // Crear o actualizar registro en ProyectoFacturaCompra
    //     CreateProyectoFacturaCompraFromEmployeeEntry(EmployeeLedgerEntry, JobPlanningLine);
    // end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", OnPostEmployeeOnAfterPostDtldEmplLedgEntries, '', false, false)]
    local procedure OnPostEmployeeOnAfterPostDtldEmplLedgEntries(GenJournalLine: Record "Gen. Journal Line"; var EmployeeLedgerEntry: Record "Employee Ledger Entry"; var DtldLedgEntryInserted: Boolean)
    begin
        // Los mov. de empleado no crean mov. de proyecto (eso lo hace la contabilización de nóminas por Coste).
        // Al pagar en banco: Proyecto Mov. Pago solo para mov. de proyecto ya existentes ligados al mov. liquidado.
        if GenJournalLine."Document Type" = GenJournalLine."Document Type"::Payment then
            GenerarProyectoMovPagoParaEmpleadoLiquidado(EmployeeLedgerEntry);
    end;

    /// <summary>
    /// Al liquidar el pago bancario, crea Proyecto Mov. Pago para cada mov. de proyecto
    /// cuyo Employee Entry No. coincide con un mov. de empleado de nómina que se está liquidando.
    /// </summary>
    local procedure GenerarProyectoMovPagoParaEmpleadoLiquidado(EmployeeLedgerEntryPayment: Record "Employee Ledger Entry")
    var
        DtldEmplLedgEntry: Record "Detailed Employee Ledger Entry";
        EmplLedgEntryLiquidado: Record "Employee Ledger Entry";
    begin
        DtldEmplLedgEntry.SetRange("Employee Ledger Entry No.", EmployeeLedgerEntryPayment."Entry No.");
        DtldEmplLedgEntry.SetRange("Entry Type", DtldEmplLedgEntry."Entry Type"::Application);
        if DtldEmplLedgEntry.FindSet() then
            repeat
                If DtldEmplLedgEntry."Applied Empl. Ledger Entry No." <> EmployeeLedgerEntryPayment."Entry No." then begin


                    if EmplLedgEntryLiquidado.Get(DtldEmplLedgEntry."Applied Empl. Ledger Entry No.") then
                        CrearProyectoMovPagoPorEmpleadoLiquidado(EmplLedgEntryLiquidado, EmployeeLedgerEntryPayment);
                end;
            until DtldEmplLedgEntry.Next() = 0;
        DtldEmplLedgEntry.SetFilter("Employee Ledger Entry No.", '<>%1', EmployeeLedgerEntryPayment."Entry No.");
        DtldEmplLedgEntry.SetRange("Applied Empl. Ledger Entry No.", EmployeeLedgerEntryPayment."Entry No.");
        DtldEmplLedgEntry.SetRange("Entry Type", DtldEmplLedgEntry."Entry Type"::Application);
        if DtldEmplLedgEntry.FindSet() then
            repeat


                if EmplLedgEntryLiquidado.Get(DtldEmplLedgEntry."Employee Ledger Entry No.") then
                    CrearProyectoMovPagoPorEmpleadoLiquidado(EmplLedgEntryLiquidado, EmployeeLedgerEntryPayment);

            until DtldEmplLedgEntry.Next() = 0;
    end;

    local procedure CrearProyectoMovPagoPorEmpleadoLiquidado(EmplLedgEntryLiquidado: Record "Employee Ledger Entry"; EmployeeLedgerEntryPayment: Record "Employee Ledger Entry")
    var
        JobLedgerEntry: Record "Job Ledger Entry";
    begin
        JobLedgerEntry.Reset();
        JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
        JobLedgerEntry.SetRange("Employee Entry No.", EmplLedgEntryLiquidado."Entry No.");
        //Ojo, aqui hay un problema, el mov de irpf no estará en el proyecto, será uno menos
        If EmplLedgEntryLiquidado."Tipo Mov. Empleado" = EmplLedgEntryLiquidado."Tipo Mov. Empleado"::IRPF Then
            JobLedgerEntry.SetRange("Employee Entry No.", MovNomina(EmplLedgEntryLiquidado));

        if JobLedgerEntry.FindSet() then
            repeat
                CrearProyectoMovimientoPagoDesdeJLE(JobLedgerEntry, EmployeeLedgerEntryPayment, EmplLedgEntryLiquidado);
            until JobLedgerEntry.Next() = 0;
    end;



    local procedure Irpf(EmployeeLedgerEntryPayment: Record "Employee Ledger Entry"): Decimal
    var
        EmplEntry: Record "Employee Ledger Entry";
    begin
        EmplEntry.SetRange("Employee No.", EmployeeLedgerEntryPayment."Employee No.");
        EmplEntry.SetRange("Document No.", EmployeeLedgerEntryPayment."Document No.");
        EmplEntry.SetRange("Posting Date", EmployeeLedgerEntryPayment."Posting Date");
        EmplEntry.SetRange("Tipo Mov. Empleado", EmplEntry."Tipo Mov. Empleado"::IRPF);
        if not EmplEntry.FindFirst() then
            exit(0);
        EmplEntry.CalcFields("Amount");
        Exit(Abs(EmplEntry.Amount));
    end;

    local procedure MovNomina(EmployeeLedgerEntryPayment: Record "Employee Ledger Entry"): Decimal
    var
        EmplEntry: Record "Employee Ledger Entry";
    begin
        EmplEntry.SetRange("Employee No.", EmployeeLedgerEntryPayment."Employee No.");
        EmplEntry.SetRange("Document No.", EmployeeLedgerEntryPayment."Document No.");
        EmplEntry.SetRange("Posting Date", EmployeeLedgerEntryPayment."Posting Date");
        EmplEntry.SetRange("Tipo Mov. Empleado", EmplEntry."Tipo Mov. Empleado"::Nomina);
        EmplEntry.FindFirst();
        ;
        Exit(EmplEntry."Entry No.");

    end;

    local procedure CrearProyectoMovimientoPagoDesdeJLE(JobLedgerEntry: Record "Job Ledger Entry"; EmployeeLedgerEntryPayment: Record "Employee Ledger Entry"; EmplEntryLiquidado: Record "Employee Ledger Entry")
    var
        ProyectoMovimientoPago: Record "Proyecto Movimiento Pago";
        AmountToApply: Decimal;
        AmountTotal: Decimal;
    begin
        ProyectoMovimientoPago.SetRange("Document Type", ProyectoMovimientoPago."Document Type"::" ");
        ProyectoMovimientoPago.SetRange("Entry No.", EmployeeLedgerEntryPayment."Entry No.");
        ProyectoMovimientoPago.SetRange("Job Entry No.", JobLedgerEntry."Entry No.");
        if ProyectoMovimientoPago.FindFirst() then
            exit;

        if JobLedgerEntry."Employee Entry No." = 0 then
            exit;

        if JobLedgerEntry."Bruto Factura" <> 0 then
            AmountToApply := JobLedgerEntry."Bruto Factura"
        else
            AmountToApply := Abs(JobLedgerEntry."Total Cost (LCY)");
        if AmountToApply <= 0 then
            exit;
        AmountTotal := JobLedgerEntry."Bruto Factura";
        if EmplEntryLiquidado."Tipo Mov. Empleado" = EmplEntryLiquidado."Tipo Mov. Empleado"::Nomina Then begin
            AmountToApply := AmountTotal - Irpf(EmplEntryLiquidado);
        end;
        if EmplEntryLiquidado."Tipo Mov. Empleado" = EmplEntryLiquidado."Tipo Mov. Empleado"::IRPF Then begin
            AmountToApply := Irpf(EmplEntryLiquidado);
        end;
        ProyectoMovimientoPago.Init();
        ProyectoMovimientoPago."Document Type" := ProyectoMovimientoPago."Document Type"::" ";
        ProyectoMovimientoPago."Document No." := EmployeeLedgerEntryPayment."Document No.";
        ProyectoMovimientoPago."Line No." := EmployeeLedgerEntryPayment."Entry No.";
        ProyectoMovimientoPago."Job No." := JobLedgerEntry."Job No.";
        ProyectoMovimientoPago."Job Task No." := JobLedgerEntry."Job Task No.";
        //ProyectoMovimientoPago."Job Planning Line No." := EmplEntry."Job Planning Line No.";
        ProyectoMovimientoPago."Job Planning Line No." := JobLedgerEntry."Entry No.";
        //Revisar
        ProyectoMovimientoPago."Entry No." := EmployeeLedgerEntryPayment."Entry No.";
        ProyectoMovimientoPago."Job Entry No." := JobLedgerEntry."Entry No.";
        ProyectoMovimientoPago."Amount Paid" := AmountToApply;
        ProyectoMovimientoPago."Base Amount Paid" := AmountToApply;
        ProyectoMovimientoPago."Posted Document No." := EmployeeLedgerEntryPayment."Document No.";
        ProyectoMovimientoPago.Producción := JobLedgerEntry.Producción;

        JobLedgerEntry."Amount Pending" -= ProyectoMovimientoPago."Amount Paid";
        JobLedgerEntry."Base Amount Pending" -= ProyectoMovimientoPago."Base Amount Paid";
        JobLedgerEntry.Modify();
        //ProyectoMovimientoPago.ValidatePaymentAmounts();
        If ProyectoMovimientoPago.Insert(true) Then;
    end;

    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnPostDtldVendLedgEntriesOnBeforeUpdateTotalAmounts', '', false, false)]
    // local procedure OnPostDtldVendLedgEntriesOnBeforeUpdateTotalAmounts(var GenJnlLine: Record "Gen. Journal Line"; DtldVendLedgEntry: Record "Detailed Vendor Ledg. Entry"; var IsHandled: Boolean; var DetailedCVLedgEntryBuffer: Record "Detailed CV Ledg. Entry Buffer")
    // var
    //     VendLedgEntry: Record "Vendor Ledger Entry";
    //     VendLedgEntryNo: Integer;
    //     PurchaseLine: Record "Purch. Inv. Line";
    // begin
    //     VendLedgEntryNo := DtldVendLedgEntry."Vendor Ledger Entry No.";
    //     if VendLedgEntry.Get(VendLedgEntryNo) then begin
    //         If DtldVendLedgEntry."Entry Type" = DtldVendLedgEntry."Entry Type"::Application Then begin
    //             //PurchaseLine.SetRange("Document No.", GenJnlLine."Applies-to Doc. No.");
    //             PurchaseLine.SetRange("Document No.", VendLedgEntry."Document No.");
    //             if PurchaseLine.FindFirst() then
    //                 repeat
    //                     CreateProjectAssignment(PurchaseLine, PurchaseLine."Job No.", PurchaseLine."Job Task No.", PurchaseLine."Job Planning Line No.", 0, PurchaseLine."Amount Including VAT", PurchaseLine.Amount, VendLedgEntry."Entry No.");
    //                 until PurchaseLine.Next() = 0;
    //         end;
    //     end;

    // end;

    /// <summary>
    /// Reconstruye la tabla Proyecto Movimiento Pago comparando con Job Ledger Entry (tipo Uso):
    /// - Añade movimientos que están en JLE Usage y no en Pagos Proyecto.
    /// - Rellena Amount y Base Amount si están a 0 (desde factura o JLE).
    /// - Si Base Amount Paid está relleno, recalcula Amount Pending y Base Amount Pending.
    /// </summary>
    // procedure RebuildTablaPagosProyectoDesdeJobLedger(var Addidos: Integer; var Actualizados: Integer)
    // var
    //     JobLedgerEntry: Record "Job Ledger Entry";
    //     Pago: Record "Proyecto Movimiento Pago";
    // begin
    //     Addidos := 0;
    //     Actualizados := 0;

    //     // 1) Añadir movimientos que están en JLE (Usage) y no en Proyecto Movimiento Pago
    //     JobLedgerEntry.Reset();
    //     JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
    //     if JobLedgerEntry.FindSet() then
    //         repeat
    //             Pago.Reset();
    //             Pago.SetRange("Document No.", JobLedgerEntry."Document No.");
    //             Pago.SetRange("Job No.", JobLedgerEntry."Job No.");
    //             Pago.SetRange("Job Task No.", JobLedgerEntry."Job Task No.");
    //             //Pago.SetRange("Job Planning Line No.", JobLedgerEntry."Job Planning Line No.");
    //             if not Pago.FindFirst() then begin
    //                 CrearPagoDesdeJobLedgerEntry(JobLedgerEntry, Pago);
    //                 Addidos += 1;
    //             end;
    //         until JobLedgerEntry.Next() = 0;

    //     // 2) Rellenar Amount y Base Amount en 0 desde factura o JLE
    //     Pago.Reset();
    //     if Pago.FindSet() then
    //         repeat
    //             if (Pago.Amount = 0) or (Pago."Base Amount" = 0) then begin
    //                 RellenarAmountYBaseAmountSiCero(Pago);
    //                 Actualizados += 1;
    //             end;
    //         until Pago.Next() = 0;

    //     // 3) Si Base Amount Paid está relleno, recalcular pendientes
    //     Pago.Reset();
    //     Pago.SetFilter("Base Amount Paid", '<>0');
    //     if Pago.FindSet() then
    //         repeat
    //             Pago."Amount Pending" := Pago.Amount - Pago."Amount Paid";
    //             Pago."Base Amount Pending" := Pago."Base Amount" - Pago."Base Amount Paid";
    //             Pago.Modify(true);
    //             Actualizados += 1;
    //         until Pago.Next() = 0;
    // end;

    // local procedure CrearPagoDesdeJobLedgerEntry(JobLedgerEntry: Record "Job Ledger Entry"; var Pago: Record "Proyecto Movimiento Pago")
    // var
    //     PurchInvHeader: Record "Purch. Inv. Header";
    //     Amnt: Decimal;
    //     EntryNo: Integer;
    //     BaseAmnt: Decimal;
    // begin
    //     Pago.Init();
    //     if PurchInvHeader.Get(JobLedgerEntry."Document No.") then begin
    //         Pago."Document Type" := Pago."Document Type"::Invoice;
    //         Pago."Vendor No." := PurchInvHeader."Buy-from Vendor No.";
    //         Pago."Posted Document No." := JobLedgerEntry."Document No.";
    //     end else
    //         Pago."Document Type" := Pago."Document Type"::" ";

    //     Pago."Document No." := JobLedgerEntry."Document No.";
    //     if JobLedgerEntry."Document No." = '' then
    //         Pago."Document No." := JobLedgerEntry."External Document No.";
    //     if JobLedgerEntry."Facturado Contra" = '' then
    //         Pago."Vendor No." := JobLedgerEntry."NombreProveedor o Empleado"
    //     else
    //         pago."Vendor No." := JobLedgerEntry."Facturado Contra";
    //     Pago."Line No." := 0;
    //     Pago."Job No." := JobLedgerEntry."Job No.";
    //     Pago."Job Task No." := JobLedgerEntry."Job Task No.";
    //     Pago."Job Planning Line No." := 10000;//JobLedgerEntry."Job Planning Line No.";
    //     Pago."Entry No." := 0;

    //     if JobLedgerEntry."Bruto Factura" <> 0 then
    //         Amnt := JobLedgerEntry."Bruto Factura"
    //     else
    //         Amnt := JobLedgerEntry."Total Cost (LCY)";
    //     if JobLedgerEntry."Neto Factura" <> 0 then
    //         BaseAmnt := JobLedgerEntry."Neto Factura"
    //     else
    //         BaseAmnt := JobLedgerEntry."Total Cost";
    //     if (amnt = 0) and (BaseAmnt = 0) then exit;
    //     Pago.Amount := Amnt;
    //     Pago."Base Amount" := BaseAmnt;
    //     Pago."Amount Paid" := 0;
    //     Pago."Amount Pending" := Amnt;
    //     Pago."Base Amount Paid" := 0;
    //     Pago."Base Amount Pending" := BaseAmnt;
    //     EntryNo := Pago."Entry No.";
    //     repeat
    //         EntryNo += 1;
    //         Pago."Entry No." := EntryNo;
    //     until Pago.Insert();

    // end;

    // local procedure RellenarAmountYBaseAmountSiCero(var Pago: Record "Proyecto Movimiento Pago")
    // var
    //     PurchInvLine: Record "Purch. Inv. Line";
    //     JobLedgerEntry: Record "Job Ledger Entry";
    // begin
    //     if (Pago."Posted Document No." <> '') and ((Pago.Amount = 0) or (Pago."Base Amount" = 0)) then begin
    //         PurchInvLine.SetRange("Document No.", Pago."Posted Document No.");
    //         PurchInvLine.SetRange("Line No.", Pago."Line No.");
    //         PurchInvLine.SetRange("Job No.", Pago."Job No.");
    //         PurchInvLine.SetRange("Job Task No.", Pago."Job Task No.");
    //         if PurchInvLine.FindFirst() then begin
    //             Pago.Amount := 0;
    //             Pago."Base Amount" := 0;
    //             repeat
    //                 Pago.Amount += PurchInvLine."Amount Including VAT";
    //                 Pago."Base Amount" += PurchInvLine."Line Amount";

    //             until PurchInvLine.Next() = 0;
    //         end else begin
    //             // Sin línea con ese Line No.; intentar primera línea del documento
    //             JobLedgerEntry.SetRange("Document No.", Pago."Document No.");
    //             JobLedgerEntry.SetRange("Job No.", Pago."Job No.");
    //             JobLedgerEntry.SetRange("Job Task No.", Pago."Job Task No.");
    //             JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
    //             if JobLedgerEntry.FindFirst() then begin
    //                 Pago.Amount := 0;
    //                 Pago."Base Amount" := 0;
    //                 repeat
    //                     Pago.Amount += JobLedgerEntry."Bruto Factura";
    //                     Pago."Base Amount" += JobLedgerEntry."Neto Factura";
    //                 until JobLedgerEntry.Next() = 0;
    //             end;
    //         end;
    //     end;



    //     Pago."Amount Pending" := Pago.Amount - Pago."Amount Paid";
    //     Pago."Base Amount Pending" := Pago."Base Amount" - Pago."Base Amount Paid";
    //     Pago.Modify(true);
    // end;
}
