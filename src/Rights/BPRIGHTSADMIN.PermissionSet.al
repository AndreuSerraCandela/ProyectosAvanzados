namespace MaybeCloud.BePremiere.Rights;

permissionset 50461 "BP RIGHTS ADMIN"
{
    Assignable = true;
    Caption = 'BePremiere Rights administrator', Comment = 'es-ES: Administrador de Derechos de BePremiere';
    IncludedPermissionSets = "BP RIGHTS USER";
    Permissions =
        tabledata "BP Rights Setup" = IM,
        tabledata "BP Rights Scope" = IMD,
        tabledata "BP Rights Contract Type" = IMD,
        page "BP Rights Setup" = X,
        page "BP Rights Scopes" = X,
        page "BP Rights Contract Types" = X;
}
