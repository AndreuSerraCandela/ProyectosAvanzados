namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

codeunit 50403 "BP Cost Close Mapping Suggest"
{
    Access = Internal;
    Permissions = tabledata "Job Task" = m;

    procedure CompleteMappings(ProjectNo: Code[20]; TemplateNo: Code[20])
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        Assigned: Integer;
        Kept: Integer;
        Unmatched: Integer;
    begin
        CostClose.CheckEnabled();
        AssignMissing(ProjectNo, TemplateNo, Assigned, Kept, Unmatched);
        Message(DoneMsg, Assigned, Kept, Unmatched);
    end;

    internal procedure AssignMissing(ProjectNo: Code[20]; TemplateNo: Code[20]; var Assigned: Integer; var Kept: Integer; var Unmatched: Integer)
    var
        Project: Record Job;
        Task: Record "Job Task";
        Item: Record "BP Cost Close Item";
    begin
        Project.Get(ProjectNo);
        if TemplateNo <> '' then begin
            if TemplateNo = ProjectNo then
                Error(SameProjectErr);
            Project.Get(TemplateNo);
        end;

        Assigned := 0;
        Kept := 0;
        Unmatched := 0;
        Task.SetRange("Job No.", ProjectNo);
        Task.SetRange("Job Task Type", Task."Job Task Type"::Posting);
        if Task.FindSet(true) then
            repeat
                if (Task."BP Cost Chapter Code" <> '') or (Task."BP Cost Item Code" <> '') then
                    Kept += 1
                else
                    if FindItem(Task, TemplateNo, Item) then begin
                        Task."BP Cost Chapter Code" := Item."Chapter Code";
                        Task."BP Cost Item Code" := Item."Item Code";
                        Task.Modify(true);
                        Assigned += 1;
                    end else
                        Unmatched += 1;
            until Task.Next() = 0;
    end;

    local procedure FindItem(Task: Record "Job Task"; TemplateNo: Code[20]; var Item: Record "BP Cost Close Item"): Boolean
    var
        TemplateTask: Record "Job Task";
        TaskDescription: Text;
    begin
        TaskDescription := Normalized(Task.Description);
        if TaskDescription = '' then
            exit(false);

        // A validated template may override the same-numbered catalogue item.
        if TemplateNo <> '' then
            if TemplateTask.Get(TemplateNo, Task."Job Task No.") then
                if (TemplateTask."Job Task Type" = TemplateTask."Job Task Type"::Posting) and
                   (Normalized(TemplateTask.Description) = TaskDescription)
                then
                    if (TemplateTask."BP Cost Chapter Code" <> '') or (TemplateTask."BP Cost Item Code" <> '') then begin
                        Item.Reset();
                        exit(Item.Get(TemplateTask."BP Cost Chapter Code", TemplateTask."BP Cost Item Code"));
                    end;

        exit(FindUniqueCatalogueItem(Task."Job Task No.", TaskDescription, Item));
    end;

    local procedure FindUniqueCatalogueItem(TaskNo: Code[20]; TaskDescription: Text; var Item: Record "BP Cost Close Item"): Boolean
    var
        Candidate: Record "BP Cost Close Item";
        Found: Boolean;
    begin
        Candidate.SetCurrentKey("Item Code");
        Candidate.SetRange("Item Code", TaskNo);
        if Candidate.FindSet() then
            repeat
                if Normalized(Candidate.Description) = TaskDescription then begin
                    if Found then
                        exit(false);
                    Item := Candidate;
                    Found := true;
                end;
            until Candidate.Next() = 0;
        exit(Found);
    end;

    local procedure Normalized(Description: Text): Text
    begin
        exit(UpperCase(DelChr(Description, '<>', ' ')));
    end;

    var
        SameProjectErr: Label 'Elige como plantilla un proyecto distinto del proyecto que estás clasificando.';
        DoneMsg: Label 'Nuevas equivalencias: %1. Asignaciones conservadas: %2. Tareas sin coincidencia: %3.', Comment = '%1 = nuevas, %2 = conservadas, %3 = sin coincidencia';
}
