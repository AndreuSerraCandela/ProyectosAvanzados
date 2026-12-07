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
                Caption = 'Configuración de liquidación de coste de BePremiere';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Cost Close Setup" = M;
                Image = Setup;
                ToolTip = 'Configura si la liquidación de coste de BePremiere está disponible en esta empresa.';
                RunObject = page "BP Cost Close Setup";
            }
        }
    }
}
