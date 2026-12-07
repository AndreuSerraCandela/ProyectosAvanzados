namespace MaybeCloud.BePremiere.Rights;

table 50463 "BP Rights Scope"
{
    Caption = 'Rights scope', Comment = 'es-ES: Ámbito de derechos';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; Kind; Enum "BP Rights Scope Kind")
        {
            Caption = 'Kind', Comment = 'es-ES: Tipo de ámbito';
            DataClassification = CustomerContent;
        }
        field(2; Code; Code[20])
        {
            Caption = 'Code', Comment = 'es-ES: Código';
            DataClassification = CustomerContent;
        }
        field(3; Description; Text[100])
        {
            Caption = 'Description', Comment = 'es-ES: Descripción';
            DataClassification = CustomerContent;
        }
        field(4; "Parent Code"; Code[20])
        {
            Caption = 'Parent code', Comment = 'es-ES: Código superior';
            DataClassification = CustomerContent;
            TableRelation = "BP Rights Scope".Code where(Kind = field(Kind), "Is Country" = const(false));
        }
        field(5; "Is Country"; Boolean)
        {
            Caption = 'Country (ISO alpha-2)', Comment = 'es-ES: País (ISO alfa-2)';
            DataClassification = CustomerContent;
        }
        field(6; Blocked; Boolean)
        {
            Caption = 'Blocked', Comment = 'es-ES: Bloqueado';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; Kind, Code) { Clustered = true; }
        key(Parent; Kind, "Parent Code", Code) { }
    }

    trigger OnInsert()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        LockTable();
        CheckDefinition();
    end;

    trigger OnModify()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        LockTable();
        CheckDefinition();
        if "Is Country" and not xRec."Is Country" then
            CheckNoChildren();
    end;

    trigger OnDelete()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        LockTable();
        CheckNoChildren();
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    internal procedure CheckDefinition()
    var
        Ancestor: Record "BP Rights Scope";
        Visited: List of [Code[20]];
        NextCode: Code[20];
    begin
        TestField(Code);
        if Description.Trim() = '' then
            Error(DescriptionErr);
        if "Is Country" then begin
            TestField(Kind, Kind::Territory);
            if (StrLen(Code) <> 2) or (DelChr(Code, '=', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') <> '') then
                Error(CountryErr);
        end;

        Visited.Add(Code);
        NextCode := "Parent Code";
        Ancestor.ReadIsolation := IsolationLevel::UpdLock;
        Ancestor.SetLoadFields("Parent Code", "Is Country");
        while NextCode <> '' do begin
            if Visited.Contains(NextCode) then
                Error(CycleErr, NextCode);
            if not Ancestor.Get(Kind, NextCode) then
                Error(ParentErr, NextCode);
            if Ancestor."Is Country" then
                Error(CountryParentErr, NextCode);
            Visited.Add(NextCode);
            NextCode := Ancestor."Parent Code";
        end;
    end;

    local procedure CheckNoChildren()
    var
        Child: Record "BP Rights Scope";
    begin
        Child.ReadIsolation := IsolationLevel::UpdLock;
        Child.SetRange(Kind, Kind);
        Child.SetRange("Parent Code", Code);
        if not Child.IsEmpty() then
            Error(ChildrenErr, Code);
    end;

    var
        DescriptionErr: Label 'Enter a description for the scope.', Comment = 'es-ES: Indica la descripción del ámbito.';
        CountryErr: Label 'Use the two-letter ISO 3166-1 code for a country.', Comment = 'es-ES: Usa el código de dos letras ISO 3166-1 del país.';
        CycleErr: Label 'The hierarchy would repeat code %1.', Comment = 'es-ES: La jerarquía repetiría el código %1.';
        ParentErr: Label 'Parent %1 does not exist in this catalog.', Comment = 'es-ES: El código superior %1 no existe en este catálogo.';
        CountryParentErr: Label 'Country %1 cannot have children.', Comment = 'es-ES: El país %1 no puede tener elementos subordinados.';
        ChildrenErr: Label 'Move or remove the children of %1 first.', Comment = 'es-ES: Traslada o elimina primero los elementos subordinados de %1.';
        RenameErr: Label 'The scope code cannot be changed.', Comment = 'es-ES: No se puede cambiar el código del ámbito.';
}
