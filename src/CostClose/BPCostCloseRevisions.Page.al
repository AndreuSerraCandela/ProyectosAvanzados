namespace MaybeCloud.BePremiere.CostClose;

page 50420 "BP Cost Close Revisions"
{
    Caption = 'Revisiones congeladas de liquidación';
    PageType = List;
    SourceTable = "BP Cost Close Revision";
    SourceTableView = sorting("Project Id", "Revision No.") order(descending);
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Revisions)
            {
                field("Revision No."; Rec."Revision No.") { ToolTip = 'Indica el número consecutivo de revisión dentro del expediente.'; }
                field("Cut-off Date"; Rec."Cut-off Date") { ToolTip = 'Indica la última fecha de coste y evidencia incluida en la revisión.'; }
                field("Frozen At"; Rec."Frozen At") { ToolTip = 'Indica cuándo se congeló la revisión.'; }
                field("Frozen By"; Rec."Frozen By") { ToolTip = 'Indica qué usuario congeló la revisión.'; }
                field("Entry Count"; Rec."Entry Count") { ToolTip = 'Indica el número de movimientos congelados.'; }
                field("Pending Entry Count"; Rec."Pending Entry Count") { ToolTip = 'Indica cuántos movimientos quedaron sin acreditar total o parcialmente en el cálculo.'; }
                field("Currency Code"; Rec."Currency Code") { ToolTip = 'Indica la divisa local al congelar la revisión.'; }
                field("Posted Cost (LCY)"; Rec."Posted Cost (LCY)") { ToolTip = 'Indica el coste registrado en la revisión, en divisa local.'; }
                field("Supported Cost (LCY)"; Rec."Supported Cost (LCY)") { ToolTip = 'Indica el coste de partidas acreditado al corte, antes de límites.'; }
                field("Excess (LCY)"; Rec."Excess (LCY)") { ToolTip = 'Indica el coste acreditado que supera los límites configurados al corte.'; }
                field("Eligible Cost (LCY)"; Rec."Eligible Cost (LCY)") { ToolTip = 'Indica el coste computable estimado en la revisión, después de límites.'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ExportDossier)
            {
                Caption = 'Descargar dossier Excel';
                Image = ExportToExcel;
                ToolTip = 'Genera el Excel usando únicamente el detalle y las reglas guardados en la revisión.';

                trigger OnAction()
                var
                    Dossier: Codeunit "BP Cost Close Dossier";
                begin
                    Rec.TestField("Revision No.");
                    Dossier.ExportRevision(Rec."Project Id", Rec."Revision No.");
                end;
            }
            action(Indicators)
            {
                Caption = 'Indicadores de liquidación';
                Image = AnalysisView;
                Visible = ShowIndicators;
                ToolTip = 'Registra los datos declarados de gasto en España, ayudas y deducción para esta revisión y consulta las estimaciones.';

                trigger OnAction()
                var
                    IndicatorsPage: Page "BP Cost Close Indicators";
                begin
                    Rec.TestField("Revision No.");
                    IndicatorsPage.PrepareRevision(Rec."Project Id", Rec."Revision No.");
                    IndicatorsPage.Run();
                end;
            }
        }
        area(Promoted)
        {
            actionref(ExportDossier_Promoted; ExportDossier) { }
            actionref(Indicators_Promoted; Indicators) { }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        ShowIndicators := not CurrPage.LookupMode();
        if IsNullGuid(ProjectIdFilter) then
            Error(OpenFromCaseErr);
        Rec.ReadIsolation := IsolationLevel::ReadCommitted;
        Rec.FilterGroup(2);
        Rec.SetRange("Project Id", ProjectIdFilter);
        Rec.FilterGroup(0);
    end;

    procedure SetCase(ProjectId: Guid)
    begin
        ProjectIdFilter := ProjectId;
    end;

    var
        ProjectIdFilter: Guid;
        ShowIndicators: Boolean;
        OpenFromCaseErr: Label 'Abre las revisiones desde el expediente de liquidación de coste.';
}
