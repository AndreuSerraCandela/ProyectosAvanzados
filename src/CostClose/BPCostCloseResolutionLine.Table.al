namespace MaybeCloud.BePremiere.CostClose;

table 50435 "BP Cost Close Resolution Line"
{
    Access = Internal;
    Caption = 'Importe comunicado por partida en la resolución ICAA';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión presentada'; }
        field(3; "Chapter Code"; Code[20]) { Caption = 'Cód. capítulo'; }
        field(4; "Item Code"; Code[20]) { Caption = 'Cód. partida'; }
        field(5; "Recognized Cost (LCY)"; Decimal)
        {
            Caption = 'Coste reconocido (DL)';
            AutoFormatType = 1;
        }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Chapter Code", "Item Code") { Clustered = true; }
    }
}
