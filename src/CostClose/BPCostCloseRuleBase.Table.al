namespace MaybeCloud.BePremiere.CostClose;

table 50416 "BP Cost Close Rule Base"
{
    Access = Internal;
    Caption = 'Selección de la base del límite';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Rule Code"; Code[20])
        {
            Caption = 'Código de versión';
            NotBlank = true;
            TableRelation = "BP Cost Close Rule".Code;
        }
        field(2; "Base Chapter Code"; Code[20])
        {
            Caption = 'Cód. capítulo de base';
            NotBlank = true;
            TableRelation = "BP Cost Close Item"."Chapter Code";
        }
        field(3; "Base Item Code"; Code[20])
        {
            Caption = 'Cód. partida de base';
            TableRelation = "BP Cost Close Item"."Item Code" where("Chapter Code" = field("Base Chapter Code"));
        }
    }

    keys
    {
        key(PK; "Rule Code", "Base Chapter Code", "Base Item Code")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        Rule: Record "BP Cost Close Rule";
        OtherBase: Record "BP Cost Close Rule Base";
    begin
        GetDraftRule(Rule);
        Rule.CheckBaseSelection("Base Chapter Code", "Base Item Code");

        OtherBase.SetRange("Rule Code", "Rule Code");
        OtherBase.SetRange("Base Chapter Code", "Base Chapter Code");
        if OtherBase.FindSet() then
            repeat
                if Rule.SelectionsOverlap("Base Chapter Code", "Base Item Code", OtherBase."Base Chapter Code", OtherBase."Base Item Code") then
                    Error(BaseOverlapErr);
            until OtherBase.Next() = 0;
    end;

    trigger OnDelete()
    var
        Rule: Record "BP Cost Close Rule";
    begin
        GetDraftRule(Rule);
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    local procedure GetDraftRule(var Rule: Record "BP Cost Close Rule")
    begin
        Rule.LockTable();
        Rule.Get("Rule Code");
        Rule.TestField(Active, false);
    end;

    var
        BaseOverlapErr: Label 'La selección ya está incluida en la base. No se puede incluir un capítulo completo y también una de sus partidas.';
        RenameErr: Label 'Para cambiar un capítulo o una partida de la base, elimina la línea y crea otra en el borrador.';
}
