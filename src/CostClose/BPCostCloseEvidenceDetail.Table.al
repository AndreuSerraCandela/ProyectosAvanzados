namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Finance.GeneralLedger.Journal;
using Microsoft.Finance.ReceivablesPayables;

table 50412 "BP Cost Close Evidence Detail"
{
    Access = Internal;
    TableType = Temporary;
    Caption = 'Movimiento detallado contable al corte';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { Caption = 'N.º movimiento detallado'; }
        field(2; "Posting Date"; Date) { Caption = 'Fecha de registro'; }
        field(3; "Entry Type"; Enum "Detailed CV Ledger Entry Type") { Caption = 'Tipo de movimiento'; }
        field(4; "Document Type"; Enum "Gen. Journal Document Type") { Caption = 'Tipo de documento'; }
        field(5; "Document No."; Code[20]) { Caption = 'N.º documento'; }
        field(6; "Currency Code"; Code[10]) { Caption = 'Divisa'; }
        field(7; Amount; Decimal)
        {
            Caption = 'Importe contable';
            AutoFormatType = 1;
            AutoFormatExpression = Rec."Currency Code";
        }
        field(8; "Amount (LCY)"; Decimal)
        {
            Caption = 'Importe contable (DL)';
            AutoFormatType = 1;
        }
        field(9; "Applied Entry No."; Integer) { Caption = 'N.º mov. contrapartida de aplicación'; }
        field(10; "Reverses Detail Entry No."; Integer) { Caption = 'Desliquida el mov. detallado n.º'; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Chronological; "Posting Date", "Entry No.") { }
    }
}
