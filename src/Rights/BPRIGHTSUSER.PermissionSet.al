namespace MaybeCloud.BePremiere.Rights;

permissionset 50460 "BP RIGHTS USER"
{
    Assignable = true;
    Caption = 'BePremiere Rights user', Comment = 'es-ES: Usuario de Derechos de BePremiere';
    Permissions =
        tabledata "BP Rights Setup" = R,
        tabledata "BP Rights Work" = RIMD,
        tabledata "BP Rights Work Project" = RID,
        tabledata "BP Rights Scope" = R,
        tabledata "BP Rights Contract Type" = R,
        table "BP Rights Setup" = X,
        table "BP Rights Work" = X,
        table "BP Rights Work Project" = X,
        table "BP Rights Scope" = X,
        table "BP Rights Contract Type" = X,
        codeunit "BP Rights Mgt." = X,
        page "BP Rights Work" = X,
        page "BP Rights Works" = X,
        page "BP Rights Work Projects" = X;
}
