namespace MaybeCloud.BePremiere.CostClose;

page 50418 "BP Cost Close Rule Base Lines"
{
    Caption = 'Selecciones de la base';
    PageType = ListPart;
    SourceTable = "BP Cost Close Rule Base";
    ApplicationArea = Jobs;
    DelayedInsert = true;
    PopulateAllFields = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Selections)
            {
                field("Base Chapter Code"; Rec."Base Chapter Code")
                {
                    ToolTip = 'Indica el capítulo cuyo coste acreditado aporta a la base.';
                }
                field("Base Item Code"; Rec."Base Item Code")
                {
                    ToolTip = 'Indica la partida que aporta a la base. Deja en blanco para incluir todo el capítulo; no vuelvas a añadir sus partidas por separado.';
                }
            }
        }
    }
}
