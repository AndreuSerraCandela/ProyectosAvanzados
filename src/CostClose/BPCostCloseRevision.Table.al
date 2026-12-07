namespace MaybeCloud.BePremiere.CostClose;

table 50420 "BP Cost Close Revision"
{
    Access = Internal;
    Caption = 'Revisión congelada de liquidación de coste';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; }
        field(2; "Revision No."; Integer) { Caption = 'N.º de revisión'; }
        field(3; "Project No."; Code[20]) { Caption = 'N.º de proyecto'; }
        field(4; "Project Description"; Text[100]) { Caption = 'Descripción del proyecto'; }
        field(5; "Cut-off Date"; Date) { Caption = 'Fecha de corte'; }
        field(6; "Frozen At"; DateTime) { Caption = 'Fecha y hora de congelación'; }
        field(7; "Frozen By"; Text[132]) { Caption = 'Congelada por'; }
        field(8; "Company Name"; Text[100]) { Caption = 'Empresa'; }
        field(9; "Currency Code"; Code[10]) { Caption = 'Divisa local'; }
        field(10; "Posted Cost (LCY)"; Decimal) { Caption = 'Coste registrado (DL)'; }
        field(11; "Entry Count"; Integer) { Caption = 'N.º de movimientos'; }
        field(12; "Supported Cost (LCY)"; Decimal) { Caption = 'Coste acreditado (DL)'; }
        field(13; "Excess (LCY)"; Decimal) { Caption = 'Exceso (DL)'; }
        field(14; "Eligible Cost (LCY)"; Decimal) { Caption = 'Coste computable (DL)'; }
        field(15; "Pending Entry Count"; Integer) { Caption = 'Movimientos con evidencia pendiente'; }
        field(16; "Shooting Start Date"; Date) { Caption = 'Fecha de inicio del rodaje'; }
        field(17; "Shooting End Date"; Date) { Caption = 'Fecha de fin del rodaje'; }
        field(18; "Classification Request Date"; Date) { Caption = 'Fecha de solicitud de calificación'; }
        field(19; "Classification Date"; Date) { Caption = 'Fecha de calificación'; }
        field(20; "Nationality Date"; Date) { Caption = 'Fecha de nacionalidad'; }
        field(21; "Deadline Start Date"; Date) { Caption = 'Fecha base del plazo'; }
        field(22; "Deadline Formula"; DateFormula) { Caption = 'Fórmula de plazo'; }
        field(23; "Deadline Reference"; Text[250]) { Caption = 'Referencia del plazo'; }
        field(24; "Deadline Date"; Date) { Caption = 'Fecha calculada del plazo'; }
        field(25; "Extended Evidence"; Boolean) { Caption = 'Incluye metadatos de evidencia ampliados'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        TestField("Project Id");
        TestField("Revision No.");
        TestField("Cut-off Date");
        TestField("Frozen At");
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

    procedure CheckNotSealed(ProjectId: Guid; RevisionNo: Integer)
    begin
        if Get(ProjectId, RevisionNo) then
            Error(ImmutableErr);
    end;

    var
        ImmutableErr: Label 'No se puede cambiar una revisión congelada de liquidación.';
}
