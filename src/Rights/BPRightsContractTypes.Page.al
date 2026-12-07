namespace MaybeCloud.BePremiere.Rights;

page 50464 "BP Rights Contract Types"
{
    Caption = 'Rights contract types', Comment = 'es-ES: Tipos de contrato de derechos';
    PageType = List;
    SourceTable = "BP Rights Contract Type";
    ApplicationArea = Jobs;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Types)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the unique contract type code.', Comment = 'es-ES: Indica el código único del tipo de contrato.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the name of the contract type.', Comment = 'es-ES: Indica el nombre del tipo de contrato.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies whether the contract type should be excluded from use in new contracts.', Comment = 'es-ES: Indica si se debe evitar usar el tipo en nuevos contratos.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
    end;
}
