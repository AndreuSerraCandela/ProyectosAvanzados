namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Job;

pageextension 50460 "BP Rights Job" extends "Job Card"
{
    actions
    {
        addlast("&Job")
        {
            action(BPRightsLinkedWorks)
            {
                Caption = 'Linked audiovisual works', Comment = 'es-ES: Obras audiovisuales vinculadas';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Rights Work Project" = R;
                Image = Job;
                ToolTip = 'Open the works linked to this project.', Comment = 'es-ES: Abre las obras vinculadas a este proyecto.';
                Visible = ShowRights;

                trigger OnAction()
                var
                    WorkProjects: Page "BP Rights Work Projects";
                begin
                    WorkProjects.SetProject(Rec.SystemId);
                    WorkProjects.Run();
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Rights: Codeunit "BP Rights Mgt.";
        Setup: Record "BP Rights Setup";
    begin
        ShowRights := false;
        if IsNullGuid(Rec.SystemId) or not Setup.ReadPermission() then
            exit;
        ShowRights := Rights.IsEnabled();
    end;

    var
        ShowRights: Boolean;
}
