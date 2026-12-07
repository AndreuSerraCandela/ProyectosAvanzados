namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

pageextension 50400 "BP Cost Close Job" extends "Job Card"
{
    actions
    {
        addlast("&Job")
        {
            action(BPCostCloseCase)
            {
                Caption = 'Cost Close Case';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Cost Close Case" = R;
                Image = CostBudget;
                ToolTip = 'Open or create the cost close case for this project.';
                Visible = CostCloseEnabled;

                trigger OnAction()
                var
                    CostClose: Codeunit "BP Cost Close Mgt.";
                begin
                    CostClose.OpenCase(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Setup: Record "BP Cost Close Setup";
    begin
        CostCloseEnabled := false;
        if (Rec."No." = '') or not Setup.ReadPermission() then
            exit;

        if Setup.Get() then
            CostCloseEnabled := Setup.Enabled;
    end;

    var
        CostCloseEnabled: Boolean;
}
