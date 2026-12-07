namespace MaybeCloud.BePremiere.CostClose;

page 50416 "BP Cost Close Rule Analysis"
{
    Caption = 'Estimación de coste computable';
    PageType = List;
    SourceTable = "BP Cost Close Summary";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    AboutTitle = 'Estimación al corte; no es un reconocimiento oficial';
    AboutText = 'El coste acreditado exige evidencia al corte y una partida asignada. Se aplican las reglas de fecha y límite vigentes de la empresa o del proyecto. La marca de proveedor vinculado queda en la revisión y no cambia la estimación; la exclusión, si procede, es manual y motivada.';

    layout
    {
        area(Content)
        {
            repeater(Items)
            {
                field("Chapter Code"; Rec."Chapter Code")
                {
                    ToolTip = 'Indica el capítulo de coste. Se deja en blanco si no hay equivalencia.';
                }
                field("Item Code"; Rec."Item Code")
                {
                    ToolTip = 'Indica la partida de coste. Se deja en blanco si no hay equivalencia.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Identifica la partida o el grupo de movimientos sin equivalencia.';
                }
                field("Posted Cost (LCY)"; Rec."Posted Cost (LCY)")
                {
                    ToolTip = 'Indica el coste registrado con su signo en moneda local, mostrado a céntimos. Abre los movimientos de origen.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        ShowEntries();
                    end;
                }
                field("Supported Cost (LCY)"; Rec."Supported Cost (LCY)")
                {
                    ToolTip = 'Indica el importe con partida y evidencia válida al corte, antes de aplicar los límites.';
                }
                field(UncreditedDifference; Rec."Posted Cost (LCY)" - Rec."Supported Cost (LCY)")
                {
                    Caption = 'Diferencia no acreditada (DL)';
                    AutoFormatType = 1;
                    ToolTip = 'Indica la diferencia con signo entre el coste registrado y el acreditado. Puede ser cero aunque haya movimientos no acreditados.';
                }
                field("Excess (LCY)"; Rec."Excess (LCY)")
                {
                    ToolTip = 'Indica la parte del coste acreditado que supera el límite configurado.';
                }
                field("Eligible Cost (LCY)"; Rec."Eligible Cost (LCY)")
                {
                    ToolTip = 'Indica el coste acreditado menos el exceso. Es una estimación; no constituye un reconocimiento oficial.';
                }
                field("Entry Count"; Rec."Entry Count")
                {
                    ToolTip = 'Indica el número de movimientos de uso incluidos en la fila.';
                }
                field("Pending Entry Count"; Rec."Pending Entry Count")
                {
                    ToolTip = 'Cuenta movimientos sin partida o sin acreditación íntegra al corte, incluidos los excluidos. Un saldo o una diferencia neta de cero no prueba la acreditación.';
                }
                field("Rule Trace"; Rec."Rule Trace")
                {
                    ToolTip = 'Muestra el ámbito, la versión y los datos del límite aplicado, o por qué no se aplicó ningún límite.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        RuleMgt: Codeunit "BP Cost Close Rule Mgt.";
    begin
        if not CostCloseCase.Get(ProjectId) then
            Error(OpenFromCaseErr);
        RuleMgt.BuildAnalysis(Rec, CostCloseCase);
    end;

    procedure SetCase(CaseProjectId: Guid)
    begin
        ProjectId := CaseProjectId;
    end;

    local procedure ShowEntries()
    var
        Entries: Page "BP Cost Close Entries";
    begin
        if Rec."Entry Count" = 0 then
            exit;

        Entries.SetAnalysisGroup(ProjectId, CostCloseCase."Cut-off Date", Rec."Chapter Code", Rec."Item Code");
        Entries.Run();
    end;

    var
        CostCloseCase: Record "BP Cost Close Case";
        ProjectId: Guid;
        OpenFromCaseErr: Label 'Abre la estimación desde un expediente de liquidación de coste.';
}
