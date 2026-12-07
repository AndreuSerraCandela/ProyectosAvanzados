namespace MaybeCloud.BePremiere.CostClose;

permissionset 50400 "BP COST CLOSE USER"
{
    Assignable = true;
    Caption = 'Usuario de liquidación de coste de BePremiere';
    Permissions =
        table "BP Cost Close Setup" = X,
        tabledata "BP Cost Close Setup" = R,
        table "BP Cost Close Case" = X,
        tabledata "BP Cost Close Case" = RIM,
        table "BP Cost Close Item" = X,
        tabledata "BP Cost Close Item" = R,
        table "BP Cost Close Summary" = X,
        table "BP Cost Close Balance" = X,
        page "BP Cost Close Case" = X,
        page "BP Cost Close Entries" = X,
        page "BP Cost Close Summary" = X,
        page "BP Cost Close Balances" = X,
        codeunit "BP Cost Close Mgt." = X,
        codeunit "BP Cost Close Balance Mgt." = X;
}
