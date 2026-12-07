namespace MaybeCloud.BePremiere.CostClose;

table 50425 "BP Cost Close Revision Rule"
{
    Access = Internal;
    Caption = 'Configuración de regla congelada';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Rule Code"; Code[20]) { Caption = 'Código de versión de regla'; }
        field(4; "Base Chapter Code"; Code[20]) { Caption = 'Cód. capítulo de base'; }
        field(5; "Base Item Code"; Code[20]) { Caption = 'Cód. partida de base'; }
        field(6; "Valid From"; Date) { Caption = 'Vigente desde'; }
        field(7; "Valid To"; Date) { Caption = 'Vigente hasta'; }
        field(8; Source; Text[100]) { Caption = 'Fuente'; }
        field(9; "Target Chapter Code"; Code[20]) { Caption = 'Cód. capítulo objetivo'; }
        field(10; "Target Item Code"; Code[20]) { Caption = 'Cód. partida objetivo'; }
        field(11; "Limit Percent"; Decimal) { Caption = 'Porcentaje de la base'; }
        field(12; Priority; Integer) { Caption = 'Prioridad'; }
        field(13; "Scope Description"; Text[50]) { Caption = 'Ámbito de la regla'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Rule Code", "Base Chapter Code", "Base Item Code") { Clustered = true; }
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
        ImmutableErr: Label 'No se pueden cambiar las reglas de una revisión congelada.';
}
