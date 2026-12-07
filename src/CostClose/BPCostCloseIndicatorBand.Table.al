namespace MaybeCloud.BePremiere.CostClose;

table 50440 "BP Cost Close Indicator Band"
{
    Access = Internal;
    Caption = 'Tramo declarado de deducción';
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
        field(3; "Line No."; Integer) { Caption = 'N.º de línea'; Editable = false; MinValue = 1; }
        field(4; "Upper Bound"; Decimal)
        {
            Caption = 'Límite acumulado (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(5; "Open End"; Boolean) { Caption = 'Sin límite superior'; }
        field(6; "Rate %"; Decimal)
        {
            Caption = 'Porcentaje del tramo';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            MaxValue = 100;
        }
        field(7; Declared; Boolean) { Caption = 'Límite y porcentaje declarados'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Input: Record "BP Cost Close Indicator Input";
    begin
        Input.Get("Project Id", "Revision No.");
        TestField("Line No.");
    end;

    trigger OnModify()
    begin
        if xRec.Declared and
           (("Upper Bound" <> xRec."Upper Bound") or ("Open End" <> xRec."Open End") or ("Rate %" <> xRec."Rate %"))
        then
            Declared := false;
    end;

    trigger OnRename()
    begin
        Error(NoRenameErr);
    end;

    var
        NoRenameErr: Label 'No se puede reasignar ni renumerar un tramo de deducción.';
}
