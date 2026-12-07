namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

page 50431 "BP Cost Close Date Rule Card"
{
    Caption = 'Regla de clasificación por fechas';
    PageType = Card;
    SourceTable = "BP Cost Close Date Rule";
    ApplicationArea = Jobs;
    UsageCategory = None;
    AboutTitle = 'Configurar una regla por fechas';
    AboutText = 'Al corte, se busca primero una regla del proyecto y luego una de empresa. Dentro de cada ámbito prevalece la partida sobre el capítulo. La regla elegida decide si se reclasifica el coste; no se prueba otra si el gasto no cumple su intervalo.';

    layout
    {
        area(Content)
        {
            group(Validity)
            {
                Caption = 'Vigencia';
                field(Code; Rec.Code) { ToolTip = 'Indica el código de la versión de la regla.'; }
                field(ScopeProjectNo; ScopeProjectNo)
                {
                    Caption = 'N.º de proyecto del ámbito';
                    Editable = CanEditScope;
                    TableRelation = Job."No.";
                    ToolTip = 'Selecciona el único proyecto al que aplica esta regla. En blanco, aplica a toda la empresa. Para cambiar el ámbito de una regla activa, desactívala y guárdala primero.';

                    trigger OnValidate()
                    begin
                        Rec.SetScopeProjectNo(ScopeProjectNo);
                        CompanyScope := IsNullGuid(Rec."Scope Project Id");
                        CurrPage.Update(false);
                    end;
                }
                field(CompanyScope; CompanyScope)
                {
                    Caption = 'Ámbito de empresa';
                    Editable = false;
                    ToolTip = 'Indica que la regla no está restringida a un proyecto. Si no está marcado y no se muestra el número, el proyecto del ámbito ya no existe o no es visible.';
                }
                field(Source; Rec.Source) { ToolTip = 'Indica el criterio y la referencia de la norma o convocatoria que justifican la regla.'; }
                field("Valid From"; Rec."Valid From") { ToolTip = 'Indica la primera fecha de corte para la que está vigente la regla.'; }
                field("Valid To"; Rec."Valid To") { ToolTip = 'Indica la última fecha de corte para la que está vigente la regla. Puede quedar vacía.'; }
                field(Active; Rec.Active)
                {
                    ToolTip = 'Activa la regla cuando las fechas y las partidas estén completas.';

                    trigger OnValidate()
                    begin
                        CanEditScope := not Rec.Active;
                        CurrPage.Update(false);
                    end;
                }
            }
            group(Classification)
            {
                Caption = 'Clasificación';
                field("Source Chapter"; Rec."Source Chapter") { ToolTip = 'Indica el capítulo de las partidas que se evalúan.'; }
                field("Source Item"; Rec."Source Item") { ToolTip = 'Indica la partida de origen. Vacía, cubre el capítulo. Dentro del mismo ámbito, la regla de partida prevalece sobre la de capítulo.'; }
                field("Keep Item"; Rec."Keep Item") { ToolTip = 'Conserva la partida de origen. Úsalo como excepción a una regla general del capítulo.'; }
                field("Target Chapter"; Rec."Target Chapter") { ToolTip = 'Indica el capítulo al que se mueve el coste en el cálculo, sin cambiar el movimiento registrado.'; }
                field("Target Item"; Rec."Target Item") { ToolTip = 'Indica la partida a la que se mueve el coste en el cálculo, sin cambiar el movimiento registrado.'; }
            }
            group(Window)
            {
                Caption = 'Intervalo';
                field("From Anchor"; Rec."From Anchor") { ToolTip = 'Indica la fecha de referencia del expediente para el comienzo del intervalo.'; }
                field("From Offset"; Rec."From Offset") { ToolTip = 'Desplaza el comienzo del intervalo respecto a la fecha de referencia. Se incluye el día resultante.'; }
                field("To Anchor"; Rec."To Anchor") { ToolTip = 'Indica la fecha de referencia del expediente para el final del intervalo.'; }
                field("To Offset"; Rec."To Offset") { ToolTip = 'Desplaza el final del intervalo respecto a la fecha de referencia. Se incluye el día resultante.'; }
                field("Match Inside"; Rec."Match Inside") { ToolTip = 'Aplica la regla a gastos dentro del intervalo indicado. Si está desmarcado, se aplica a los gastos de fuera.'; }
                field("Use Document Date"; Rec."Use Document Date") { ToolTip = 'Compara la fecha del documento de compra confirmado. Si está desmarcado, compara la fecha de registro del movimiento de proyecto.'; }
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        CanEditScope := true;
        CompanyScope := true;
        Clear(ScopeProjectNo);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanEditScope := not Rec.Active;
        CompanyScope := IsNullGuid(Rec."Scope Project Id");
        Rec.CalcFields("Scope Project No.");
        ScopeProjectNo := Rec."Scope Project No.";
    end;

    var
        CanEditScope: Boolean;
        CompanyScope: Boolean;
        ScopeProjectNo: Code[20];
}
