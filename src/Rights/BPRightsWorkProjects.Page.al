namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Job;

page 50462 "BP Rights Work Projects"
{
    Caption = 'Links between works and projects', Comment = 'es-ES: Vínculos entre obras y proyectos';
    PageType = List;
    SourceTable = "BP Rights Work Project";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Links)
            {
                field("Work No."; Rec."Work No.")
                {
                    ToolTip = 'Specifies the linked work. Select it to open the work card.', Comment = 'es-ES: Indica la obra vinculada. Selecciónala para abrir su ficha.';
                    DrillDown = true;
                    trigger OnDrillDown()
                    var
                        Work: Record "BP Rights Work";
                    begin
                        Work.Get(Rec."Work No.");
                        Page.Run(Page::"BP Rights Work", Work);
                    end;
                }
                field("Work Title"; Rec."Work Title")
                {
                    ToolTip = 'Specifies the title of the linked work.', Comment = 'es-ES: Indica el título de la obra vinculada.';
                }
                field("Project No."; Rec."Project No.")
                {
                    ToolTip = 'Specifies the current project number. A blank number means the project no longer exists.', Comment = 'es-ES: Indica el número actual del proyecto. Si está vacío, el proyecto ya no existe.';
                    DrillDown = true;
                    trigger OnDrillDown()
                    var
                        Project: Record Job;
                    begin
                        if not Project.GetBySystemId(Rec."Project Id") then
                            Error(MissingProjectErr);
                        Page.Run(Page::"Job Card", Project);
                    end;
                }
                field("Project Description"; Rec."Project Description")
                {
                    ToolTip = 'Specifies the description of the linked project.', Comment = 'es-ES: Indica la descripción del proyecto vinculado.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LinkProject)
            {
                Caption = 'Link project', Comment = 'es-ES: Vincular proyecto';
                ToolTip = 'Select a Business Central project to link to this work.', Comment = 'es-ES: Selecciona un proyecto de Business Central para vincularlo a la obra.';
                Image = Link;
                Visible = FromWork;
                AccessByPermission = tabledata "BP Rights Work Project" = I;
                trigger OnAction()
                var
                    Project: Record Job;
                    ProjectList: Page "Job List";
                begin
                    ProjectList.LookupMode(true);
                    if ProjectList.RunModal() <> Action::LookupOK then
                        exit;
                    ProjectList.GetRecord(Project);
                    Link(WorkNo, Project);
                end;
            }
            action(LinkWork)
            {
                Caption = 'Link work', Comment = 'es-ES: Vincular obra';
                ToolTip = 'Select a work to link to this project.', Comment = 'es-ES: Selecciona una obra para vincularla al proyecto.';
                Image = Link;
                Visible = not FromWork;
                AccessByPermission = tabledata "BP Rights Work Project" = I;
                trigger OnAction()
                var
                    Project: Record Job;
                    Work: Record "BP Rights Work";
                    Works: Page "BP Rights Works";
                begin
                    if not Project.GetBySystemId(ProjectId) then
                        Error(MissingProjectErr);
                    Works.LookupMode(true);
                    if Works.RunModal() <> Action::LookupOK then
                        exit;
                    Works.GetRecord(Work);
                    Link(Work."No.", Project);
                end;
            }
            action(RemoveLink)
            {
                Caption = 'Remove link', Comment = 'es-ES: Quitar vínculo';
                ToolTip = 'Unlink the selected work and project without deleting either record.', Comment = 'es-ES: Desvincula la obra y el proyecto seleccionados sin eliminar ninguno.';
                Image = UnLinkAccount;
                AccessByPermission = tabledata "BP Rights Work Project" = D;
                trigger OnAction()
                var
                    WorkProject: Record "BP Rights Work Project";
                begin
                    if not WorkProject.Get(Rec."Work No.", Rec."Project Id") then
                        exit;
                    if not Confirm(RemoveQst, false, Rec."Work No.") then
                        exit;
                    WorkProject.Delete(true);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(LinkProject_Promoted; LinkProject) { }
            actionref(LinkWork_Promoted; LinkWork) { }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        Rec.FilterGroup(2);
        if FromWork and (WorkNo <> '') then
            Rec.SetRange("Work No.", WorkNo)
        else
            if not IsNullGuid(ProjectId) then begin
                Rec.SetCurrentKey("Project Id", "Work No.");
                Rec.SetRange("Project Id", ProjectId);
            end else
                Error(SelectContextErr);
        Rec.FilterGroup(0);
    end;

    internal procedure SetWork(NewWorkNo: Code[20])
    begin
        WorkNo := NewWorkNo;
        FromWork := true;
    end;

    internal procedure SetProject(NewProjectId: Guid)
    begin
        ProjectId := NewProjectId;
        FromWork := false;
    end;

    local procedure Link(SelectedWorkNo: Code[20]; Project: Record Job)
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        if not Rights.LinkProject(SelectedWorkNo, Project) then
            Message(AlreadyLinkedMsg);
        CurrPage.Update(false);
    end;

    var
        ProjectId: Guid;
        WorkNo: Code[20];
        FromWork: Boolean;
        MissingProjectErr: Label 'The project no longer exists.', Comment = 'es-ES: El proyecto ya no existe.';
        SelectContextErr: Label 'Open links from a project or a work card.', Comment = 'es-ES: Abre los vínculos desde la ficha de un proyecto o de una obra.';
        AlreadyLinkedMsg: Label 'The work is already linked to this project.', Comment = 'es-ES: La obra ya está vinculada a este proyecto.';
        RemoveQst: Label 'Remove the selected project link for work %1?', Comment = 'es-ES: ¿Quitar el vínculo de la obra %1 con el proyecto seleccionado?';
}
