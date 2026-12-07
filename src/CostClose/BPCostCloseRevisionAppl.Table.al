namespace MaybeCloud.BePremiere.CostClose;

table 50424 "BP Cost Close Revision Appl."
{
    Access = Internal;
    Caption = 'Aplicación contable de proveedor congelada';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Vendor Entry No."; Integer) { Caption = 'N.º mov. proveedor'; }
        field(4; "Detailed Entry No."; Integer) { Caption = 'N.º mov. detallado de proveedor'; }
        field(5; "Application Date"; Date) { Caption = 'Fecha de aplicación'; }
        field(6; "Counterpart Entry No."; Integer) { Caption = 'N.º mov. de contrapartida'; }
        field(7; "Counterpart Document No."; Code[20]) { Caption = 'N.º documento de contrapartida'; }
        field(8; "Counterpart Kind"; Text[30]) { Caption = 'Tipo de contrapartida'; }
        field(9; "Payment Date"; Date) { Caption = 'Fecha de registro del pago vinculado'; }
        field(10; "Payment Method Code"; Code[10]) { Caption = 'Medio registrado en el pago vinculado'; }
        field(11; "Currency Code"; Code[10]) { Caption = 'Divisa de la aplicación'; }
        field(12; Amount; Decimal) { Caption = 'Importe contable de aplicación (signo original)'; }
        field(13; "Amount (LCY)"; Decimal) { Caption = 'Importe contable de aplicación (DL)'; }
        field(14; "Unapplied by Entry No."; Integer) { Caption = 'N.º mov. de desliquidación al corte'; }
        field(15; "Application Exception"; Text[250]) { Caption = 'Observación sobre la aplicación'; }
        field(16; "Application Kind"; Text[35]) { Caption = 'Tipo de movimiento de aplicación'; }
        field(17; "Reverses Entry No."; Integer) { Caption = 'N.º mov. original desliquidado'; }
        field(18; "Included in Balance"; Boolean) { Caption = 'Incluida en el cálculo del saldo'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Vendor Entry No.", "Detailed Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Revision: Record "BP Cost Close Revision";
    begin
        Revision.CheckNotSealed("Project Id", "Revision No.");
    end;

    trigger OnModify()
    begin
        Error(ImmutableErr);
    end;

    trigger OnDelete()
    begin
        Error(ImmutableErr);
    end;

    trigger OnRename()
    begin
        Error(ImmutableErr);
    end;

    var
        ImmutableErr: Label 'No se pueden cambiar las aplicaciones de una revisión congelada.';
}
