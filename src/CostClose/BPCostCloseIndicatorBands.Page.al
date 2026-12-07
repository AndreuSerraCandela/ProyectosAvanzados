namespace MaybeCloud.BePremiere.CostClose;

page 50443 "BP Close Indicator Bands"
{
    Caption = 'Tramos declarados de deducción';
    PageType = ListPart;
    SourceTable = "BP Cost Close Indicator Band";
    SourceTableView = sorting("Project Id", "Revision No.", "Line No.");
    ApplicationArea = Jobs;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Bands)
            {
                field("Line No."; Rec."Line No.") { ToolTip = 'Indica el orden en el que se aplican los tramos.'; }
                field("Upper Bound"; Rec."Upper Bound") { ToolTip = 'Indica hasta qué importe acumulado se aplica este tramo. Los límites deben ser crecientes. Introduce cero en el último tramo sin límite.'; }
                field("Open End"; Rec."Open End") { ToolTip = 'Marca únicamente el último tramo. Su porcentaje se aplica al resto de la base.'; }
                field("Rate %"; Rec."Rate %") { ToolTip = 'Indica el porcentaje aplicado solo a la parte de la base que corresponde a este tramo.'; }
                field(Declared; Rec.Declared) { ToolTip = 'Confirma que el límite y el porcentaje del tramo se han introducido de forma expresa, incluso cuando el porcentaje es cero.'; }
            }
        }
    }
}
