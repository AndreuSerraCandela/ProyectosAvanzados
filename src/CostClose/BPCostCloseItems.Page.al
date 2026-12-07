namespace MaybeCloud.BePremiere.CostClose;

page 50403 "BP Cost Close Items"
{
    Caption = 'Partidas de liquidación de coste';
    PageType = List;
    SourceTable = "BP Cost Close Item";
    ApplicationArea = Jobs;
    UsageCategory = None;
    DelayedInsert = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Items)
            {
                field("Chapter Code"; Rec."Chapter Code")
                {
                    ToolTip = 'Indica el código del capítulo en el modelo de coste que se quiere reproducir.';
                }
                field("Item Code"; Rec."Item Code")
                {
                    ToolTip = 'Indica el código de la partida dentro de este capítulo.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Indica la descripción de la partida de coste.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
    end;
}
