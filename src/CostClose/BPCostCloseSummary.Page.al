namespace MaybeCloud.BePremiere.CostClose;

page 50405 "BP Cost Close Summary"
{
    Caption = 'Coste por capítulo y partida';
    PageType = List;
    SourceTable = "BP Cost Close Summary";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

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
                    ToolTip = 'Indica el coste registrado con su signo en moneda local, hasta la fecha de corte. Abre el detalle de movimientos.';
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        ShowEntries();
                    end;
                }
                field("Entry Count"; Rec."Entry Count")
                {
                    ToolTip = 'Indica el número de movimientos de uso incluidos en esta fila.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SourceEntries)
            {
                Caption = 'Movimientos de origen';
                Image = LedgerEntries;
                ToolTip = 'Abre los movimientos de proyecto incluidos en la fila seleccionada.';

                trigger OnAction()
                begin
                    ShowEntries();
                end;
            }
        }
        area(Promoted)
        {
            actionref(SourceEntries_Promoted; SourceEntries)
            {
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        if not CostCloseCase.Get(ProjectId) then
            Error(OpenFromCaseErr);
        CostClose.BuildSummary(Rec, CostCloseCase);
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

        Entries.SetSummaryGroup(ProjectId, CostCloseCase."Cut-off Date", Rec."Chapter Code", Rec."Item Code");
        Entries.Run();
    end;

    var
        CostCloseCase: Record "BP Cost Close Case";
        ProjectId: Guid;
        OpenFromCaseErr: Label 'Abre el resumen desde un expediente de liquidación de coste.';
}
