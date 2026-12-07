namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Job;
using System.Telemetry;

codeunit 50460 "BP Rights Mgt."
{
    Access = Internal;

    internal procedure EnsureSetup()
    var
        Setup: Record "BP Rights Setup";
    begin
        if Setup.Get() then
            exit;
        Setup.LockTable();
        if Setup.Get() then
            exit;
        Setup.Init();
        Setup.Insert();
    end;

    internal procedure IsEnabled(): Boolean
    var
        Setup: Record "BP Rights Setup";
    begin
        if not Setup.ReadPermission() then
            exit(false);
        if not Setup.Get() then
            exit(false);
        exit(Setup.Enabled);
    end;

    internal procedure CheckEnabled()
    begin
        if not IsEnabled() then
            Error(DisabledErr);
    end;

    internal procedure LinkProject(WorkNo: Code[20]; Project: Record Job): Boolean
    var
        Link: Record "BP Rights Work Project";
        FeatureTelemetry: Codeunit "Feature Telemetry";
    begin
        CheckEnabled();
        OnBeforeLinkProject(WorkNo, Project.SystemId);
        Link.LockTable();
        if Link.Get(WorkNo, Project.SystemId) then
            exit(false);
        Link."Work No." := WorkNo;
        Link."Project Id" := Project.SystemId;
        Link.Insert(true);
        OnAfterLinkProject(WorkNo, Project.SystemId);
        FeatureTelemetry.LogUsage('0000PBS', 'BePremiere Rights', 'Work Linked to Project');
        exit(true);
    end;

    internal procedure NotifyPremiereDateChanged(WorkId: Guid; PreviousDate: Date; NewDate: Date)
    begin
        OnPremiereDateChanged(WorkId, PreviousDate, NewDate);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeLinkProject(WorkNo: Code[20]; ProjectId: Guid)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterLinkProject(WorkNo: Code[20]; ProjectId: Guid)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPremiereDateChanged(WorkId: Guid; PreviousDate: Date; NewDate: Date)
    begin
    end;

    var
        DisabledErr: Label 'BePremiere Rights is disabled in this company or you do not have access to it.', Comment = 'es-ES: Derechos de BePremiere está desactivado en esta empresa o no tienes acceso al módulo.';
}
