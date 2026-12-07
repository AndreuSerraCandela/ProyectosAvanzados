namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;
using Microsoft.Projects.Project.Ledger;
using System.Telemetry;

codeunit 50400 "BP Cost Close Mgt."
{
    Access = Internal;

    procedure CheckEnabled()
    var
        Setup: Record "BP Cost Close Setup";
    begin
        if not Setup.Get() then
            Error(DisabledErr);
        if not Setup.Enabled then
            Error(DisabledErr);
    end;

    procedure OpenCase(Project: Record Job)
    var
        CostCloseCase: Record "BP Cost Close Case";
        FeatureTelemetry: Codeunit "Feature Telemetry";
        CutOffDate: Date;
    begin
        CheckEnabled();
        Project.TestField("No.");
        if not CostCloseCase.Get(Project.SystemId) then begin
            CostCloseCase.LockTable();
            if not CostCloseCase.Get(Project.SystemId) then begin
                CutOffDate := WorkDate();
                OnBeforeCreateCase(Project."No.", CutOffDate);
                CostCloseCase.Init();
                CostCloseCase."Project Id" := Project.SystemId;
                CostCloseCase.Validate("Cut-off Date", CutOffDate);
                CostCloseCase.Insert(true);
                OnAfterCreateCase(Project."No.");
                FeatureTelemetry.LogUsage('0000PCC', 'BePremiere Cost Close', 'Cost Close Case Created');
            end;
        end;
        CostCloseCase.SetRecFilter();
        Page.Run(Page::"BP Cost Close Case", CostCloseCase);
    end;

    procedure SetSourceFilters(var ProjectEntry: Record "Job Ledger Entry"; CostCloseCase: Record "BP Cost Close Case")
    var
        Project: Record Job;
    begin
        CheckEnabled();
        CostCloseCase.TestField("Cut-off Date");
        if not Project.GetBySystemId(CostCloseCase."Project Id") then
            Error(ProjectNotFoundErr);

        ProjectEntry.SetRange("Job No.", Project."No.");
        ProjectEntry.SetRange("Entry Type", ProjectEntry."Entry Type"::Usage);
        ProjectEntry.SetRange("Posting Date", 0D, CostCloseCase."Cut-off Date");
    end;

    procedure BuildSummary(var Summary: Record "BP Cost Close Summary"; CostCloseCase: Record "BP Cost Close Case")
    var
        ProjectEntry: Record "Job Ledger Entry";
        Item: Record "BP Cost Close Item";
        PreviousTaskNo: Code[20];
        IsFirstTask: Boolean;
    begin
        SetSourceFilters(ProjectEntry, CostCloseCase);
        Summary.Reset();
        Summary.DeleteAll();
        SortByTask(ProjectEntry);
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.", "Total Cost (LCY)");
        PreviousTaskNo := '';
        IsFirstTask := true;
        if ProjectEntry.FindSet() then
            repeat
                if IsFirstTask or (PreviousTaskNo <> ProjectEntry."Job Task No.") then begin
                    ResolveItem(ProjectEntry, Item);
                    PreviousTaskNo := ProjectEntry."Job Task No.";
                    IsFirstTask := false;
                end;
                AddToSummary(Summary, Item, ProjectEntry."Total Cost (LCY)");
            until ProjectEntry.Next() = 0;
        if Summary.FindFirst() then;
    end;

    procedure MarkSummaryEntries(var ProjectEntry: Record "Job Ledger Entry"; ChapterCode: Code[20]; ItemCode: Code[20])
    var
        Item: Record "BP Cost Close Item";
        PreviousTaskNo: Code[20];
        IsFirstTask: Boolean;
        IsMatch: Boolean;
    begin
        SortByTask(ProjectEntry);
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.");
        PreviousTaskNo := '';
        IsFirstTask := true;
        if ProjectEntry.FindSet() then
            repeat
                if IsFirstTask or (PreviousTaskNo <> ProjectEntry."Job Task No.") then begin
                    ResolveItem(ProjectEntry, Item);
                    IsMatch := (Item."Chapter Code" = ChapterCode) and (Item."Item Code" = ItemCode);
                    PreviousTaskNo := ProjectEntry."Job Task No.";
                    IsFirstTask := false;
                end;
                if IsMatch then
                    ProjectEntry.Mark(true);
            until ProjectEntry.Next() = 0;
        ProjectEntry.SetLoadFields();
        ProjectEntry.SetCurrentKey("Entry No.");
        ProjectEntry.MarkedOnly(true);
    end;

    local procedure SortByTask(var ProjectEntry: Record "Job Ledger Entry")
    begin
        ProjectEntry.SetCurrentKey("Job No.", "Job Task No.");
    end;

    internal procedure MarkAnalysisEntries(var ProjectEntry: Record "Job Ledger Entry"; CostCloseCase: Record "BP Cost Close Case"; ChapterCode: Code[20]; ItemCode: Code[20])
    var
        Item: Record "BP Cost Close Item";
        MappedItem: Record "BP Cost Close Item";
        DateRuleMgt: Codeunit "BP Cost Close Date Rule Mgt.";
        PreviousTaskNo: Code[20];
        DateTrace: Text[250];
        FirstEntry: Boolean;
    begin
        SortByTask(ProjectEntry);
        ProjectEntry.SetLoadFields("Job No.", "Job Task No.", "Posting Date", "Document No.", "Document Line No.");
        PreviousTaskNo := '';
        FirstEntry := true;
        if ProjectEntry.FindSet() then
            repeat
                if FirstEntry or (PreviousTaskNo <> ProjectEntry."Job Task No.") then begin
                    ResolveItem(ProjectEntry, MappedItem);
                    PreviousTaskNo := ProjectEntry."Job Task No.";
                    FirstEntry := false;
                end;
                Item := MappedItem;
                DateRuleMgt.Reclassify(ProjectEntry, CostCloseCase, Item, DateTrace);
                if (Item."Chapter Code" = ChapterCode) and (Item."Item Code" = ItemCode) then
                    ProjectEntry.Mark(true);
            until ProjectEntry.Next() = 0;
        ProjectEntry.SetLoadFields();
        ProjectEntry.SetCurrentKey("Entry No.");
        ProjectEntry.MarkedOnly(true);
    end;

    internal procedure ResolveItem(ProjectEntry: Record "Job Ledger Entry"; var Item: Record "BP Cost Close Item")
    var
        Task: Record "Job Task";
    begin
        Task.SetLoadFields("BP Cost Chapter Code", "BP Cost Item Code");
        if Task.Get(ProjectEntry."Job No.", ProjectEntry."Job Task No.") then
            if (Task."BP Cost Chapter Code" <> '') and (Task."BP Cost Item Code" <> '') then
                if Item.Get(Task."BP Cost Chapter Code", Task."BP Cost Item Code") then
                    exit;
        Clear(Item);
        Item.Init();
        Item.Description := UnmappedLbl;
    end;

    local procedure AddToSummary(var Summary: Record "BP Cost Close Summary"; Item: Record "BP Cost Close Item"; Cost: Decimal)
    begin
        if not Summary.Get(Item."Chapter Code", Item."Item Code") then begin
            Summary.Init();
            Summary."Chapter Code" := Item."Chapter Code";
            Summary."Item Code" := Item."Item Code";
            Summary.Description := Item.Description;
            Summary.Insert();
        end;
        Summary."Posted Cost (LCY)" += Cost;
        Summary."Entry Count" += 1;
        Summary.Modify();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCreateCase(ProjectNo: Code[20]; var CutOffDate: Date)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterCreateCase(ProjectNo: Code[20])
    begin
    end;

    var
        DisabledErr: Label 'La liquidación de coste de BePremiere no está activada en esta empresa.';
        ProjectNotFoundErr: Label 'Ya no existe el proyecto vinculado al expediente de liquidación de coste.';
        UnmappedLbl: Label 'Sin equivalencia';
}
