namespace MaybeCloud.BePremiere.CostClose;

table 50404 "BP Cost Close Balance"
{
    Access = Internal;
    TableType = Temporary;
    Caption = 'Saldo de compra para liquidación de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Vendor Entry No."; Integer)
        {
            Caption = 'N.º mov. proveedor';
        }
        field(2; "Project Entry No."; Integer)
        {
            Caption = 'N.º mov. proyecto sin vínculo';
        }
        field(3; "Document No."; Code[20])
        {
            Caption = 'N.º documento';
        }
        field(4; "Vendor No."; Code[20])
        {
            Caption = 'N.º proveedor';
        }
        field(5; "Posting Date"; Date)
        {
            Caption = 'Fecha registro';
        }
        field(6; "Currency Code"; Code[10])
        {
            Caption = 'Divisa del documento';
        }
        field(7; "Document Amount"; Decimal)
        {
            Caption = 'Importe original del documento';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(8; "Remaining Amount"; Decimal)
        {
            Caption = 'Saldo del documento al corte';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(9; "Posted Cost (LCY)"; Decimal)
        {
            Caption = 'Coste del proyecto (DL)';
            AutoFormatType = 1;
        }
        field(10; "Entry Count"; Integer)
        {
            Caption = 'N.º movs. proyecto';
        }
        field(11; Status; Enum "BP Cost Close Balance State")
        {
            Caption = 'Estado al corte';
        }
    }

    keys
    {
        key(PK; "Vendor Entry No.", "Project Entry No.")
        {
            Clustered = true;
        }
        key(ByStatus; Status, "Posting Date", "Document No.")
        {
        }
    }
}
