namespace MaybeCloud.BePremiere.CostClose;

page 50442 "BP Close Indicator Aids"
{
    Caption = 'Detalle declarado de ayudas';
    PageType = ListPart;
    SourceTable = "BP Cost Close Indicator Aid";
    ApplicationArea = Jobs;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Aids)
            {
                field(Code; Rec.Code) { ToolTip = 'Identifica la ayuda de forma única dentro de la revisión. Declara cada ayuda una sola vez.'; }
                field(Description; Rec.Description) { ToolTip = 'Indica el concepto, programa o entidad que concede la ayuda.'; }
                field(Amount; Rec.Amount) { ToolTip = 'Indica el importe declarado en divisa local para esta revisión.'; }
                field(Reference; Rec.Reference) { ToolTip = 'Identifica la resolución, expediente o soporte del importe y de su imputación.'; }
                field("For Producer"; Rec."For Producer") { ToolTip = 'Marca si la ayuda debe restarse de la base elegida para estimar la inversión del productor.'; }
                field("For Deduction"; Rec."For Deduction") { ToolTip = 'Marca si la ayuda debe restarse de la base de la deducción informativa.'; }
                field("For Intensity"; Rec."For Intensity") { ToolTip = 'Marca si la ayuda consume parte del límite de intensidad declarado.'; }
                field(Declared; Rec.Declared) { ToolTip = 'Confirma que has declarado el importe y decidido cada imputación, incluso si el importe es cero o la ayuda no se imputa a ningún cálculo.'; }
            }
        }
    }
}
