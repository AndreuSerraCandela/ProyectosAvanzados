namespace MaybeCloud.BePremiere.CostClose;

table 50403 "BP Cost Close Summary"
{
    Access = Internal;
    TableType = Temporary;
    Caption = 'Resumen de liquidación de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Chapter Code"; Code[20])
        {
            Caption = 'Cód. capítulo';
        }
        field(2; "Item Code"; Code[20])
        {
            Caption = 'Cód. partida';
        }
        field(3; Description; Text[100])
        {
            Caption = 'Descripción';
        }
        field(4; "Posted Cost (LCY)"; Decimal)
        {
            Caption = 'Coste registrado (DL)';
            AutoFormatType = 1;
        }
        field(5; "Entry Count"; Integer)
        {
            Caption = 'N.º de movimientos';
        }
        field(6; "Supported Cost (LCY)"; Decimal)
        {
            Caption = 'Coste acreditado (DL)';
            AutoFormatType = 1;
        }
        field(7; "Excess (LCY)"; Decimal)
        {
            Caption = 'Exceso sobre el límite (DL)';
            AutoFormatType = 1;
        }
        field(8; "Eligible Cost (LCY)"; Decimal)
        {
            Caption = 'Coste computable estimado (DL)';
            AutoFormatType = 1;
        }
        field(9; "Rule Trace"; Text[250])
        {
            Caption = 'Regla aplicada o aviso';
        }
        field(10; "Pending Entry Count"; Integer)
        {
            Caption = 'Mov. no acreditados íntegramente';
        }
    }

    keys
    {
        key(PK; "Chapter Code", "Item Code")
        {
            Clustered = true;
        }
    }
}
