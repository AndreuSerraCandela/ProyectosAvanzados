namespace MaybeCloud.BePremiere.CostClose;

table 50411 "BP Cost Close Evidence"
{
    Access = Internal;
    TableType = Temporary;
    Caption = 'Evidencia contable y revisión al corte';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Entry No."; Integer) { Caption = 'N.º mov. proyecto'; }
        field(2; "Project Task No."; Code[20]) { Caption = 'N.º tarea'; }
        field(3; "Posting Date"; Date) { Caption = 'Fecha de registro'; }
        field(4; "Document No."; Code[20]) { Caption = 'N.º documento'; }
        field(5; "Posted Cost (LCY)"; Decimal)
        {
            Caption = 'Coste registrado (DL)';
            AutoFormatType = 1;
        }
        field(6; "Accounting Source"; Enum "BP Cost Close Evidence Source") { Caption = 'Vínculo contable'; }
        field(7; "Ledger Entry No."; Integer) { Caption = 'N.º mov. vinculado'; }
        field(8; "Balance State"; Enum "BP Cost Close Evidence Balance") { Caption = 'Estado contable al corte'; }
        field(9; "Currency Code"; Code[10]) { Caption = 'Divisa del movimiento vinculado'; }
        field(10; "Original Amount"; Decimal)
        {
            Caption = 'Importe original vinculado';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(11; "Remaining Amount"; Decimal)
        {
            Caption = 'Saldo contable vinculado';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(12; "Review State"; Enum "BP Cost Close Review State") { Caption = 'Estado de revisión manual'; }
        field(13; "Supported Cost (LCY)"; Decimal)
        {
            Caption = 'Coste respaldado (DL)';
            AutoFormatType = 1;
        }
        field(14; "Evidence Date"; Date) { Caption = 'Fecha del justificante'; }
        field(15; "Evidence Reference"; Text[250]) { Caption = 'Referencia del justificante'; }
        field(16; "Review Note"; Text[250]) { Caption = 'Nota de revisión'; }
        field(17; "Employee Entry No."; Integer) { Caption = 'N.º mov. empleado de origen'; }
    }

    keys
    {
        key(PK; "Project Entry No.") { Clustered = true; }
    }
}
