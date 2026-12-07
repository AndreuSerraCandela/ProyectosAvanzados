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
        Rec.FilterGroup(0);
    end;

    procedure SetProject(ProjectSystemId: Guid)
    begin
        ProjectId := ProjectSystemId;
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
        OpenFromCaseErr: Label 'Abre las equivalencias de tareas desde un expediente de liquidación de coste.';
}
