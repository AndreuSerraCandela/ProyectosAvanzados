namespace MaybeCloud.BePremiere.CostClose;

table 50422 "BP Cost Close Revision Total"
{
    Access = Internal;
    Caption = 'Partida congelada de liquidación de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Chapter Code"; Code[20]) { Caption = 'Cód. capítulo'; }
        field(4; "Item Code"; Code[20]) { Caption = 'Cód. partida'; }
        field(5; Description; Text[100]) { Caption = 'Descripción de partida'; }
        field(6; "Posted Cost (LCY)"; Decimal) { Caption = 'Coste registrado (DL)'; }
        field(7; "Entry Count"; Integer) { Caption = 'N.º de movimientos'; }
        field(8; "Supported Cost (LCY)"; Decimal) { Caption = 'Coste acreditado (DL)'; }
        field(9; "Excess (LCY)"; Decimal) { Caption = 'Exceso (DL)'; }
        field(10; "Eligible Cost (LCY)"; Decimal) { Caption = 'Coste computable (DL)'; }
        field(11; "Rule Trace"; Text[250]) { Caption = 'Resultado de la regla'; }
        field(12; "Pending Entry Count"; Integer) { Caption = 'Movimientos con evidencia pendiente'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Chapter Code", "Item Code") { Clustered = true; }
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
        ImmutableErr: Label 'No se pueden cambiar las partidas de una revisión congelada.';
}
