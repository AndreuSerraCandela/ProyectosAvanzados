namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

page 50404 "BP Cost Close Task Mapping"
{
    Caption = 'Equivalencias de tareas de proyecto';
    PageType = List;
    SourceTable = "Job Task";
    SourceTableView = where("Job Task Type" = const(Posting));
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;
    Permissions = tabledata "Job Task" = m;

    layout
    {
        area(Content)
        {
            repeater(Tasks)
            {
                field("Job Task No."; Rec."Job Task No.")
                {
                    ToolTip = 'Indica la tarea de registro del proyecto.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Indica la descripción de la tarea de registro.';
                }
                field("BP Cost Chapter Code"; Rec."BP Cost Chapter Code")
                {
                    ToolTip = 'Indica el capítulo de coste al que equivale la tarea.';
                }
                field("BP Cost Item Code"; Rec."BP Cost Item Code")
                {
                    ToolTip = 'Indica la partida de coste a la que equivale la tarea.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PendingAtCutOff)
            {
                Caption = 'Pendientes con coste al corte';
                Image = FilterLines;
                Enabled = not ShowingPending;
                ToolTip = 'Muestra solo tareas sin partida asignada que tienen movimientos de coste hasta la fecha de corte del expediente.';

                trigger OnAction()
                begin
                    SetPendingView(true);
                end;
            }
            action(AllTasks)
            {
                Caption = 'Ver todas las tareas';
                Image = ClearFilter;
                Enabled = ShowingPending;
                ToolTip = 'Quita el filtro de pendientes y vuelve a mostrar todas las tareas del proyecto.';

                trigger OnAction()
                begin
                    SetPendingView(false);
                end;
            }
            action(MatchCatalogue)
            {
                Caption = 'Completar por coincidencia';
                Image = Apply;
                AccessByPermission = codeunit "BP Cost Close Mapping Suggest" = X;
                ToolTip = 'Asigna las tareas que tengan el mismo código y descripción que una única partida del catálogo. No cambia las equivalencias existentes.';

                trigger OnAction()
                var
                    Mapping: Codeunit "BP Cost Close Mapping Suggest";
                begin
                    Mapping.CompleteMappings(Project."No.", '');
                    CurrPage.Update(false);
                end;
            }
            action(CopyFromProject)
            {
                Caption = 'Reutilizar otro proyecto';
                Image = Copy;
                AccessByPermission = codeunit "BP Cost Close Mapping Suggest" = X;
                ToolTip = 'Copia equivalencias de un proyecto revisado cuando coinciden el código y la descripción de la tarea. Completa las demás coincidencias con el catálogo, sin sobrescribir ninguna equivalencia.';

                trigger OnAction()
                var
                    TemplateProject: Record Job;
                    Mapping: Codeunit "BP Cost Close Mapping Suggest";
                    ProjectList: Page "Job List";
                begin
                    TemplateProject.FilterGroup(2);
                    TemplateProject.SetFilter("No.", '<>%1', Project."No.");
                    TemplateProject.FilterGroup(0);
                    ProjectList.SetTableView(TemplateProject);
                    ProjectList.LookupMode(true);
                    ProjectList.Editable(false);
                    if ProjectList.RunModal() <> Action::LookupOK then
                        exit;
                    ProjectList.GetRecord(TemplateProject);
                    Mapping.CompleteMappings(Project."No.", TemplateProject."No.");
                    CurrPage.Update(false);
                end;
            }
            action(AssignItem)
            {
                Caption = 'Asignar partida';
                Image = SelectLineToApply;
                ToolTip = 'Selecciona la partida de liquidación que corresponde a la tarea seleccionada.';

                trigger OnAction()
                var
                    Item: Record "BP Cost Close Item";
                    Items: Page "BP Cost Close Items";
                begin
                    Rec.TestField("Job Task No.");
                    if Item.Get(Rec."BP Cost Chapter Code", Rec."BP Cost Item Code") then
                        Items.SetRecord(Item);
                    Items.LookupMode(true);
                    Items.Editable(false);
                    if Items.RunModal() <> Action::LookupOK then
                        exit;
                    Items.GetRecord(Item);
                    UpdateMapping(Item."Chapter Code", Item."Item Code");
                end;
            }
            action(ClearItem)
            {
                Caption = 'Quitar equivalencia';
                Image = ClearFilter;
                ToolTip = 'Deja sin equivalencia la tarea. Sus movimientos seguirán en el resumen de costes.';

                trigger OnAction()
                begin
                    UpdateMapping('', '');
                end;
            }
            action(ImportMappings)
            {
                Caption = 'Importar equivalencias TSV';
                Image = ImportExcel;
                AccessByPermission = codeunit "BP Cost Close Mapping Import" = X;
                ToolTip = 'Importa equivalencias para este proyecto desde un TSV UTF-8. Crea las partidas que falten y no sustituye las asignaciones existentes.';

                trigger OnAction()
                var
                    MappingImport: Codeunit "BP Cost Close Mapping Import";
                begin
                    MappingImport.Import(Project."No.");
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(PendingAtCutOff_Promoted; PendingAtCutOff)
            {
            }
            actionref(AllTasks_Promoted; AllTasks)
            {
            }
            actionref(MatchCatalogue_Promoted; MatchCatalogue)
            {
            }
            actionref(CopyFromProject_Promoted; CopyFromProject)
            {
            }
            actionref(AssignItem_Promoted; AssignItem)
            {
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        if IsNullGuid(ProjectId) then
            Error(OpenFromCaseErr);

        Project.GetBySystemId(ProjectId);
        Rec.FilterGroup(2);
        Rec.SetRange("Job No.", Project."No.");
        Rec.SetRange("Posting Date Filter", 0D, CutOffDate);
        Rec.FilterGroup(0);
    end;

    procedure SetCase(ProjectSystemId: Guid; CaseCutOffDate: Date)
    begin
        ProjectId := ProjectSystemId;
        CutOffDate := CaseCutOffDate;
    end;

    local procedure SetPendingView(ShowPending: Boolean)
    begin
        ShowingPending := ShowPending;
        Rec.FilterGroup(2);
        if ShowPending then begin
            Rec.SetRange("BP Cost Item Code", '');
            Rec.SetFilter("BP Cost Usage Count", '>0');
        end else begin
            Rec.SetRange("BP Cost Item Code");
            Rec.SetRange("BP Cost Usage Count");
        end;
        Rec.FilterGroup(0);
        CurrPage.Update(false);
    end;

    local procedure UpdateMapping(ChapterCode: Code[20]; ItemCode: Code[20])
    var
        Task: Record "Job Task";
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        Rec.TestField("Job Task No.");
        Task.Get(Rec."Job No.", Rec."Job Task No.");
        Task.TestField("Job Task Type", Task."Job Task Type"::Posting);
        Task."BP Cost Chapter Code" := ChapterCode;
        Task."BP Cost Item Code" := ItemCode;
        Task.Modify(true);
        Rec := Task;
        CurrPage.Update(false);
    end;

    var
        Project: Record Job;
        ProjectId: Guid;
        CutOffDate: Date;
        ShowingPending: Boolean;
        OpenFromCaseErr: Label 'Abre las equivalencias de tareas desde un expediente de liquidación de coste.';
}
