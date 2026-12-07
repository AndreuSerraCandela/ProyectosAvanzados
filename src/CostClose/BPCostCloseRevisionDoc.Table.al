namespace MaybeCloud.BePremiere.CostClose;

table 50423 "BP Cost Close Revision Doc."
{
    Access = Internal;
    Caption = 'Documento de compra congelado';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Vendor Entry No."; Integer) { Caption = 'N.º mov. proveedor'; }
        field(4; "Document No."; Code[20]) { Caption = 'N.º documento registrado'; }
        field(5; "External Document No."; Code[35]) { Caption = 'N.º documento externo'; }
        field(6; "Posting Date"; Date) { Caption = 'Fecha de registro'; }
        field(7; "Document Date"; Date) { Caption = 'Fecha de documento'; }
        field(8; "Vendor No."; Code[20]) { Caption = 'N.º proveedor de registro'; }
        field(9; "Fiscal Vendor No."; Code[20]) { Caption = 'N.º proveedor del documento'; }
        field(10; "Vendor Name"; Text[100]) { Caption = 'Proveedor del documento'; }
        field(11; "VAT Registration No."; Text[20]) { Caption = 'NIF del documento'; }
        field(12; "Currency Code"; Code[10]) { Caption = 'Divisa del documento'; }
        field(13; "Document Amount"; Decimal) { Caption = 'Importe del documento completo'; }
        field(14; "Remaining Amount"; Decimal) { Caption = 'Saldo contable al corte'; }
        field(15; "Document Kind"; Text[30]) { Caption = 'Tipo de documento'; }
        field(16; "Identity Exception"; Text[250]) { Caption = 'Observación sobre identificación'; }
        field(17; "Initial Entry Found"; Boolean) { Caption = 'Se encontró el registro inicial al corte'; }
        field(18; "Accounting Exception"; Text[250]) { Caption = 'Observación sobre el saldo contable'; }
        field(50446; "Posted Header SystemId"; Guid) { Caption = 'Id. de la cabecera de compra registrada'; }
        field(50447; "Fiscal Country/Region Code"; Code[10]) { Caption = 'País/región del proveedor del documento'; }
        field(50448; "Posted Document URL"; Text[1024]) { Caption = 'Enlace de Business Central al documento registrado'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Vendor Entry No.") { Clustered = true; }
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
        ImmutableErr: Label 'No se pueden cambiar los documentos de una revisión congelada.';
}
