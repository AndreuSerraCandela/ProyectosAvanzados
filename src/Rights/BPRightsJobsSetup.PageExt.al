namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Setup;

pageextension 50461 "BP Rights Jobs Setup" extends "Jobs Setup"
{
    actions
    {
        addlast(Processing)
        {
            action(BPRightsSetup)
            {
                Caption = 'BePremiere Rights setup', Comment = 'es-ES: Configuración de Derechos de BePremiere';
                ApplicationArea = Jobs;
                AccessByPermission = tabledata "BP Rights Setup" = M;
                Image = Setup;
                ToolTip = 'Enable Rights and manage its catalogs.', Comment = 'es-ES: Activa Derechos y gestiona sus catálogos.';
                RunObject = page "BP Rights Setup";
            }
        }
    }
}
