namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Setup;

pageextension 50401 "BP Cost Close Jobs Setup" extends "Jobs Setup"
{
    actions
    {
        addlast(Processing)
        {
            action(BPCostCloseSetup)
            {
                Caption = 'BePremiere Cost Close Setup';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Cost Close Setup" = M;
                Image = Setup;
                ToolTip = 'Configure whether BePremiere Cost Close is available in this company.';
                RunObject = page "BP Cost Close Setup";
            }
        }
    }
}
