namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

page 50417 "BP Cost Close Rule Card"
{
    Caption = 'Regla de límite de liquidación';
    PageType = Card;
    SourceTable = "BP Cost Close Rule";
    ApplicationArea = Jobs;
    UsageCategory = None;
    AboutTitle = 'Configurar una versión del límite';
    AboutText = 'Deja el proyecto vacío solo si la regla debe aplicarse a toda la empresa. Al corte, un límite de proyecto prevalece sobre el de empresa solo si tienen exactamente el mismo capítulo y partida objetivo. Añade la base antes de activar la regla.';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Objetivo y vigencia';
                field(Code; Rec.Code)
                {
                    ToolTip = 'Identifica la versión de la regla. Crea un código distinto para cada versión.';
                }
                field(ScopeProjectNo; ScopeProjectNo)
                {
                    Caption = 'N.º de proyecto del ámbito';
                    Editable = CanEditDraft;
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
                field(Active; Rec.Active)
                {
                    ToolTip = 'Activa la regla cuando se hayan validado la fuente, el objetivo y la base.';

                    trigger OnValidate()
                    begin
                        CanEditDraft := not Rec.Active;
                        CurrPage.Update(false);
                    end;
                }
                field("Valid From"; Rec."Valid From")
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica el primer día de vigencia, incluido.';
                }
                field("Valid To"; Rec."Valid To")
                {
                    ToolTip = 'Indica el último día de vigencia, incluido. En blanco, no caduca.';
                }
                field(Source; Rec.Source)
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica el documento o referencia que justifica aplicar el límite.';
                }
                field("Target Chapter Code"; Rec."Target Chapter Code")
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica el capítulo cuyo coste acreditado se limita.';
                }
                field("Target Item Code"; Rec."Target Item Code")
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica la partida que se limita. En blanco, se limita el coste acreditado neto del capítulo completo.';
                }
                field("Limit Percent"; Rec."Limit Percent")
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica el porcentaje de la base acreditada que se usa como tope. Especifica el valor de la fuente; cero da un tope cero.';
                }
                field(Priority; Rec.Priority)
                {
                    Editable = CanEditDraft;
                    ToolTip = 'Indica el orden de evaluación. Las prioridades menores se evalúan primero. La prioridad no cambia qué ámbito prevalece.';
                }
            }
            part(Base; "BP Cost Close Rule Base Lines")
            {
                Caption = 'Base de coste acreditado';
                Editable = CanEditDraft;
                SubPageLink = "Rule Code" = field(Code);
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
        CanEditDraft := true;
        CompanyScope := true;
        Clear(ScopeProjectNo);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanEditDraft := not Rec.Active;
        CompanyScope := IsNullGuid(Rec."Scope Project Id");
        Rec.CalcFields("Scope Project No.");
        ScopeProjectNo := Rec."Scope Project No.";
    end;

    var
        CanEditDraft: Boolean;
        CompanyScope: Boolean;
        ScopeProjectNo: Code[20];
}
