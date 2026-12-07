namespace MaybeCloud.BePremiere.CostClose;

page 50441 "BP Cost Close Indicators"
{
    Caption = 'Declaraciones de indicadores de liquidación';
    PageType = Card;
    SourceTable = "BP Cost Close Indicator Input";
    ApplicationArea = Jobs;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Context)
            {
                Caption = 'Revisión congelada';
                Editable = false;
                field(ProjectNo; Revision."Project No.") { Caption = 'N.º de proyecto'; ToolTip = 'Indica el número de proyecto guardado en la revisión elegida.'; }
                field(RevisionNo; Rec."Revision No.") { ToolTip = 'Indica la revisión a la que corresponden todas estas declaraciones.'; }
                field(CutOffDate; Revision."Cut-off Date") { Caption = 'Fecha de corte'; ToolTip = 'Indica la fecha de corte de la revisión elegida.'; }
                field(FrozenCurrency; Revision."Currency Code") { Caption = 'Divisa local'; ToolTip = 'Indica el código de divisa local guardado en la revisión. Introduce los importes en esa divisa.'; }
            }
            group(Spain)
            {
                Caption = 'Gasto en España';
                field("Spain Basis"; Rec."Spain Basis") { ToolTip = 'Selecciona el total de la revisión congelada que se utiliza como denominador del porcentaje.'; }
                field("Spain Amount"; Rec."Spain Amount") { ToolTip = 'Indica el gasto neto realizado en España incluido en la base seleccionada. No se deduce de los domicilios de los proveedores.'; }
                field("Spain Reference"; Rec."Spain Reference") { ToolTip = 'Identifica el soporte y el criterio de localización que permiten cotejar el importe con la base y la revisión.'; }
                field("Spain Declared"; Rec."Spain Declared") { ToolTip = 'Confirma que el importe, incluso si es cero, y su referencia corresponden a la base elegida.'; }
            }
            group(Investment)
            {
                Caption = 'Ayudas e inversión del productor';
                field("Producer Basis"; Rec."Producer Basis") { ToolTip = 'Selecciona el total congelado al que se restarán las ayudas marcadas para estimar la inversión del productor.'; }
                field("Aid Declaration"; Rec."Aid Declaration") { ToolTip = 'Selecciona Sin ayudas si no existen líneas, o Detalle completo si has declarado todas las ayudas e indicado su imputación.'; }
                field("Aid Reference"; Rec."Aid Reference") { ToolTip = 'Identifica el soporte de la declaración de financiación, incluso si no hay ayudas. No se consulta una fuente externa.'; }
            }
            part(Aids; "BP Close Indicator Aids")
            {
                Caption = 'Ayudas declaradas';
                SubPageLink = "Project Id" = field("Project Id"), "Revision No." = field("Revision No.");
            }
            group(Deduction)
            {
                Caption = 'Parámetros declarados de deducción informativa';
                field("Deduction Basis"; Rec."Deduction Basis") { ToolTip = 'Selecciona el total congelado con el que contrastar el desglose. No determina qué gastos son fiscalmente elegibles.'; }
                field("Production Amount"; Rec."Production Amount") { ToolTip = 'Indica el coste neto de producción declarado para este escenario, excluidas copias y promoción.'; }
                field("Copies Promotion Amount"; Rec."Copies Promotion Amount") { ToolTip = 'Indica copias y promoción en conjunto, sin duplicarlas en el coste de producción.'; }
                field("Deduction Cost Reference"; Rec."Deduction Cost Reference") { ToolTip = 'Identifica el soporte del desglose declarado y su conciliación con el total de la revisión.'; }
                field("Copies Promotion Cap %"; Rec."Copies Promotion Cap %") { ToolTip = 'Indica el máximo conjunto de copias y promoción como porcentaje del coste de producción declarado antes de ayudas.'; }
                field("Intensity Basis Amount"; Rec."Intensity Basis Amount") { ToolTip = 'Indica la base que has decidido usar para calcular el límite de intensidad de este escenario.'; }
                field("Intensity Reference"; Rec."Intensity Reference") { ToolTip = 'Identifica el soporte y el alcance de la base declarada de intensidad.'; }
                field("Intensity %"; Rec."Intensity %") { ToolTip = 'Indica el porcentaje de intensidad. Al límite que resulte se le restarán las ayudas marcadas para intensidad.'; }
                field("Deduction Rule Reference"; Rec."Deduction Rule Reference") { ToolTip = 'Identifica el criterio, versión o supuesto del que proceden los tramos y porcentajes. No se precarga ningún perfil fiscal.'; }
                field("Deduction Declared"; Rec."Deduction Declared") { ToolTip = 'Confirma que el desglose y los parámetros se han indicado de forma expresa, incluidos los valores cero.'; }
            }
            part(Bands; "BP Close Indicator Bands")
            {
                Caption = 'Tramos progresivos declarados';
                SubPageLink = "Project Id" = field("Project Id"), "Revision No." = field("Revision No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowResults)
            {
                Caption = 'Ver indicadores';
                Image = AnalysisView;
                ToolTip = 'Calcula los indicadores con las declaraciones guardadas de esta revisión. No valida fiscalmente los importes.';

                trigger OnAction()
                var
                    Results: Page "BP Close Indicator Results";
                begin
                    CurrPage.SaveRecord();
                    Results.SetRevision(Rec."Project Id", Rec."Revision No.");
                    Results.Run();
                end;
            }
        }
        area(Promoted)
        {
            actionref(ShowResults_Promoted; ShowResults) { }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        Indicators: Codeunit "BP Cost Close Indicator Mgt.";
    begin
        CostClose.CheckEnabled();
        Indicators.GetRevision(ProjectId, RevisionNo, Revision);
        Rec.ReadIsolation := IsolationLevel::ReadCommitted;
        Rec.FilterGroup(2);
        Rec.SetRange("Project Id", ProjectId);
        Rec.SetRange("Revision No.", RevisionNo);
        Rec.FilterGroup(0);
        Rec.Get(ProjectId, RevisionNo);
    end;

    internal procedure PrepareRevision(NewProjectId: Guid; NewRevisionNo: Integer)
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        Indicators: Codeunit "BP Cost Close Indicator Mgt.";
    begin
        CostClose.CheckEnabled();
        Indicators.Prepare(NewProjectId, NewRevisionNo);
        ProjectId := NewProjectId;
        RevisionNo := NewRevisionNo;
    end;

    var
        Revision: Record "BP Cost Close Revision";
        ProjectId: Guid;
        RevisionNo: Integer;
}
