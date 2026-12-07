namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Foundation.Navigate;
using Microsoft.Projects.Project.Ledger;

page 50402 "BP Cost Close Entries"
{
    Caption = 'BePremiere Cost Close Source Entries';
    PageType = List;
    SourceTable = "Job Ledger Entry";
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Job Task No."; Rec."Job Task No.")
                {
                    ToolTip = 'Specifies the project task to which the cost was posted.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the date on which the usage was posted.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Specifies the document number recorded on the source entry.';
                }
                field("Document Line No."; Rec."Document Line No.")
                {
                    ToolTip = 'Specifies the document line number recorded on the source entry, when available.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the description recorded on the source entry.';
                }
                field("Total Cost (LCY)"; Rec."Total Cost (LCY)")
                {
                    ToolTip = 'Specifies the signed cost recorded in local currency.';
                }
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the unique number of the project ledger entry.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FindSourceDocument)
            {
                Caption = 'Find Source Document';
                Image = Navigate;
                ToolTip = 'Find the related entries and posted documents by document number and posting date.';

                trigger OnAction()
                var
                    CostClose: Codeunit "BP Cost Close Mgt.";
                    Navigate: Page Navigate;
                begin
                    CostClose.CheckEnabled();
                    Rec.TestField("Document No.");
                    Navigate.SetDoc(Rec."Posting Date", Rec."Document No.");
                    Navigate.Run();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        CostCloseCase: Record "BP Cost Close Case";
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        if not CostCloseCase.Get(CaseProjectId) then
            Error(OpenFromCaseErr);

        Rec.FilterGroup(2);
        CostClose.SetSourceFilters(Rec, CostCloseCase);
        Rec.FilterGroup(0);
    end;

    procedure SetCase(ProjectId: Guid)
    begin
        CaseProjectId := ProjectId;
    end;

    var
        CaseProjectId: Guid;
        OpenFromCaseErr: Label 'Open the source entries from a cost close case.';
}
