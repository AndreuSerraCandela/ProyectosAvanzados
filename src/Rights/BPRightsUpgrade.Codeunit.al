namespace MaybeCloud.BePremiere.Rights;

codeunit 50462 "BP Rights Upgrade"
{
    Subtype = Upgrade;
    Access = Internal;
    Permissions = tabledata "BP Rights Setup" = ri;

    trigger OnUpgradePerCompany()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.EnsureSetup();
    end;
}
