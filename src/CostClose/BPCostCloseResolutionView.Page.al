namespace MaybeCloud.BePremiere.CostClose;

page 50436 "BP Cost Close Resolution View"
{
    Caption = 'Resolución ICAA y diferencias por partida';
    PageType = Worksheet;
    SourceTable = "BP Cost Close Revision Total";
    SourceTableTemporary = true;
    ApplicationArea = Jobs;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(ResolutionSummary)
            {
                Caption = 'Resolución ICAA';
                Editable = false;

                field(ProjectNo; Revision."Project No.")
                {
                    Caption = 'N.º de proyecto';
                    ToolTip = 'Indica el proyecto al que pertenece la revisión presentada.';
                }
                field(ResolutionDate; CostCloseCase."Resolution Date")
                {
                    Caption = 'Fecha de resolución';
                    ToolTip = 'Indica la fecha de la resolución registrada en el expediente.';
                }
                field(SubmittedRevision; Revision."Revision No.")
                {
                    Caption = 'N.º de revisión presentada';
                    ToolTip = 'Identifica la revisión congelada asociada al hito de presentación, aunque existan revisiones más recientes.';
                }
                field(Currency; Revision."Currency Code")
                {
                    Caption = 'Divisa local de la revisión';
                    ToolTip = 'Indica la divisa local al congelar la revisión presentada.';
                }
                field(DetailStatus; DetailStatus)
                {
                    Caption = 'Estado del desglose';
                    ToolTip = 'Indica si el desglose está pendiente, conciliado o no se conserva por tratarse de una resolución histórica.';
                }
                field(SubmittedCost; Revision."Eligible Cost (LCY)")
                {
                    Caption = 'Coste computable presentado (DL)';
                    ToolTip = 'Indica el coste computable de la revisión presentada, después de límites.';
                    AutoFormatType = 1;
                }
                field(RecognizedCost; CostCloseCase."Recognized Cost (LCY)")
                {
                    Caption = 'Coste total reconocido (DL)';
                    ToolTip = 'Indica el coste total reconocido en la resolución, registrado en el expediente.';
                    AutoFormatType = 1;
                }
                field(CostDifference; CostDifference)
                {
                    Caption = 'Diferencia total de coste (DL)';
                    ToolTip = 'Indica el coste reconocido menos el coste computable de la revisión presentada.';
                    AutoFormatType = 1;
                }
                field(RecognizedInvestment; CostCloseCase."Recognized Investment (LCY)")
                {
                    Caption = 'Inversión reconocida (DL)';
                    ToolTip = 'Indica la inversión reconocida. Se muestra solo como total porque la revisión no congela inversión por partida.';
                    AutoFormatType = 1;
                }
            }
            group(Reconciliation)
            {
                Caption = 'Conciliación del desglose';
                Visible = HasDetail;
                Editable = false;

                field(ReportedCost; ReportedCost)
                {
                    Caption = 'Suma de importes informados (DL)';
                    ToolTip = 'Suma solo los importes anotados expresamente a partir de la resolución.';
                    AutoFormatType = 1;
                }
                field(RemainingCost; RemainingCost)
                {
                    Caption = 'Coste reconocido pendiente de conciliar (DL)';
                    ToolTip = 'Indica el total reconocido menos los importes anotados; cero no implica que se hayan informado todas las partidas.';
                    AutoFormatType = 1;
                }
                field(MissingCount; MissingCount)
                {
                    Caption = 'Partidas con coste presentado sin importe informado';
                    ToolTip = 'Cuenta partidas con coste computable distinto de cero para las que no se ha indicado un importe reconocido.';
                }
            }
            repeater(Partidas)
            {
                Visible = HasDetail;
                Editable = false;

                field(ChapterCode; Rec."Chapter Code")
                {
                    ToolTip = 'Indica el capítulo de la revisión congelada. No se asigna un importe en la fila sin equivalencia.';
                }
                field(ItemCode; Rec."Item Code")
                {
                    ToolTip = 'Indica la partida de la revisión congelada.';
                }
                field(ItemDescription; Rec.Description)
                {
                    ToolTip = 'Indica la descripción que quedó guardada en la revisión presentada.';
                }
                field(SubmittedCostByItem; Rec."Eligible Cost (LCY)")
                {
                    Caption = 'Coste computable presentado (DL)';
                    ToolTip = 'Indica el coste computable congelado para la partida, después de límites.';
                    AutoFormatType = 1;
                }
                field(RecognizedCostByItem; RecognizedCostByItem)
                {
                    Caption = 'Coste reconocido informado (DL)';
                    ToolTip = 'Indica el importe que consta en la resolución para la partida. En blanco significa no informado, no cero.';
                }
                field(CostDifferenceByItem; CostDifferenceByItem)
                {
                    Caption = 'Diferencia de coste (DL)';
                    ToolTip = 'Indica el importe reconocido menos el coste computable congelado. Se calcula solo si se informó el importe de esta partida.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RegisterAmount)
            {
                Caption = 'Registrar importe de partida';
                Image = EditLines;
                Enabled = CanEditLine;
                ToolTip = 'Registra el importe de la partida seleccionada tal como figura en la resolución, sin hacer ningún reparto.';

                trigger OnAction()
                var
                    AmountDialog: Page "BP Cost Close Resolution Amt.";
                    ExistingAmount: Text;
                begin
                    if ReportedLines.Get(ProjectId, Revision."Revision No.", Rec."Chapter Code", Rec."Item Code") then
                        ExistingAmount := FormatAmount(ReportedLines."Recognized Cost (LCY)");
                    AmountDialog.SetPartida(Rec, ExistingAmount);
                    if AmountDialog.RunModal() <> Action::OK then
                        exit;
                    SaveAmount(true, AmountDialog.GetAmount());
                end;
            }
            action(RemoveAmount)
            {
                Caption = 'Quitar importe de partida';
                Image = Delete;
                Enabled = CanRemoveAmount;
                ToolTip = 'Elimina el importe anotado en la partida seleccionada y deja su diferencia en blanco.';

                trigger OnAction()
                begin
                    SaveAmount(false, 0);
                end;
            }
            action(Reconcile)
            {
                Caption = 'Conciliar desglose';
                Image = Approve;
                Enabled = IsPending;
                ToolTip = 'Comprueba que se han informado las partidas con coste presentado y que la suma coincide con el coste total reconocido. Bloquea el desglose conciliado.';

                trigger OnAction()
                begin
                    if not Confirm(ReconcileQst, false) then
                        exit;
                    Workflow.ReconcileResolution(ProjectId, Resolution."Detail Version");
                    RefreshPage();
                end;
            }
            action(Refresh)
            {
                Caption = 'Actualizar';
                Image = Refresh;
                ToolTip = 'Vuelve a leer el estado y los importes anotados, incluidos los cambios de otras sesiones.';

                trigger OnAction()
                begin
                    RefreshPage();
                end;
            }
        }
        area(Promoted)
        {
            actionref(RegisterAmountPromoted; RegisterAmount) { }
            actionref(ReconcilePromoted; Reconcile) { }
        }
    }

    trigger OnOpenPage()
    var
        Total: Record "BP Cost Close Revision Total";
    begin
        ReadSummary();
        if not HasDetail then
            exit;

        Total.ReadIsolation := IsolationLevel::ReadCommitted;
        Total.SetRange("Project Id", ProjectId);
        Total.SetRange("Revision No.", Revision."Revision No.");
        if Total.FindSet() then
            repeat
                Rec.TransferFields(Total);
                Rec.Insert();
            until Total.Next() = 0;
    end;

    trigger OnAfterGetRecord()
    begin
        Clear(RecognizedCostByItem);
        Clear(CostDifferenceByItem);
        if not ReportedLines.Get(ProjectId, Revision."Revision No.", Rec."Chapter Code", Rec."Item Code") then
            exit;

        RecognizedCostByItem := FormatAmount(ReportedLines."Recognized Cost (LCY)");
        CostDifferenceByItem := FormatAmount(ReportedLines."Recognized Cost (LCY)" - Rec."Eligible Cost (LCY)");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanEditLine := IsPending and (Rec."Chapter Code" <> '') and (Rec."Item Code" <> '');
        CanRemoveAmount := CanEditLine and ReportedLines.Get(ProjectId, Revision."Revision No.", Rec."Chapter Code", Rec."Item Code");
    end;

    internal procedure SetCase(CaseProjectId: Guid)
    begin
        ProjectId := CaseProjectId;
    end;

    local procedure SaveAmount(HasAmount: Boolean; Amount: Decimal)
    begin
        Workflow.SetResolutionAmount(ProjectId, Resolution."Detail Version", Rec."Chapter Code", Rec."Item Code", HasAmount, Amount);
        RefreshPage();
    end;

    local procedure RefreshPage()
    begin
        ReadSummary();
        CurrPage.Update(false);
    end;

    local procedure ReadSummary()
    begin
        HasDetail := Workflow.ReadResolution(ProjectId, CostCloseCase, Revision, Resolution, ReportedLines, MissingCount, ReportedCost);
        IsPending := HasDetail and not Resolution."Detail Reconciled";
        CostDifference := CostCloseCase."Recognized Cost (LCY)" - Revision."Eligible Cost (LCY)";
        RemainingCost := CostCloseCase."Recognized Cost (LCY)" - ReportedCost;
        case true of
            not HasDetail:
                DetailStatus := HistoricalLbl;
            IsPending:
                DetailStatus := PendingLbl;
            else
                DetailStatus := ReconciledLbl;
        end;
    end;

    local procedure FormatAmount(Amount: Decimal): Text
    begin
        exit(Format(Amount, 0, '<Precision,2:5><Standard Format,0>'));
    end;

    var
        CostCloseCase: Record "BP Cost Close Case";
        Revision: Record "BP Cost Close Revision";
        Resolution: Record "BP Cost Close Resolution";
        ReportedLines: Record "BP Cost Close Resolution Line" temporary;
        Workflow: Codeunit "BP Cost Close Workflow Mgt.";
        ProjectId: Guid;
        HasDetail: Boolean;
        IsPending: Boolean;
        CanEditLine: Boolean;
        CanRemoveAmount: Boolean;
        CostDifference: Decimal;
        ReportedCost: Decimal;
        RemainingCost: Decimal;
        MissingCount: Integer;
        DetailStatus: Text;
        RecognizedCostByItem: Text;
        CostDifferenceByItem: Text;
        HistoricalLbl: Label 'Histórica: solo importes agregados';
        PendingLbl: Label 'Pendiente de desglose o conciliación';
        ReconciledLbl: Label 'Desglose conciliado';
        ReconcileQst: Label '¿Confirmas que los importes anotados reproducen el desglose comunicado en la resolución ICAA? Una vez conciliado no se podrá modificar.';
}
