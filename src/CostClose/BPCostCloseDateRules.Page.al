namespace MaybeCloud.BePremiere.CostClose;

page 50430 "BP Cost Close Date Rules"
{
    Caption = 'Reglas de clasificación por fechas';
    PageType = List;
    SourceTable = "BP Cost Close Date Rule";
    CardPageId = "BP Cost Close Date Rule Card";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rules)
            {
                field(Code; Rec.Code) { ToolTip = 'Indica el código de la versión de la regla.'; }
                field(CompanyScope; CompanyScope)
                {
                    Caption = 'Ámbito de empresa';
                    ToolTip = 'Indica que la regla se aplica a la empresa y no a un proyecto concreto.';
                }
                field("Scope Project No."; Rec."Scope Project No.")
                {
                    ToolTip = 'Indica el único proyecto al que aplica la regla. Si no se muestra el número, consulta si está marcado Ámbito de empresa.';
                }
                field("Source Chapter"; Rec."Source Chapter") { ToolTip = 'Indica el capítulo de las partidas que se evalúan.'; }
                field("Source Item"; Rec."Source Item") { ToolTip = 'Indica la partida de origen. Vacía, cubre el capítulo. Dentro del mismo ámbito, la regla de partida prevalece sobre la de capítulo.'; }
                field("Target Chapter"; Rec."Target Chapter") { ToolTip = 'Indica el capítulo de destino de la reclasificación.'; }
                field("Target Item"; Rec."Target Item") { ToolTip = 'Indica la partida de destino de la reclasificación.'; }
                field("Valid From"; Rec."Valid From") { ToolTip = 'Indica la primera fecha de corte para la que está vigente la regla.'; }
                field("Valid To"; Rec."Valid To") { ToolTip = 'Indica la última fecha de corte para la que está vigente la regla. Puede quedar vacía.'; }
                field(Active; Rec.Active) { ToolTip = 'Indica si se evalúa la regla cuando está vigente.'; }
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
    end;

    trigger OnAfterGetRecord()
    begin
        CompanyScope := IsNullGuid(Rec."Scope Project Id");
    end;

    var
        CompanyScope: Boolean;
}
