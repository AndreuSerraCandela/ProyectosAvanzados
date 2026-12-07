namespace MaybeCloud.BePremiere.CostClose;

table 50421 "BP Cost Close Revision Line"
{
    Access = Internal;
    Caption = 'Movimiento congelado de liquidación de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Project Entry No."; Integer) { Caption = 'N.º mov. proyecto'; }
        field(4; "Job Task No."; Code[20]) { Caption = 'N.º tarea de proyecto'; }
        field(5; "Chapter Code"; Code[20]) { Caption = 'Cód. capítulo'; }
        field(6; "Item Code"; Code[20]) { Caption = 'Cód. partida'; }
        field(7; "Document No."; Code[20]) { Caption = 'N.º documento'; }
        field(8; "Document Line No."; Integer) { Caption = 'N.º línea de documento'; }
        field(9; "Posting Date"; Date) { Caption = 'Fecha de registro'; }
        field(10; Description; Text[100]) { Caption = 'Descripción'; }
        field(11; "Posted Cost (LCY)"; Decimal) { Caption = 'Coste registrado (DL)'; }
        field(12; "Supported Cost (LCY)"; Decimal) { Caption = 'Coste acreditado al corte (DL)'; }
        field(13; "Review Exists"; Boolean) { Caption = 'Existe revisión manual'; }
        field(14; "Reviewed Cost (LCY)"; Decimal) { Caption = 'Coste declarado en revisión manual (DL)'; }
        field(15; "Evidence Date"; Date) { Caption = 'Fecha del justificante'; }
        field(16; "Evidence Reference"; Text[250]) { Caption = 'Referencia del justificante'; }
        field(17; "Review Note"; Text[250]) { Caption = 'Nota de revisión'; }
        field(18; Excluded; Boolean) { Caption = 'Excluido en revisión manual'; }
        field(19; "Vendor Entry No."; Integer) { Caption = 'N.º mov. proveedor vinculado'; }
        field(20; "Evidence Exception"; Text[250]) { Caption = 'Observación sobre evidencia'; }
        field(21; "Review Applies"; Boolean) { Caption = 'Revisión aplicable al corte'; }
        field(22; "Source Cost (LCY)"; Decimal) { Caption = 'Coste de origen sin redondear (DL)'; }
        field(23; "Accepted Cost (LCY)"; Decimal) { Caption = 'Coste acreditado aplicado, sin redondear (DL)'; }
        field(24; "Item Description"; Text[100]) { Caption = 'Descripción de partida'; }
        field(25; "Evidence Accepted"; Boolean) { Caption = 'Justificante incluido en el cálculo'; }
        field(26; "Date Rule Trace"; Text[250]) { Caption = 'Reclasificación por fechas'; }
        field(27; "Related Vendor"; Boolean) { Caption = 'Proveedor vinculado marcado para revisión'; }
        field(28; "Related Vendor Reason"; Text[250]) { Caption = 'Motivo o referencia de la vinculación'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Project Entry No.") { Clustered = true; }
        key(ByItem; "Project Id", "Revision No.", "Chapter Code", "Item Code", "Project Entry No.") { }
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
        ImmutableErr: Label 'No se pueden cambiar los movimientos de una revisión congelada.';
}
