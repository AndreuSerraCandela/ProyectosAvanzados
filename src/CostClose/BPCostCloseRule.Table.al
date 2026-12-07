namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

table 50415 "BP Cost Close Rule"
{
    Access = Internal;
    Caption = 'Regla de límite de liquidación';
    DataClassification = CustomerContent;
    LookupPageId = "BP Cost Close Rules";

    fields
    {
        field(1; Code; Code[20])
        {
            Caption = 'Código de versión';
            NotBlank = true;
        }
        field(2; "Valid From"; Date)
        {
            Caption = 'Vigente desde';
        }
        field(3; "Valid To"; Date)
        {
            Caption = 'Vigente hasta';
        }
        field(4; Source; Text[100])
        {
            Caption = 'Fuente';
        }
        field(5; "Target Chapter Code"; Code[20])
        {
            Caption = 'Cód. capítulo objetivo';
            TableRelation = "BP Cost Close Item"."Chapter Code";
        }
        field(6; "Target Item Code"; Code[20])
        {
            Caption = 'Cód. partida objetivo';
            TableRelation = "BP Cost Close Item"."Item Code" where("Chapter Code" = field("Target Chapter Code"));
        }
        field(7; "Limit Percent"; Decimal)
        {
            Caption = 'Porcentaje de la base';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
        }
        field(8; Priority; Integer)
        {
            Caption = 'Prioridad';
            InitValue = 100;
            MinValue = 1;
        }
        field(9; Active; Boolean)
        {
            Caption = 'Activa';
        }
        field(10; "Scope Project Id"; Guid)
        {
            Caption = 'Id. del proyecto del ámbito';
            DataClassification = SystemMetadata;
            TableRelation = Job.SystemId;
        }
        field(11; "Scope Project No."; Code[20])
        {
            Caption = 'N.º de proyecto del ámbito';
            FieldClass = FlowField;
            CalcFormula = lookup(Job."No." where(SystemId = field("Scope Project Id")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
        key(Evaluation; Active, Priority, Code)
        {
        }
    }

    trigger OnInsert()
    begin
        TestField(Code);
        if Active then
            CheckActivation();
    end;

    trigger OnModify()
    begin
        if xRec.Active and ("Scope Project Id" <> xRec."Scope Project Id") then
            Error(ActiveScopeChangeErr);
        if not Active then
            exit;

        if xRec.Active then begin
            TestField("Valid From", xRec."Valid From");
            TestField(Source, xRec.Source);
            TestField("Target Chapter Code", xRec."Target Chapter Code");
            TestField("Target Item Code", xRec."Target Item Code");
            TestField("Limit Percent", xRec."Limit Percent");
            TestField(Priority, xRec.Priority);
        end;
        CheckActivation();
    end;

    trigger OnDelete()
    var
        RuleBase: Record "BP Cost Close Rule Base";
    begin
        LockTable();
        TestField(Active, false);
        RuleBase.SetRange("Rule Code", Code);
        RuleBase.DeleteAll();
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    internal procedure CheckSelection(ChapterCode: Code[20]; ItemCode: Code[20])
    var
        Item: Record "BP Cost Close Item";
    begin
        if ChapterCode = '' then
            Error(ChapterRequiredErr);
        Item.SetRange("Chapter Code", ChapterCode);
        if ItemCode <> '' then
            Item.SetRange("Item Code", ItemCode);
        if Item.IsEmpty() then
            Error(SelectionNotFoundErr, ChapterCode, ItemCode);
    end;

    internal procedure SelectionsOverlap(ChapterCode: Code[20]; ItemCode: Code[20]; OtherChapterCode: Code[20]; OtherItemCode: Code[20]): Boolean
    begin
        exit((ChapterCode = OtherChapterCode) and ((ItemCode = '') or (OtherItemCode = '') or (ItemCode = OtherItemCode)));
    end;

    internal procedure CheckBaseSelection(ChapterCode: Code[20]; ItemCode: Code[20])
    begin
        CheckSelection(ChapterCode, ItemCode);
        if SelectionsOverlap("Target Chapter Code", "Target Item Code", ChapterCode, ItemCode) then
            Error(BaseIntersectsTargetErr);
    end;

    internal procedure SetScopeProjectNo(ProjectNo: Code[20])
    var
        Project: Record Job;
    begin
        if ProjectNo = '' then begin
            Clear("Scope Project Id");
            exit;
        end;

        Project.Get(ProjectNo);
        "Scope Project Id" := Project.SystemId;
    end;

    local procedure CheckActivation()
    var
        OtherRule: Record "BP Cost Close Rule";
        RuleBase: Record "BP Cost Close Rule Base";
        Project: Record Job;
        CompanyScopeId: Guid;
    begin
        TestField("Valid From");
        TestField(Source);
        if DelChr(Source, '<>', ' ') = '' then
            Error(SourceRequiredErr);
        if ("Valid To" <> 0D) and ("Valid To" < "Valid From") then
            Error(InvalidDatesErr);
        if ("Limit Percent" < 0) or (Priority < 1) then
            Error(InvalidLimitErr);

        if not IsNullGuid("Scope Project Id") then
            if not Project.GetBySystemId("Scope Project Id") then
                Error(ScopeProjectMissingErr);
        CheckSelection("Target Chapter Code", "Target Item Code");
        OtherRule.LockTable();
        OtherRule.SetRange(Active, true);
        OtherRule.SetRange("Target Chapter Code", "Target Chapter Code");
        if not IsNullGuid("Scope Project Id") then
            OtherRule.SetFilter("Scope Project Id", '%1|%2', CompanyScopeId, "Scope Project Id");
        if "Valid To" <> 0D then
            OtherRule.SetRange("Valid From", 0D, "Valid To");
        OtherRule.SetFilter("Valid To", '%1|>=%2', 0D, "Valid From");
        if OtherRule.FindSet() then
            repeat
                if (OtherRule.Code <> Code) and
                   SelectionsOverlap("Target Chapter Code", "Target Item Code", OtherRule."Target Chapter Code", OtherRule."Target Item Code")
                then begin
                    if OtherRule."Scope Project Id" = "Scope Project Id" then
                        Error(RuleOverlapErr, OtherRule.Code);
                    // Replacing a whole target is safe; splitting a chapter-wide net cap is not.
                    if OtherRule."Target Item Code" <> "Target Item Code" then
                        Error(CrossScopeOverlapErr, OtherRule.Code);
                end;
            until OtherRule.Next() = 0;

        RuleBase.SetRange("Rule Code", Code);
        if not RuleBase.FindSet() then
            Error(BaseRequiredErr);
        repeat
            CheckBaseSelection(RuleBase."Base Chapter Code", RuleBase."Base Item Code");
        until RuleBase.Next() = 0;
    end;

    var
        RenameErr: Label 'El código de versión no se puede cambiar. Crea una regla con un código nuevo.';
        ChapterRequiredErr: Label 'Selecciona un capítulo del catálogo de partidas.';
        SelectionNotFoundErr: Label 'No existe la selección de capítulo %1 y partida %2 en el catálogo.', Comment = '%1 = código de capítulo, %2 = código de partida (puede estar vacío)';
        BaseIntersectsTargetErr: Label 'La base no puede incluir el capítulo o la partida que se quiere limitar.';
        SourceRequiredErr: Label 'Indica la fuente que justifica el límite.';
        InvalidDatesErr: Label 'La fecha final no puede ser anterior a la fecha inicial.';
        InvalidLimitErr: Label 'El porcentaje debe ser igual o mayor que cero y la prioridad debe ser mayor que cero.';
        RuleOverlapErr: Label 'El objetivo y la vigencia se solapan con la regla activa %1 del mismo ámbito.', Comment = '%1 = código de la otra regla';
        CrossScopeOverlapErr: Label 'El límite se solapa parcialmente con la regla activa %1 de otro ámbito. Para sustituir un límite de empresa, la regla de proyecto debe tener exactamente el mismo capítulo y partida objetivo.', Comment = '%1 = código de la otra regla';
        ScopeProjectMissingErr: Label 'El proyecto del ámbito ya no existe. Selecciona un proyecto válido.';
        ActiveScopeChangeErr: Label 'Desactiva y guarda la regla antes de modificar su ámbito.';
        BaseRequiredErr: Label 'Añade al menos un capítulo o una partida a la base antes de activar la regla.';
}
