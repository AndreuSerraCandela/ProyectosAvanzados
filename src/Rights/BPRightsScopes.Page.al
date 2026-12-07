namespace MaybeCloud.BePremiere.Rights;

page 50463 "BP Rights Scopes"
{
    Caption = 'Rights scopes', Comment = 'es-ES: Ámbitos de derechos';
    PageType = List;
    SourceTable = "BP Rights Scope";
    ApplicationArea = Jobs;
    UsageCategory = None;
    DelayedInsert = true;
    PopulateAllFields = true;

    layout
    {
        area(Content)
        {
            repeater(Scopes)
            {
                field(Code; Rec.Code)
                {
                    ToolTip = 'Specifies the unique code within this catalog.', Comment = 'es-ES: Indica el código único dentro de este catálogo.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the name of the medium or territory.', Comment = 'es-ES: Indica el nombre del medio o territorio.';
                }
                field("Parent Code"; Rec."Parent Code")
                {
                    ToolTip = 'Specifies the parent in this catalog.', Comment = 'es-ES: Indica el elemento superior en este catálogo.';

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Parent: Record "BP Rights Scope";
                        Catalog: Page "BP Rights Scopes";
                    begin
                        Parent.SetRange("Is Country", false);
                        if Rec.Code <> '' then
                            Parent.SetFilter(Code, '<>%1', Rec.Code);
                        Catalog.SetKind(ScopeKind);
                        Catalog.SetTableView(Parent);
                        Catalog.LookupMode(true);
                        if Catalog.RunModal() <> Action::LookupOK then
                            exit(false);
                        Catalog.GetRecord(Parent);
                        Rec.Validate("Parent Code", Parent.Code);
                        exit(true);
                    end;
                }
                field("Is Country"; Rec."Is Country")
                {
                    Visible = IsTerritory;
                    ToolTip = 'Specifies whether the code represents an ISO 3166-1 alpha-2 country.', Comment = 'es-ES: Indica si el código identifica un país mediante ISO 3166-1 alfa-2.';
                }
                field(Blocked; Rec.Blocked)
                {
                    ToolTip = 'Specifies whether the entry should be excluded from use in new rights records.', Comment = 'es-ES: Indica si se debe evitar usar la entrada en nuevos registros de derechos.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        if not KindSet then
            Error(SelectCatalogErr);
        IsTerritory := ScopeKind = ScopeKind::Territory;
        Rec.FilterGroup(2);
        Rec.SetRange(Kind, ScopeKind);
        Rec.FilterGroup(0);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Kind := ScopeKind;
    end;

    internal procedure SetKind(NewScopeKind: Enum "BP Rights Scope Kind")
    begin
        ScopeKind := NewScopeKind;
        KindSet := true;
    end;

    var
        ScopeKind: Enum "BP Rights Scope Kind";
        KindSet: Boolean;
        IsTerritory: Boolean;
        SelectCatalogErr: Label 'Open the media or territory catalog from Rights setup.', Comment = 'es-ES: Abre el catálogo de medios o territorios desde Configuración de Derechos.';
}
