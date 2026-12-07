namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;

page 50401 "BP Cost Close Case"
{
    Caption = 'Expediente de liquidación de coste de BePremiere';
    PageType = Card;
    SourceTable = "BP Cost Close Case";
    DataCaptionExpression = Rec."Project No.";
    ApplicationArea = Jobs;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Project No."; Rec."Project No.")
                {
                    ToolTip = 'Indica el proyecto vinculado al expediente de liquidación de coste.';
                }
                field("Project Description"; Rec."Project Description")
                {
                    ToolTip = 'Indica la descripción del proyecto vinculado.';
                }
                field("Cut-off Date"; Rec."Cut-off Date")
                {
                    ToolTip = 'Indica la última fecha de registro incluida en la conciliación de coste. El importe se calcula sobre los movimientos actuales.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
            }
            group(Reconciliation)
            {
                Caption = 'Conciliación con el origen';

                field(PostedCost; PostedCost)
                {
                    Caption = 'Coste registrado (DL)';
                    ToolTip = 'Indica la suma con signo, en moneda local, de los movimientos de uso del proyecto hasta la fecha de corte. No indica el coste acreditado ni el pagado.';
                    AutoFormatType = 1;
                    Editable = false;
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        ShowSourceEntries();
                    end;
                }
                field(SourceEntryCount; SourceEntryCount)
                {
                    Caption = 'N.º de movimientos de origen';
                    ToolTip = 'Indica cuántos movimientos de uso del proyecto se incluyen en la conciliación.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SourceEntries)
            {
                Caption = 'Movimientos de origen';
                Image = LedgerEntries;
                ToolTip = 'Abre los movimientos de uso del proyecto incluidos en la conciliación.';

                trigger OnAction()
                begin
                    ShowSourceEntries();
                end;
            }
            action(CostSummary)
            {
                Caption = 'Coste por capítulo y partida';
                Image = AnalysisView;
                ToolTip = 'Abre el resumen de costes y los importes sin equivalencia.';

                trigger OnAction()
                var
                    Summary: Page "BP Cost Close Summary";
                begin
                    CurrPage.SaveRecord();
                    Summary.SetCase(Rec."Project Id");
                    Summary.Run();
                end;
            }
            action(PurchaseBalances)
            {
                Caption = 'Saldos de compras al corte';
                Image = VendorLedger;
                ToolTip = 'Consulta el saldo de los documentos de compra vinculados y los movimientos sin vínculo confirmado. No acredita pagos ni modifica los movimientos.';

                trigger OnAction()
                var
                    Balances: Page "BP Cost Close Balances";
                begin
                    CurrPage.SaveRecord();
                    Balances.SetCase(Rec."Project Id");
                    Balances.Run();
                end;
            }
            action(TaskMapping)
            {
                Caption = 'Equivalencias de tareas';
                Image = MapAccounts;
                AccessByPermission = page "BP Cost Close Task Mapping" = X;
                ToolTip = 'Asigna las tareas de registro del proyecto a las partidas de liquidación.';

                trigger OnAction()
                var
                    Mapping: Page "BP Cost Close Task Mapping";
                begin
                    CurrPage.SaveRecord();
                    Mapping.SetCase(Rec."Project Id", Rec."Cut-off Date");
                    Mapping.Run();
                end;
            }
            action(CostItems)
            {
                Caption = 'Catálogo de partidas';
                Image = List;
                AccessByPermission = tabledata "BP Cost Close Item" = I;
                ToolTip = 'Mantiene las combinaciones de capítulos y partidas de liquidación en esta empresa.';
                RunObject = page "BP Cost Close Items";
            }
        }
        area(Promoted)
        {
            actionref(CostSummary_Promoted; CostSummary)
            {
            }
            actionref(SourceEntries_Promoted; SourceEntries)
            {
            }
            actionref(PurchaseBalances_Promoted; PurchaseBalances)
            {
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        RefreshSourceTotals();
    end;

    local procedure RefreshSourceTotals()
    var
        ProjectEntry: Record "Job Ledger Entry";
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        Clear(PostedCost);
        Clear(SourceEntryCount);
        if IsNullGuid(Rec."Project Id") then
            exit;

        CostClose.SetSourceFilters(ProjectEntry, Rec);
        ProjectEntry.CalcSums("Total Cost (LCY)");
        PostedCost := ProjectEntry."Total Cost (LCY)";
        SourceEntryCount := ProjectEntry.Count();
    end;

    local procedure ShowSourceEntries()
    var
        SourceEntriesPage: Page "BP Cost Close Entries";
    begin
        CurrPage.SaveRecord();
        SourceEntriesPage.SetCase(Rec."Project Id");
        SourceEntriesPage.Run();
    end;

    var
        PostedCost: Decimal;
        SourceEntryCount: Integer;
}
