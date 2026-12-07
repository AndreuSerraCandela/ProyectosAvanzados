namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

permissionset 50401 "BP COST CLOSE ADMIN"
{
    Assignable = true;
    Caption = 'Administrador de liquidación de coste de BePremiere';
    IncludedPermissionSets = "BP COST CLOSE USER";
    Permissions =
        tabledata "BP Cost Close Setup" = IM,
        tabledata "BP Cost Close Item" = IM,
        tabledata "Job Task" = m,
        codeunit "BP Cost Close Mapping Import" = X,
        codeunit "BP Cost Close Mapping Suggest" = X,
        page "BP Cost Close Setup" = X,
        page "BP Cost Close Items" = X,
        page "BP Cost Close Task Mapping" = X,
        tabledata "BP Cost Close Rule" = IMD,
        tabledata "BP Cost Close Rule Base" = IMD,
        tabledata "BP Cost Close Date Rule" = IMD,
        page "BP Cost Close Rules" = X,
        page "BP Cost Close Rule Card" = X,
        page "BP Cost Close Rule Base Lines" = X,
        page "BP Cost Close Date Rules" = X,
        page "BP Cost Close Date Rule Card" = X;
}
