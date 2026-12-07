namespace MaybeCloud.BePremiere.CostClose;

table 50433 "BP Cost Close Revision Date"
{
    Access = Internal;
    Caption = 'Regla de fechas congelada';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Rule Code"; Code[20]) { Caption = 'Código de versión de regla'; }
        field(4; "Source Chapter Code"; Code[20]) { Caption = 'Cód. capítulo de origen'; }
        field(5; "Source Item Code"; Code[20]) { Caption = 'Cód. partida de origen'; }
        field(6; "Valid From"; Date) { Caption = 'Vigente desde'; }
        field(7; "Valid To"; Date) { Caption = 'Vigente hasta'; }
        field(8; Source; Text[250]) { Caption = 'Fuente'; }
        field(9; "Target Chapter Code"; Code[20]) { Caption = 'Cód. capítulo objetivo'; }
        field(10; "Target Item Code"; Code[20]) { Caption = 'Cód. partida objetivo'; }
        field(11; "From Anchor"; Text[50]) { Caption = 'Referencia de inicio'; }
        field(12; "From Offset"; DateFormula) { Caption = 'Fórmula de inicio'; }
        field(13; "To Anchor"; Text[50]) { Caption = 'Referencia de fin'; }
        field(14; "To Offset"; DateFormula) { Caption = 'Fórmula de fin'; }
        field(15; "Match Inside"; Boolean) { Caption = 'Aplicar dentro del intervalo'; }
        field(16; "Use Document Date"; Boolean) { Caption = 'Usar fecha del documento de compra'; }
        field(17; "Keep Item"; Boolean) { Caption = 'Mantener partida (excepción)'; }
        field(18; "Scope Description"; Text[50]) { Caption = 'Ámbito de la regla'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Rule Code") { Clustered = true; }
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
