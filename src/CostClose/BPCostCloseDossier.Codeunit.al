namespace MaybeCloud.BePremiere.CostClose;

using System.IO;
using System.Utilities;

codeunit 50421 "BP Cost Close Dossier"
{
    Access = Internal;

    procedure ExportRevision(ProjectId: Guid; RevisionNo: Integer)
    var
        Revision: Record "BP Cost Close Revision";
        TempBlob: Codeunit "Temp Blob";
        DossierStream: InStream;
        FileName: Text;
    begin
        Revision.ReadIsolation := IsolationLevel::ReadCommitted;
        Revision.Get(ProjectId, RevisionNo);
        WriteWorkbook(Revision, TempBlob);
        TempBlob.CreateInStream(DossierStream);
        FileName := StrSubstNo(FileNameLbl, DelChr(Revision."Project No.", '=', '\/:*?"<>|'), Format(Revision."Revision No.", 0, 9));
        DownloadFromStream(DossierStream, '', '', '', FileName);
    end;

    procedure BuildWorkbook(ProjectId: Guid; RevisionNo: Integer; var TempBlob: Codeunit "Temp Blob")
    var
        Revision: Record "BP Cost Close Revision";
    begin
        Revision.ReadIsolation := IsolationLevel::ReadCommitted;
        Revision.Get(ProjectId, RevisionNo);
        WriteWorkbook(Revision, TempBlob);
    end;

    local procedure WriteWorkbook(Revision: Record "BP Cost Close Revision"; var TempBlob: Codeunit "Temp Blob")
    var
        Excel: Record "Excel Buffer" temporary;
        DossierStream: OutStream;
    begin
        // Only revision tables are read from this point. No case, ledger, rule or master lookup.
        Excel.CreateNewBook(SummarySheetLbl);
        WriteSummary(Excel, Revision);
        Excel.WriteSheet(SummarySheetLbl, Revision."Company Name", Revision."Frozen By");
        NewSheet(Excel, DetailSheetLbl);
        WriteDetail(Excel, Revision);
        Excel.WriteSheet(DetailSheetLbl, Revision."Company Name", Revision."Frozen By");
        NewSheet(Excel, EvidenceSheetLbl);
        WriteEvidence(Excel, Revision);
        Excel.WriteSheet(EvidenceSheetLbl, Revision."Company Name", Revision."Frozen By");
        NewSheet(Excel, RuleSheetLbl);
        WriteRules(Excel, Revision);
        Excel.NewRow();
        WriteDateRules(Excel, Revision);
        Excel.WriteSheet(RuleSheetLbl, Revision."Company Name", Revision."Frozen By");
        Excel.CloseBook();
        TempBlob.CreateOutStream(DossierStream);
        Excel.SaveToStream(DossierStream, true);
    end;

    local procedure NewSheet(var Excel: Record "Excel Buffer" temporary; SheetName: Text)
    begin
        // Reset also clears the table's workbook writer. Only clear the cell buffer.
        Excel.DeleteAll();
        Excel.ClearNewRow();
        Excel.SelectOrAddSheet(SheetName);
    end;

    local procedure WriteSummary(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Total: Record "BP Cost Close Revision Total";
    begin
        Title(Excel, DossierLbl);
        Title(Excel, DossierScopeLbl);
        KeyValue(Excel, Revision.FieldCaption("Company Name"), Revision."Company Name");
        KeyValue(Excel, Revision.FieldCaption("Project No."), Revision."Project No.");
        KeyValue(Excel, Revision.FieldCaption("Project Description"), Revision."Project Description");
        KeyValue(Excel, Revision.FieldCaption("Currency Code"), Revision."Currency Code");
        KeyValue(Excel, Revision.FieldCaption("Frozen By"), Revision."Frozen By");
        KeyValue(Excel, Revision.FieldCaption("Frozen At"), Format(Revision."Frozen At", 0, 9));
        Excel.NewRow();
        Heading(Excel, Revision.FieldCaption("Revision No."));
        Number(Excel, Revision."Revision No.");
        KeyDate(Excel, Revision.FieldCaption("Cut-off Date"), Revision."Cut-off Date");
        KeyDate(Excel, Revision.FieldCaption("Shooting Start Date"), Revision."Shooting Start Date");
        KeyDate(Excel, Revision.FieldCaption("Shooting End Date"), Revision."Shooting End Date");
        KeyDate(Excel, Revision.FieldCaption("Classification Request Date"), Revision."Classification Request Date");
        KeyDate(Excel, Revision.FieldCaption("Classification Date"), Revision."Classification Date");
        KeyDate(Excel, Revision.FieldCaption("Nationality Date"), Revision."Nationality Date");
        KeyDate(Excel, Revision.FieldCaption("Deadline Start Date"), Revision."Deadline Start Date");
        KeyValue(Excel, Revision.FieldCaption("Deadline Formula"), Format(Revision."Deadline Formula", 0, 9));
        KeyValue(Excel, Revision.FieldCaption("Deadline Reference"), Revision."Deadline Reference");
        KeyDate(Excel, Revision.FieldCaption("Deadline Date"), Revision."Deadline Date");
        Excel.NewRow();
        Excel.NewRow();
        Heading(Excel, Total.FieldCaption("Chapter Code"));
        Heading(Excel, Total.FieldCaption("Item Code"));
        Heading(Excel, Total.FieldCaption(Description));
        Heading(Excel, Total.FieldCaption("Entry Count"));
        Heading(Excel, Total.FieldCaption("Pending Entry Count"));
        Heading(Excel, Total.FieldCaption("Posted Cost (LCY)"));
        Heading(Excel, Total.FieldCaption("Supported Cost (LCY)"));
        Heading(Excel, Total.FieldCaption("Excess (LCY)"));
        Heading(Excel, Total.FieldCaption("Eligible Cost (LCY)"));
        Heading(Excel, Total.FieldCaption("Rule Trace"));
        Total.SetRange("Project Id", Revision."Project Id");
        Total.SetRange("Revision No.", Revision."Revision No.");
        if Total.FindSet() then
            repeat
                Excel.NewRow();
                TextCell(Excel, Total."Chapter Code");
                TextCell(Excel, Total."Item Code");
                TextCell(Excel, Total.Description);
                Number(Excel, Total."Entry Count");
                Number(Excel, Total."Pending Entry Count");
                Amount(Excel, Total."Posted Cost (LCY)");
                Amount(Excel, Total."Supported Cost (LCY)");
                Amount(Excel, Total."Excess (LCY)");
                Amount(Excel, Total."Eligible Cost (LCY)");
                TextCell(Excel, Total."Rule Trace");
            until Total.Next() = 0;
        Excel.NewRow();
        Heading(Excel, TotalLbl);
        TextCell(Excel, '');
        TextCell(Excel, '');
        Number(Excel, Revision."Entry Count");
        Number(Excel, Revision."Pending Entry Count");
        Amount(Excel, Revision."Posted Cost (LCY)");
        Amount(Excel, Revision."Supported Cost (LCY)");
        Amount(Excel, Revision."Excess (LCY)");
        Amount(Excel, Revision."Eligible Cost (LCY)");
    end;

    local procedure WriteDetail(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Line: Record "BP Cost Close Revision Line";
    begin
        Title(Excel, DetailSheetLbl);
        Title(Excel, RoundingLbl);
        Excel.NewRow();
        Heading(Excel, Line.FieldCaption("Project Entry No."));
        Heading(Excel, Line.FieldCaption("Job Task No."));
        Heading(Excel, Line.FieldCaption("Chapter Code"));
        Heading(Excel, Line.FieldCaption("Item Code"));
        Heading(Excel, Line.FieldCaption("Item Description"));
        Heading(Excel, Line.FieldCaption("Document No."));
        Heading(Excel, Line.FieldCaption("Document Line No."));
        Heading(Excel, Line.FieldCaption("Posting Date"));
        Heading(Excel, Line.FieldCaption(Description));
        Heading(Excel, Line.FieldCaption("Posted Cost (LCY)"));
        Heading(Excel, Line.FieldCaption("Supported Cost (LCY)"));
        Heading(Excel, Line.FieldCaption("Source Cost (LCY)"));
        Heading(Excel, Line.FieldCaption("Accepted Cost (LCY)"));
        Heading(Excel, Line.FieldCaption("Vendor Entry No."));
        Heading(Excel, Line.FieldCaption("Date Rule Trace"));
        Line.SetCurrentKey("Project Id", "Revision No.", "Chapter Code", "Item Code", "Project Entry No.");
        Line.SetRange("Project Id", Revision."Project Id");
        Line.SetRange("Revision No.", Revision."Revision No.");
        if Line.FindSet() then
            repeat
                Excel.NewRow();
                Number(Excel, Line."Project Entry No.");
                TextCell(Excel, Line."Job Task No.");
                TextCell(Excel, Line."Chapter Code");
                TextCell(Excel, Line."Item Code");
                TextCell(Excel, Line."Item Description");
                TextCell(Excel, Line."Document No.");
                OptionalNumber(Excel, Line."Document Line No.");
                DateCell(Excel, Line."Posting Date");
                TextCell(Excel, Line.Description);
                Amount(Excel, Line."Posted Cost (LCY)");
                Amount(Excel, Line."Supported Cost (LCY)");
                Amount(Excel, Line."Source Cost (LCY)");
                Amount(Excel, Line."Accepted Cost (LCY)");
                OptionalNumber(Excel, Line."Vendor Entry No.");
                TextCell(Excel, Line."Date Rule Trace");
            until Line.Next() = 0;
    end;

    local procedure WriteEvidence(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    begin
        WriteManualEvidence(Excel, Revision);
        Excel.NewRow();
        WritePurchaseDocuments(Excel, Revision);
        Excel.NewRow();
        WriteApplications(Excel, Revision);
    end;

    local procedure WriteManualEvidence(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Line: Record "BP Cost Close Revision Line";
    begin
        Title(Excel, ManualEvidenceLbl);
        Excel.NewRow();
        Heading(Excel, Line.FieldCaption("Project Entry No."));
        Heading(Excel, Line.FieldCaption("Document No."));
        Heading(Excel, Line.FieldCaption("Vendor Entry No."));
        Heading(Excel, AccountingLinkLbl);
        Heading(Excel, Line.FieldCaption("Review Exists"));
        Heading(Excel, Line.FieldCaption("Review Applies"));
        Heading(Excel, Line.FieldCaption("Evidence Accepted"));
        Heading(Excel, Line.FieldCaption(Excluded));
        Heading(Excel, Line.FieldCaption("Reviewed Cost (LCY)"));
        Heading(Excel, Line.FieldCaption("Evidence Date"));
        Heading(Excel, Line.FieldCaption("Evidence Reference"));
        Heading(Excel, Line.FieldCaption("Review Note"));
        Heading(Excel, Line.FieldCaption("Evidence Exception"));
        Heading(Excel, Line.FieldCaption("Related Vendor"));
        Heading(Excel, Line.FieldCaption("Related Vendor Reason"));
        Line.SetRange("Project Id", Revision."Project Id");
        Line.SetRange("Revision No.", Revision."Revision No.");
        if Line.FindSet() then
            repeat
                Excel.NewRow();
                Number(Excel, Line."Project Entry No.");
                TextCell(Excel, Line."Document No.");
                OptionalNumber(Excel, Line."Vendor Entry No.");
                if Line."Vendor Entry No." = 0 then
                    TextCell(Excel, NoVendorLbl)
                else
                    TextCell(Excel, PurchaseLbl);
                BoolCell(Excel, Line."Review Exists");
                if Line."Review Exists" then
                    BoolCell(Excel, Line."Review Applies")
                else
                    TextCell(Excel, '');
                if Line."Review Applies" then begin
                    BoolCell(Excel, Line."Evidence Accepted");
                    BoolCell(Excel, Line.Excluded);
                    Amount(Excel, Line."Reviewed Cost (LCY)");
                end else begin
                    TextCell(Excel, '');
                    TextCell(Excel, '');
                    TextCell(Excel, '');
                end;
                DateCell(Excel, Line."Evidence Date");
                TextCell(Excel, Line."Evidence Reference");
                TextCell(Excel, Line."Review Note");
                TextCell(Excel, Line."Evidence Exception");
                if Line."Related Vendor" then
                    BoolCell(Excel, true)
                else
                    TextCell(Excel, '');
                TextCell(Excel, Line."Related Vendor Reason");
            until Line.Next() = 0;
    end;

    local procedure WritePurchaseDocuments(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Document: Record "BP Cost Close Revision Doc.";
    begin
        Title(Excel, PurchaseDocumentsLbl);
        Title(Excel, AccountingScopeLbl);
        Excel.NewRow();
        Heading(Excel, Document.FieldCaption("Vendor Entry No."));
        Heading(Excel, Document.FieldCaption("Document Kind"));
        Heading(Excel, Document.FieldCaption("Document No."));
        Heading(Excel, Document.FieldCaption("External Document No."));
        Heading(Excel, Document.FieldCaption("Document Date"));
        Heading(Excel, Document.FieldCaption("Posting Date"));
        Heading(Excel, Document.FieldCaption("Vendor No."));
        Heading(Excel, Document.FieldCaption("Fiscal Vendor No."));
        Heading(Excel, Document.FieldCaption("Vendor Name"));
        Heading(Excel, Document.FieldCaption("VAT Registration No."));
        Heading(Excel, Document.FieldCaption("Currency Code"));
        Heading(Excel, Document.FieldCaption("Document Amount"));
        Heading(Excel, Document.FieldCaption("Remaining Amount"));
        Heading(Excel, Document.FieldCaption("Identity Exception"));
        Heading(Excel, Document.FieldCaption("Accounting Exception"));
        Heading(Excel, Document.FieldCaption("Fiscal Country/Region Code"));
        Heading(Excel, Document.FieldCaption("Posted Header SystemId"));
        Heading(Excel, Document.FieldCaption("Posted Document URL"));
        Document.SetRange("Project Id", Revision."Project Id");
        Document.SetRange("Revision No.", Revision."Revision No.");
        if Document.FindSet() then
            repeat
                Excel.NewRow();
                Number(Excel, Document."Vendor Entry No.");
                TextCell(Excel, Document."Document Kind");
                TextCell(Excel, Document."Document No.");
                TextCell(Excel, Document."External Document No.");
                DateCell(Excel, Document."Document Date");
                DateCell(Excel, Document."Posting Date");
                TextCell(Excel, Document."Vendor No.");
                TextCell(Excel, Document."Fiscal Vendor No.");
                TextCell(Excel, Document."Vendor Name");
                TextCell(Excel, Document."VAT Registration No.");
                TextCell(Excel, Document."Currency Code");
                if Document."Initial Entry Found" or not Revision."Extended Evidence" then begin
                    Amount(Excel, Document."Document Amount");
                    Amount(Excel, Document."Remaining Amount");
                end else begin
                    TextCell(Excel, '');
                    TextCell(Excel, '');
                end;
                TextCell(Excel, Document."Identity Exception");
                TextCell(Excel, Document."Accounting Exception");
                TextCell(Excel, Document."Fiscal Country/Region Code");
                if IsNullGuid(Document."Posted Header SystemId") then
                    TextCell(Excel, '')
                else
                    TextCell(Excel, Format(Document."Posted Header SystemId"));
                TextCell(Excel, Document."Posted Document URL");
            until Document.Next() = 0;
    end;

    local procedure WriteApplications(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Application: Record "BP Cost Close Revision Appl.";
    begin
        Title(Excel, ApplicationsLbl);
        Excel.NewRow();
        Heading(Excel, Application.FieldCaption("Vendor Entry No."));
        Heading(Excel, Application.FieldCaption("Detailed Entry No."));
        Heading(Excel, Application.FieldCaption("Application Kind"));
        Heading(Excel, Application.FieldCaption("Application Date"));
        Heading(Excel, Application.FieldCaption("Counterpart Entry No."));
        Heading(Excel, Application.FieldCaption("Counterpart Document No."));
        Heading(Excel, Application.FieldCaption("Counterpart Kind"));
        Heading(Excel, Application.FieldCaption("Payment Date"));
        Heading(Excel, Application.FieldCaption("Payment Method Code"));
        Heading(Excel, Application.FieldCaption("Currency Code"));
        Heading(Excel, Application.FieldCaption(Amount));
        Heading(Excel, Application.FieldCaption("Amount (LCY)"));
        Heading(Excel, Application.FieldCaption("Included in Balance"));
        Heading(Excel, Application.FieldCaption("Unapplied by Entry No."));
        Heading(Excel, Application.FieldCaption("Reverses Entry No."));
        Heading(Excel, Application.FieldCaption("Application Exception"));
        Application.SetRange("Project Id", Revision."Project Id");
        Application.SetRange("Revision No.", Revision."Revision No.");
        if Application.FindSet() then
            repeat
                Excel.NewRow();
                Number(Excel, Application."Vendor Entry No.");
                Number(Excel, Application."Detailed Entry No.");
                TextCell(Excel, Application."Application Kind");
                DateCell(Excel, Application."Application Date");
                OptionalNumber(Excel, Application."Counterpart Entry No.");
                TextCell(Excel, Application."Counterpart Document No.");
                TextCell(Excel, Application."Counterpart Kind");
                DateCell(Excel, Application."Payment Date");
                TextCell(Excel, Application."Payment Method Code");
                TextCell(Excel, Application."Currency Code");
                Amount(Excel, Application.Amount);
                Amount(Excel, Application."Amount (LCY)");
                if Revision."Extended Evidence" then
                    BoolCell(Excel, Application."Included in Balance")
                else
                    TextCell(Excel, '');
                OptionalNumber(Excel, Application."Unapplied by Entry No.");
                OptionalNumber(Excel, Application."Reverses Entry No.");
                TextCell(Excel, Application."Application Exception");
            until Application.Next() = 0;
    end;

    local procedure WriteRules(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Rule: Record "BP Cost Close Revision Rule";
    begin
        Title(Excel, RuleScopeLbl);
        Excel.NewRow();
        Heading(Excel, Rule.FieldCaption("Rule Code"));
        Heading(Excel, Rule.FieldCaption("Valid From"));
        Heading(Excel, Rule.FieldCaption("Valid To"));
        Heading(Excel, Rule.FieldCaption(Source));
        Heading(Excel, Rule.FieldCaption(Priority));
        Heading(Excel, Rule.FieldCaption("Limit Percent"));
        Heading(Excel, Rule.FieldCaption("Target Chapter Code"));
        Heading(Excel, Rule.FieldCaption("Target Item Code"));
        Heading(Excel, Rule.FieldCaption("Base Chapter Code"));
        Heading(Excel, Rule.FieldCaption("Base Item Code"));
        Heading(Excel, Rule.FieldCaption("Scope Description"));
        Rule.SetRange("Project Id", Revision."Project Id");
        Rule.SetRange("Revision No.", Revision."Revision No.");
        if Rule.FindSet() then
            repeat
                Excel.NewRow();
                TextCell(Excel, Rule."Rule Code");
                DateCell(Excel, Rule."Valid From");
                DateCell(Excel, Rule."Valid To");
                TextCell(Excel, Rule.Source);
                Number(Excel, Rule.Priority);
                Amount(Excel, Rule."Limit Percent");
                TextCell(Excel, Rule."Target Chapter Code");
                TextCell(Excel, Rule."Target Item Code");
                TextCell(Excel, Rule."Base Chapter Code");
                TextCell(Excel, Rule."Base Item Code");
                TextCell(Excel, Rule."Scope Description");
            until Rule.Next() = 0
        else
            Title(Excel, NoLimitRuleLbl);
    end;

    local procedure WriteDateRules(var Excel: Record "Excel Buffer" temporary; Revision: Record "BP Cost Close Revision")
    var
        Rule: Record "BP Cost Close Revision Date";
    begin
        Title(Excel, DateRulesLbl);
        if not Revision."Extended Evidence" then begin
            Title(Excel, DateRulesNotCapturedLbl);
            exit;
        end;
        Excel.NewRow();
        Heading(Excel, Rule.FieldCaption("Rule Code"));
        Heading(Excel, Rule.FieldCaption("Valid From"));
        Heading(Excel, Rule.FieldCaption("Valid To"));
        Heading(Excel, Rule.FieldCaption(Source));
        Heading(Excel, OriginChapterLbl);
        Heading(Excel, OriginItemLbl);
        Heading(Excel, Rule.FieldCaption("Target Chapter Code"));
        Heading(Excel, Rule.FieldCaption("Target Item Code"));
        Heading(Excel, Rule.FieldCaption("From Anchor"));
        Heading(Excel, Rule.FieldCaption("From Offset"));
        Heading(Excel, Rule.FieldCaption("To Anchor"));
        Heading(Excel, Rule.FieldCaption("To Offset"));
        Heading(Excel, Rule.FieldCaption("Match Inside"));
        Heading(Excel, Rule.FieldCaption("Use Document Date"));
        Heading(Excel, Rule.FieldCaption("Keep Item"));
        Heading(Excel, Rule.FieldCaption("Scope Description"));
        Rule.SetRange("Project Id", Revision."Project Id");
        Rule.SetRange("Revision No.", Revision."Revision No.");
        if Rule.FindSet() then
            repeat
                Excel.NewRow();
                TextCell(Excel, Rule."Rule Code");
                DateCell(Excel, Rule."Valid From");
                DateCell(Excel, Rule."Valid To");
                TextCell(Excel, Rule.Source);
                TextCell(Excel, Rule."Source Chapter Code");
                TextCell(Excel, Rule."Source Item Code");
                TextCell(Excel, Rule."Target Chapter Code");
                TextCell(Excel, Rule."Target Item Code");
                TextCell(Excel, Rule."From Anchor");
                TextCell(Excel, Format(Rule."From Offset", 0, 9));
                TextCell(Excel, Rule."To Anchor");
                TextCell(Excel, Format(Rule."To Offset", 0, 9));
                BoolCell(Excel, Rule."Match Inside");
                BoolCell(Excel, Rule."Use Document Date");
                BoolCell(Excel, Rule."Keep Item");
                TextCell(Excel, Rule."Scope Description");
            until Rule.Next() = 0
        else
            Title(Excel, NoDateRuleLbl);
    end;

    local procedure Title(var Excel: Record "Excel Buffer" temporary; Value: Text)
    begin
        Excel.NewRow();
        Heading(Excel, Value);
    end;

    local procedure KeyValue(var Excel: Record "Excel Buffer" temporary; KeyText: Text; ValueText: Text)
    begin
        Excel.NewRow();
        Heading(Excel, KeyText);
        TextCell(Excel, ValueText);
    end;

    local procedure KeyDate(var Excel: Record "Excel Buffer" temporary; KeyText: Text; Value: Date)
    begin
        Excel.NewRow();
        Heading(Excel, KeyText);
        DateCell(Excel, Value);
    end;

    local procedure Heading(var Excel: Record "Excel Buffer" temporary; Value: Text)
    begin
        Excel.AddColumn(Value, false, '', true, false, false, '', Excel."Cell Type"::Text);
    end;

    local procedure TextCell(var Excel: Record "Excel Buffer" temporary; Value: Text)
    begin
        Excel.AddColumn(Value, false, '', false, false, false, '', Excel."Cell Type"::Text);
    end;

    local procedure Number(var Excel: Record "Excel Buffer" temporary; Value: Integer)
    begin
        Excel.AddColumn(Value, false, '', false, false, false, '0', Excel."Cell Type"::Number);
    end;

    local procedure OptionalNumber(var Excel: Record "Excel Buffer" temporary; Value: Integer)
    begin
        if Value = 0 then
            TextCell(Excel, '')
        else
            Number(Excel, Value);
    end;

    local procedure Amount(var Excel: Record "Excel Buffer" temporary; Value: Decimal)
    begin
        Excel.AddColumn(Value, false, '', false, false, false, '0.00##########', Excel."Cell Type"::Number);
    end;

    local procedure DateCell(var Excel: Record "Excel Buffer" temporary; Value: Date)
    begin
        if Value = 0D then
            TextCell(Excel, '')
        else
            Excel.AddColumn(Value, false, '', false, false, false, 'yyyy-mm-dd', Excel."Cell Type"::Date);
    end;

    local procedure BoolCell(var Excel: Record "Excel Buffer" temporary; Value: Boolean)
    begin
        if Value then
            TextCell(Excel, YesLbl)
        else
            TextCell(Excel, NoLbl);
    end;

    var
        SummarySheetLbl: Label 'Resumen';
        DetailSheetLbl: Label 'Detalle';
        EvidenceSheetLbl: Label 'Evidencia y excepciones';
        RuleSheetLbl: Label 'Reglas';
        DossierLbl: Label 'BePremiere · Dossier de liquidación de coste';
        DossierScopeLbl: Label 'Revisión congelada. No sustituye al formulario oficial ni al informe del auditor.';
        TotalLbl: Label 'Total';
        RoundingLbl: Label 'Los importes conciliados incluyen el reparto del redondeo por partida. Los límites se aplican por partida, no por movimiento.';
        ManualEvidenceLbl: Label 'Revisión manual de justificantes y excepciones, por movimiento de proyecto';
        AccountingLinkLbl: Label 'Vínculo contable';
        NoVendorLbl: Label 'Sin vínculo confirmado de compra';
        PurchaseLbl: Label 'Compra vinculada';
        PurchaseDocumentsLbl: Label 'Documentos de compra: una fila por movimiento de proveedor';
        AccountingScopeLbl: Label 'Los importes y saldos son del documento completo. Un saldo cero, un asiento o una aplicación no acreditan el pago.';
        ApplicationsLbl: Label 'Aplicaciones y desliquidaciones contables al corte (no son justificantes)';
        RuleScopeLbl: Label 'Reglas vigentes al corte. Una fila por selección de base; sin partida se selecciona todo el capítulo.';
        DateRulesLbl: Label 'Reglas vigentes de reclasificación por fechas';
        OriginChapterLbl: Label 'Capítulo de origen';
        OriginItemLbl: Label 'Partida de origen';
        NoLimitRuleLbl: Label 'No hay reglas de límite configuradas y vigentes al corte.';
        NoDateRuleLbl: Label 'No hay reglas de reclasificación configuradas y vigentes al corte.';
        DateRulesNotCapturedLbl: Label 'Esta versión de la revisión no guardaba la configuración de reclasificación.';
        YesLbl: Label 'Sí';
        NoLbl: Label 'No';
        FileNameLbl: Label 'BePremiere_%1_R%2.xlsx', Locked = true, Comment = '%1 = número de proyecto; %2 = número de revisión';
}
