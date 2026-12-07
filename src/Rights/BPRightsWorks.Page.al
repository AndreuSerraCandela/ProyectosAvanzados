namespace MaybeCloud.BePremiere.Rights;

page 50465 "BP Rights Works"
{
    Caption = 'BePremiere audiovisual works', Comment = 'es-ES: Obras audiovisuales de BePremiere';
    PageType = List;
    SourceTable = "BP Rights Work";
    CardPageId = "BP Rights Work";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Works)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the permanent reference of this work.', Comment = 'es-ES: Indica la referencia permanente de la obra.';
                }
                field(Title; Rec.Title)
                {
                    ToolTip = 'Specifies the title of the work.', Comment = 'es-ES: Indica el título de la obra.';
                }
                field(Kind; Rec.Kind)
                {
                    ToolTip = 'Specifies the format of the work.', Comment = 'es-ES: Indica el formato de la obra.';
                }
                field("Parent Work No."; Rec."Parent Work No.")
                {
                    ToolTip = 'Specifies the parent work, if applicable.', Comment = 'es-ES: Indica la obra superior, cuando corresponde.';
                }
                field("Premiere Date"; Rec."Premiere Date")
                {
                    ToolTip = 'Specifies the actual premiere date.', Comment = 'es-ES: Indica la fecha efectiva de estreno.';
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
