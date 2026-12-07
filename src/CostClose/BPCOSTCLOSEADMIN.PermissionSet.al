namespace MaybeCloud.BePremiere.CostClose;

permissionset 50401 "BP COST CLOSE ADMIN"
{
    Assignable = true;
    Caption = 'BePremiere Cost Close Administrator';
    IncludedPermissionSets = "BP COST CLOSE USER";
    Permissions =
        tabledata "BP Cost Close Setup" = IM,
        page "BP Cost Close Setup" = X;
}
