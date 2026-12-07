namespace MaybeCloud.BePremiere.Rights;

page 50460 "BP Rights Setup"
{
    Caption = 'BePremiere Rights setup', Comment = 'es-ES: Configuración de Derechos de BePremiere';
    PageType = Card;
    SourceTable = "BP Rights Setup";
    SourceTableView = where("Primary Key" = const(''));
    ApplicationArea = Jobs;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;
    AccessByPermission = tabledata "BP Rights Setup" = M;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'es-ES: General';

                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Specifies whether Rights is enabled in this company.', Comment = 'es-ES: Indica si Derechos está disponible en esta empresa.';
                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Media)
            {
                Caption = 'Media', Comment = 'es-ES: Medios';
                ToolTip = 'Manage media and their hierarchy.', Comment = 'es-ES: Gestiona los medios y su jerarquía.';
                Image = Hierarchy;
                Visible = Rec.Enabled;
                trigger OnAction()
                var
                    Scope: Page "BP Rights Scopes";
                begin
                    Scope.SetKind("BP Rights Scope Kind"::Medium);
                    Scope.Run();
                end;
            }
            action(Territories)
            {
                Caption = 'Territories', Comment = 'es-ES: Territorios';
                ToolTip = 'Manage geographic territories and country codes.', Comment = 'es-ES: Gestiona los territorios geográficos y los códigos de país.';
                Image = Hierarchy;
                Visible = Rec.Enabled;
                trigger OnAction()
                var
                    Scope: Page "BP Rights Scopes";
                begin
                    Scope.SetKind("BP Rights Scope Kind"::Territory);
                    Scope.Run();
                end;
            }
            action(ContractTypes)
            {
                Caption = 'Contract types', Comment = 'es-ES: Tipos de contrato';
                ToolTip = 'Manage the available contract types.', Comment = 'es-ES: Gestiona los tipos de contrato disponibles.';
                Image = List;
                Visible = Rec.Enabled;
                RunObject = page "BP Rights Contract Types";
            }
        }
    }

    trigger OnOpenPage()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.EnsureSetup();
        Rec.Get();
    end;
}
