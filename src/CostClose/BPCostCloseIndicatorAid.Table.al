namespace MaybeCloud.BePremiere.CostClose;

table 50439 "BP Cost Close Indicator Aid"
{
    Access = Internal;
    Caption = 'Ayuda declarada para indicadores de liquidación';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; Editable = false; }
        field(2; "Revision No."; Integer)
        {
            Caption = 'N.º de revisión';
            Editable = false;
            TableRelation = "BP Cost Close Indicator Input"."Revision No." where("Project Id" = field("Project Id"));
        }
        field(3; Code; Code[20]) { Caption = 'Código de ayuda'; NotBlank = true; }
        field(4; Description; Text[100]) { Caption = 'Descripción'; }
        field(5; Amount; Decimal)
        {
            Caption = 'Importe declarado (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(6; Reference; Text[250]) { Caption = 'Referencia de la ayuda'; }
        field(7; "For Producer"; Boolean) { Caption = 'Resta de la inversión'; }
        field(8; "For Deduction"; Boolean) { Caption = 'Resta de la base de deducción'; }
        field(9; "For Intensity"; Boolean) { Caption = 'Consume margen de intensidad'; }
        field(10; Declared; Boolean) { Caption = 'Importe e imputación declarados'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Input: Record "BP Cost Close Indicator Input";
    begin
        Input.Get("Project Id", "Revision No.");
        TestField(Code);
    end;

    trigger OnModify()
    begin
        if xRec.Declared and
           ((Description <> xRec.Description) or (Amount <> xRec.Amount) or (Reference <> xRec.Reference) or
            ("For Producer" <> xRec."For Producer") or ("For Deduction" <> xRec."For Deduction") or
            ("For Intensity" <> xRec."For Intensity"))
        then
            Declared := false;
    end;

    trigger OnRename()
    begin
        Error(NoRenameErr);
    end;

    var
        NoRenameErr: Label 'No se puede renombrar ni mover esta ayuda. Si el código era incorrecto, elimina la línea y vuelve a declararla.';
}
