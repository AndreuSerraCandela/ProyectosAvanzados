namespace MaybeCloud.BePremiere.CostClose;

page 50432 "BP Cost Close Milestone"
{
    Caption = 'Registrar hito de liquidación';
    PageType = StandardDialog;
    ApplicationArea = Jobs;

    layout
    {
        area(Content)
        {
            field(NextState; NextState)
            {
                Caption = 'Siguiente estado';
                ToolTip = 'Indica el hito que se registrará en el expediente.';
                Editable = false;
            }
            field(MilestoneDate; MilestoneDate)
            {
                Caption = 'Fecha del hito';
                ToolTip = 'Indica la fecha efectiva del hito.';
            }
            field(RevisionNo; RevisionNo)
            {
                Caption = 'N.º de revisión';
                ToolTip = 'Indica qué revisión se envió al auditor o se presentó.';
                Visible = ChooseRevision;

                trigger OnLookup(var Text: Text): Boolean
                var
                    Revision: Record "BP Cost Close Revision";
                    RevisionList: Page "BP Cost Close Revisions";
                begin
                    RevisionList.SetCase(CostCloseCase."Project Id");
                    RevisionList.LookupMode(true);
                    if RevisionList.RunModal() <> Action::LookupOK then
                        exit(false);
                    RevisionList.GetRecord(Revision);
                    RevisionNo := Revision."Revision No.";
                    exit(true);
                end;
            }
            field(RecognizedCost; RecognizedCost)
            {
                Caption = 'Coste reconocido (DL)';
                ToolTip = 'Indica el coste reconocido en la resolución recibida.';
                Visible = RegisterResolution;
                AutoFormatType = 1;
            }
            field(RecognizedInvestment; RecognizedInvestment)
            {
                Caption = 'Inversión reconocida (DL)';
                ToolTip = 'Indica la inversión reconocida en la resolución recibida.';
                Visible = RegisterResolution;
                AutoFormatType = 1;
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
    end;

    internal procedure SetCase(NewCase: Record "BP Cost Close Case")
    begin
        CostCloseCase := NewCase;
        case CostCloseCase."Workflow State" of
            CostCloseCase."Workflow State"::Open:
                NextState := NextState::Closing;
            CostCloseCase."Workflow State"::Closing:
                NextState := NextState::"Sent to Auditor";
            CostCloseCase."Workflow State"::"Sent to Auditor":
                NextState := NextState::Submitted;
            CostCloseCase."Workflow State"::Submitted:
                NextState := NextState::Resolved;
        end;
        ChooseRevision := NextState in [NextState::"Sent to Auditor", NextState::Submitted];
        RegisterResolution := NextState = NextState::Resolved;
        MilestoneDate := Today();
    end;

    internal procedure Apply()
    var
        Workflow: Codeunit "BP Cost Close Workflow Mgt.";
    begin
        case NextState of
            NextState::Closing:
                Workflow.StartClosing(CostCloseCase, MilestoneDate);
            NextState::"Sent to Auditor":
                Workflow.SendToAuditor(CostCloseCase, RevisionNo, MilestoneDate);
            NextState::Submitted:
                Workflow.Submit(CostCloseCase, RevisionNo, MilestoneDate);
            NextState::Resolved:
                Workflow.Resolve(CostCloseCase, MilestoneDate, RecognizedCost, RecognizedInvestment);
        end;
    end;

    var
        CostCloseCase: Record "BP Cost Close Case";
        NextState: Enum "BP Cost Close Workflow State";
        MilestoneDate: Date;
        RevisionNo: Integer;
        RecognizedCost: Decimal;
        RecognizedInvestment: Decimal;
        ChooseRevision: Boolean;
        RegisterResolution: Boolean;
}
