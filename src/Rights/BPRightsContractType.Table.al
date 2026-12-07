namespace MaybeCloud.BePremiere.Rights;

table 50464 "BP Rights Contract Type"
{
    Caption = 'Rights contract type', Comment = 'es-ES: Tipo de contrato de derechos';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; Code; Code[20])
        {
            Caption = 'Code', Comment = 'es-ES: Código';
            DataClassification = CustomerContent;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description', Comment = 'es-ES: Descripción';
            DataClassification = CustomerContent;
        }
        field(3; Blocked; Boolean)
        {
            Caption = 'Blocked', Comment = 'es-ES: Bloqueado';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        CheckDefinition();
    end;

    trigger OnModify()
    begin
        CheckDefinition();
    end;

    trigger OnDelete()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    local procedure CheckDefinition()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        TestField(Code);
        if Description.Trim() = '' then
            Error(DescriptionErr);
    end;

    var
        DescriptionErr: Label 'Enter a description for the contract type.', Comment = 'es-ES: Indica la descripción del tipo de contrato.';
        RenameErr: Label 'The contract type code cannot be changed.', Comment = 'es-ES: No se puede cambiar el código del tipo de contrato.';
}
