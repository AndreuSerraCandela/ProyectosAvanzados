namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Job;

pageextension 50462 "BP Rights Projects" extends "Job List"
{
    actions
    {
        addlast("&Job")
        {
            action(BPRightsWorks)
            {
                Caption = 'BePremiere audiovisual works', Comment = 'es-ES: Obras audiovisuales de BePremiere';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Rights Work" = R;
                Image = Job;
                ToolTip = 'Open the audiovisual work catalog.', Comment = 'es-ES: Abre el catálogo de obras audiovisuales.';
                Visible = ShowRights;

                trigger OnAction()
                begin
                    Page.Run(Page::"BP Rights Works");
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
        Setup: Record "BP Rights Setup";
    begin
        if Setup.ReadPermission() then
            ShowRights := Rights.IsEnabled();
    end;

    var
        ShowRights: Boolean;
}
