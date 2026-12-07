namespace MaybeCloud.BePremiere.Rights;

codeunit 50461 "BP Rights Install"
{
    Subtype = Install;
    Access = Internal;
    Permissions = tabledata "BP Rights Setup" = ri;

    trigger OnInstallAppPerCompany()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.EnsureSetup();
    end;
}
