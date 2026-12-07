namespace MaybeCloud.BePremiere.Rights;

page 50461 "BP Rights Work"
{
    Caption = 'Audiovisual work', Comment = 'es-ES: Obra audiovisual';
    PageType = Card;
    SourceTable = "BP Rights Work";
    ApplicationArea = Jobs;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'es-ES: General';

                field("No."; Rec."No.")
                {
                    ShowMandatory = true;
                    ToolTip = 'Specifies the permanent reference of this work.', Comment = 'es-ES: Indica la referencia permanente de la obra.';
                }
                field(Title; Rec.Title)
                {
                    ShowMandatory = true;
                    ToolTip = 'Specifies the title of the work.', Comment = 'es-ES: Indica el título de la obra.';
                }
                field(Kind; Rec.Kind)
                {
                    ShowMandatory = true;
                    ToolTip = 'Specifies the format of the work.', Comment = 'es-ES: Indica el formato de la obra.';
                }
                field("Parent Work No."; Rec."Parent Work No.")
                {
                    ToolTip = 'Specifies the series for a season or the season for an episode.', Comment = 'es-ES: Indica la serie de una temporada o la temporada de un episodio.';
                }
                field(Documentary; Rec.Documentary)
                {
                    ToolTip = 'Specifies whether the work is a documentary.', Comment = 'es-ES: Indica si la obra es un documental.';
                }
                field(Animation; Rec.Animation)
                {
                    ToolTip = 'Specifies whether the work is animated.', Comment = 'es-ES: Indica si la obra es de animación.';
                }
                field("Original Language Code"; Rec."Original Language Code")
                {
                    ToolTip = 'Specifies the primary original language; it does not determine licensed languages.', Comment = 'es-ES: Indica el idioma original principal; no determina los idiomas licenciados.';
                }
                field("Duration Minutes"; Rec."Duration Minutes")
                {
                    ToolTip = 'Specifies the running time in minutes.', Comment = 'es-ES: Indica la duración de la obra en minutos.';
                }
            }
            group(Dates)
            {
                Caption = 'Dates and rating', Comment = 'es-ES: Fechas y calificación';

                field("Premiere Date"; Rec."Premiere Date")
                {
                    ToolTip = 'Specifies the actual premiere date. Leave blank if not yet known.', Comment = 'es-ES: Indica la fecha efectiva de estreno. Déjala en blanco si todavía no se conoce.';
                }
                field("Nationality Certificate Date"; Rec."Nationality Certificate Date")
                {
                    ToolTip = 'Specifies the date of the nationality certificate.', Comment = 'es-ES: Indica la fecha del certificado de nacionalidad.';
                }
                field(Classification; Rec.Classification)
                {
                    ToolTip = 'Specifies the rating stated in the applicable classification.', Comment = 'es-ES: Indica la calificación otorgada a la obra.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Projects)
            {
                Caption = 'Projects', Comment = 'es-ES: Proyectos';
                ToolTip = 'Open the Business Central projects linked to this work.', Comment = 'es-ES: Abre los proyectos de Business Central vinculados a la obra.';
                Image = Job;
                trigger OnAction()
                var
                    Links: Page "BP Rights Work Projects";
                begin
                    CurrPage.SaveRecord();
                    Links.SetWork(Rec."No.");
                    Links.Run();
                end;
            }
        }
        area(Promoted)
        {
            actionref(Projects_Promoted; Projects) { }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
    end;
}
