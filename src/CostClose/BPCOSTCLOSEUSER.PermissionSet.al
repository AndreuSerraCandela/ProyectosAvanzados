namespace MaybeCloud.BePremiere.CostClose;

permissionset 50400 "BP COST CLOSE USER"
{
    Assignable = true;
    Caption = 'BePremiere Cost Close User';
    Permissions =
        table "BP Cost Close Setup" = X,
        tabledata "BP Cost Close Setup" = R,
        table "BP Cost Close Case" = X,
        tabledata "BP Cost Close Case" = RIM,
        page "BP Cost Close Case" = X,
        page "BP Cost Close Entries" = X,
        codeunit "BP Cost Close Mgt." = X;
}
