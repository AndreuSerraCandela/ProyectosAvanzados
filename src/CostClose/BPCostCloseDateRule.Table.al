namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

table 50430 "BP Cost Close Date Rule"
{
    Access = Internal;
    Caption = 'Regla de clasificación por fechas';
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[20]) { Caption = 'Código de versión'; NotBlank = true; }
        field(2; "Valid From"; Date) { Caption = 'Vigente desde'; }
        field(3; "Valid To"; Date) { Caption = 'Vigente hasta'; }
        field(4; Source; Text[250]) { Caption = 'Fuente'; }
        field(5; "Source Chapter"; Code[20])
        {
            Caption = 'Capítulo de origen';
            TableRelation = "BP Cost Close Item"."Chapter Code";
        }
        field(6; "Source Item"; Code[20])
        {
            Caption = 'Partida de origen';
            TableRelation = "BP Cost Close Item"."Item Code" where("Chapter Code" = field("Source Chapter"));
        }
        field(7; "Target Chapter"; Code[20])
        {
            Caption = 'Capítulo de destino';
            TableRelation = "BP Cost Close Item"."Chapter Code";
        }
        field(8; "Target Item"; Code[20])
        {
            Caption = 'Partida de destino';
            TableRelation = "BP Cost Close Item"."Item Code" where("Chapter Code" = field("Target Chapter"));
        }
        field(9; "From Anchor"; Enum "BP Cost Close Date Anchor") { Caption = 'Inicio del intervalo'; }
        field(10; "From Offset"; DateFormula) { Caption = 'Fórmula de inicio'; }
        field(11; "To Anchor"; Enum "BP Cost Close Date Anchor") { Caption = 'Fin del intervalo'; }
        field(12; "To Offset"; DateFormula) { Caption = 'Fórmula de fin'; }
        field(13; "Match Inside"; Boolean) { Caption = 'Aplicar dentro del intervalo'; }
        field(14; "Use Document Date"; Boolean) { Caption = 'Usar fecha del documento de compra'; }
        field(15; "Keep Item"; Boolean) { Caption = 'Mantener partida (excepción)'; }
        field(16; Active; Boolean) { Caption = 'Activa'; }
        field(17; "Scope Project Id"; Guid)
        {
            Caption = 'Id. del proyecto del ámbito';
            DataClassification = SystemMetadata;
            TableRelation = Job.SystemId;
        }
        field(18; "Scope Project No."; Code[20])
        {
            Caption = 'N.º de proyecto del ámbito';
            FieldClass = FlowField;
            CalcFormula = lookup(Job."No." where(SystemId = field("Scope Project Id")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
        key(Selection; "Source Chapter", "Source Item", Active, "Valid From") { }
    }

    trigger OnInsert()
    begin
        TestField(Code);
        if Active then
            CheckRule();
    end;

    trigger OnModify()
    begin
        if xRec.Active and ("Scope Project Id" <> xRec."Scope Project Id") then
            Error(ActiveScopeChangeErr);
        if Active then
            CheckRule();
    end;

    trigger OnDelete()
    begin
        TestField(Active, false);
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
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

    local procedure CheckRule()
    var
        Item: Record "BP Cost Close Item";
        Other: Record "BP Cost Close Date Rule";
        Project: Record Job;
    begin
        TestField("Valid From");
        TestField("Source Chapter");
        if DelChr(Source, '<>', ' ') = '' then
            Error(MissingSourceErr);
        if ("Valid To" <> 0D) and ("Valid To" < "Valid From") then
            Error(BadValidityErr);
        if not IsNullGuid("Scope Project Id") then
            if not Project.GetBySystemId("Scope Project Id") then
                Error(ScopeProjectMissingErr);
        Item.SetRange("Chapter Code", "Source Chapter");
        if "Source Item" <> '' then
            Item.SetRange("Item Code", "Source Item");
        if Item.IsEmpty() then
            Error(MissingItemErr, "Source Chapter", "Source Item");

        if not "Keep Item" then begin
            TestField("Target Chapter");
            TestField("Target Item");
            Item.Get("Target Chapter", "Target Item");
            if ("From Anchor" = "From Anchor"::None) and ("To Anchor" = "To Anchor"::None) then
                Error(MissingAnchorErr);
            if (("From Anchor" = "From Anchor"::None) and (Format("From Offset") <> '')) or
               (("To Anchor" = "To Anchor"::None) and (Format("To Offset") <> ''))
            then
                Error(OffsetWithoutAnchorErr);
        end;

        Other.LockTable();
        Other.SetRange("Source Chapter", "Source Chapter");
        Other.SetRange("Source Item", "Source Item");
        Other.SetRange("Scope Project Id", "Scope Project Id");
        Other.SetRange(Active, true);
        Other.SetFilter(Code, '<>%1', Code);
        if "Valid To" <> 0D then
            Other.SetRange("Valid From", 0D, "Valid To");
        Other.SetFilter("Valid To", '%1|>=%2', 0D, "Valid From");
        if Other.FindFirst() then
            Error(OverlapErr, Other.Code);
    end;

    var
        RenameErr: Label 'El código de versión no se puede cambiar. Crea una regla nueva.';
        MissingSourceErr: Label 'Indica la fuente de la regla.';
        BadValidityErr: Label 'La vigencia final no puede ser anterior a la inicial.';
        MissingItemErr: Label 'No existe la combinación de origen %1 / %2 en el catálogo.', Comment = '%1 = capítulo, %2 = partida, puede estar vacía';
        MissingAnchorErr: Label 'Selecciona al menos una fecha de referencia para el intervalo.';
        OffsetWithoutAnchorErr: Label 'Una fórmula de fecha requiere su correspondiente fecha de referencia.';
        OverlapErr: Label 'La regla activa %1 del mismo ámbito ya cubre ese origen durante parte de la vigencia.', Comment = '%1 = código de la otra regla';
        ScopeProjectMissingErr: Label 'El proyecto del ámbito ya no existe. Selecciona un proyecto válido.';
        ActiveScopeChangeErr: Label 'Desactiva y guarda la regla antes de modificar su ámbito.';
}
