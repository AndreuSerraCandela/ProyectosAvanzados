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

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCreateCase(ProjectNo: Code[20]; var CutOffDate: Date)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterCreateCase(ProjectNo: Code[20])
    begin
    end;

    var
        DisabledErr: Label 'BePremiere Cost Close is not enabled for this company.';
        ProjectNotFoundErr: Label 'The project linked to the cost close case no longer exists.';
}
