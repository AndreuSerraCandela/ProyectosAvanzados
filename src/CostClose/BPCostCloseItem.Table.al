namespace MaybeCloud.BePremiere.CostClose;

table 50402 "BP Cost Close Item"
{
    Access = Internal;
    Caption = 'Partida de liquidación de coste';
    DataClassification = CustomerContent;
    LookupPageId = "BP Cost Close Items";
    DrillDownPageId = "BP Cost Close Items";

    fields
    {
        field(1; "Chapter Code"; Code[20])
        {
            Caption = 'Cód. capítulo';
            NotBlank = true;
        }
        field(2; "Item Code"; Code[20])
        {
            Caption = 'Cód. partida';
            NotBlank = true;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Descripción de la partida';
        }
    }

    keys
    {
        key(PK; "Chapter Code", "Item Code")
        {
            Clustered = true;
        }
        key(ByItemCode; "Item Code")
        {
        }
    }

    trigger OnInsert()
    begin
        TestField("Chapter Code");
        TestField("Item Code");
        TestField(Description);
    end;

    trigger OnModify()
    begin
        TestField(Description);
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    var
        RenameErr: Label 'No se pueden cambiar los códigos de una partida guardada. Crea la nueva partida y reasigna las tareas.';
}
