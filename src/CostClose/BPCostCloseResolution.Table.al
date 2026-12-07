namespace MaybeCloud.BePremiere.CostClose;

table 50434 "BP Cost Close Resolution"
{
    Access = Internal;
    Caption = 'Seguimiento del desglose de la resolución ICAA';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión presentada'; }
        field(3; "Detail Reconciled"; Boolean) { Caption = 'Desglose conciliado'; }
        field(4; "Detail Version"; Integer) { Caption = 'Versión del desglose'; }
    }

    keys
    {
        key(PK; "Project Id") { Clustered = true; }
    }
}
