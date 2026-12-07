namespace MaybeCloud.BePremiere.CostClose;

table 50451 "BP Cost Close Outstanding"
{
    Access = Internal;
    TableType = Temporary;
    Caption = 'Saldos pendientes al cierre';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Is Purchase"; Boolean) { Caption = 'Es una compra'; }
        field(2; "Ledger Entry No."; Integer) { Caption = 'N.º movimiento contable'; }
        field(3; "Accounting Source"; Enum "BP Cost Close Evidence Source") { Caption = 'Origen contable'; }
        field(4; "Account No."; Code[20]) { Caption = 'N.º proveedor o empleado'; }
        field(5; "Document No."; Code[20]) { Caption = 'N.º documento'; }
        field(6; "Posting Date"; Date) { Caption = 'Fecha de registro'; }
        field(7; "Currency Code"; Code[10]) { Caption = 'Divisa'; }
        field(8; "Remaining Amount"; Decimal)
        {
            Caption = 'Saldo pendiente del documento';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(9; "Project Cost (LCY)"; Decimal)
        {
            Caption = 'Coste imputado al proyecto (DL)';
            AutoFormatType = 1;
        }
    }

    keys
    {
        key(PK; "Is Purchase", "Ledger Entry No.") { Clustered = true; }
    }
}
