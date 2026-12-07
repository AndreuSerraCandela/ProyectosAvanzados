namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;

page 50401 "BP Cost Close Case"
{
    Caption = 'BePremiere Cost Close Case';
    PageType = Card;
    SourceTable = "BP Cost Close Case";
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
                    ToolTip = 'Specifies the project linked to the cost close case.';
                }
                field("Project Description"; Rec."Project Description")
                {
                    ToolTip = 'Specifies the description of the linked project.';
                }
                field("Cut-off Date"; Rec."Cut-off Date")
                {
                    ToolTip = 'Specifies the last posting date included in the live cost reconciliation.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
            }
            group(Reconciliation)
            {
                Caption = 'Source Reconciliation';

                field(PostedCost; PostedCost)
                {
                    Caption = 'Posted Cost (LCY)';
                    ToolTip = 'Specifies the signed local-currency cost of the project usage entries up to the cut-off date. This is not approved or paid cost.';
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
                    Caption = 'Source Entry Count';
                    ToolTip = 'Specifies the number of project usage entries included in the reconciliation.';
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
                Caption = 'Source Entries';
                Image = LedgerEntries;
                ToolTip = 'Open the project usage entries included in the reconciliation.';

                trigger OnAction()
                begin
                    ShowSourceEntries();
                end;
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
