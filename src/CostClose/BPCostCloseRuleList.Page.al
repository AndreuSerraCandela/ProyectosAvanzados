namespace MaybeCloud.BePremiere.CostClose;

page 50415 "BP Cost Close Rules"
{
    Caption = 'Reglas de límite de liquidación';
    PageType = List;
    SourceTable = "BP Cost Close Rule";
    CardPageId = "BP Cost Close Rule Card";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rules)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Identifica la versión de la regla. Crea un código distinto para cada versión.';
                }
                field(CompanyScope; CompanyScope)
                {
                    Caption = 'Ámbito de empresa';
                    ToolTip = 'Indica que la regla se aplica a la empresa y no a un proyecto concreto.';
                }
                field("Scope Project No."; Rec."Scope Project No.")
                {
                    ToolTip = 'Indica el único proyecto al que aplica la regla. Si no se muestra el número, consulta si está marcado Ámbito de empresa.';
                }
                field(Active; Rec.Active)
                {
                    ToolTip = 'Indica si la regla puede aplicarse cuando el corte cae en su vigencia.';
                }
                field("Valid From"; Rec."Valid From")
                {
                    ToolTip = 'Indica el primer día de vigencia, incluido.';
                }
                field("Valid To"; Rec."Valid To")
                {
                    ToolTip = 'Indica el último día de vigencia, incluido. En blanco, no caduca.';
                }
                field("Target Chapter Code"; Rec."Target Chapter Code")
                {
                    ToolTip = 'Indica el capítulo cuyo coste acreditado se limita.';
                }
                field("Target Item Code"; Rec."Target Item Code")
                {
                    ToolTip = 'Indica la partida que se limita. En blanco, el límite se aplica al capítulo completo.';
                }
                field("Limit Percent"; Rec."Limit Percent")
                {
                    ToolTip = 'Indica el porcentaje de la base acreditada que se usa como tope.';
                }
                field(Priority; Rec.Priority)
                {
                    ToolTip = 'Indica el orden de evaluación. Las prioridades menores se evalúan primero. La prioridad no cambia qué ámbito prevalece.';
                }
                field(Source; Rec.Source)
                {
                    ToolTip = 'Identifica el documento o referencia que justifica aplicar el límite.';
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

    trigger OnAfterGetRecord()
    begin
        CompanyScope := IsNullGuid(Rec."Scope Project Id");
    end;

    var
        CompanyScope: Boolean;
}
