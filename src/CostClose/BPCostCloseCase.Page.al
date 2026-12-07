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
            group(Workflow)
            {
                Caption = 'Tramitación';

                field(WorkflowState; Rec."Workflow State") { ToolTip = 'Indica el estado interno del expediente.'; }
                field(ClosingDate; Rec."Closing Date") { ToolTip = 'Indica cuándo se inició el cierre.'; }
                field(SentDate; Rec."Sent to Auditor Date") { ToolTip = 'Indica cuándo se envió el dossier al auditor fuera de Business Central.'; }
                field(AuditorRevision; Rec."Auditor Revision No.") { ToolTip = 'Indica la revisión enviada al auditor.'; }
                field(SubmittedDate; Rec."Submitted Date") { ToolTip = 'Indica cuándo se presentó el expediente fuera de Business Central.'; }
                field(SubmittedRevision; Rec."Submitted Revision No.") { ToolTip = 'Indica la revisión presentada.'; }
                field(ResolutionDate; Rec."Resolution Date") { ToolTip = 'Indica la fecha de la resolución recibida.'; }
                field(RecognizedCost; Rec."Recognized Cost (LCY)") { ToolTip = 'Indica el coste reconocido en la resolución, no la estimación de Business Central.'; }
                field(RecognizedInvestment; Rec."Recognized Investment (LCY)") { ToolTip = 'Indica la inversión reconocida en la resolución.'; }
            }
            group(ReferenceDates)
            {
                Caption = 'Fechas de referencia y plazo';

                field(ShootingStart; Rec."Shooting Start Date") { ToolTip = 'Indica la fecha de inicio del rodaje para las reglas de reclasificación.'; }
                field(ShootingEnd; Rec."Shooting End Date") { ToolTip = 'Indica la fecha de fin del rodaje para las reglas de reclasificación.'; }
                field(ClassificationRequest; Rec."Classification Request Date") { ToolTip = 'Indica la fecha de solicitud de la calificación, distinta de la fecha en que se obtiene.'; }
                field(ClassificationDate; Rec."Classification Date") { ToolTip = 'Indica la fecha en que se obtuvo la calificación.'; }
                field(NationalityDate; Rec."Nationality Date") { ToolTip = 'Indica la fecha del certificado de nacionalidad.'; }
                field(DeadlineStart; Rec."Deadline Start Date")
                {
                    ToolTip = 'Indica el comienzo del cómputo según la norma o convocatoria aplicable.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(DeadlineFormula; Rec."Deadline Formula")
                {
                    ToolTip = 'Indica la fórmula de vencimiento que corresponde al expediente.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(DeadlineReference; Rec."Deadline Reference")
                {
                    ToolTip = 'Indica la fuente de la fórmula de vencimiento aplicada.';

                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;
                }
                field(Deadline; Rec.GetDeadlineDate())
                {
                    Caption = 'Fecha límite estimada';
                    ToolTip = 'Muestra el plazo calculado solo cuando se han informado su base, fórmula y fuente.';
                    Editable = false;
                }
                field(DeadlineWarningDays; Rec."Deadline Warning Days")
                {
                    ToolTip = 'Indica con cuántos días naturales de antelación avisar en el expediente. Con cero, avisa el día del vencimiento y después.';

                    trigger OnValidate()
                    begin
                        RefreshDeadlineWarning();
                    end;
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
            action(OutstandingBalances)
            {
                Caption = 'Saldos pendientes al cierre';
                Image = VendorLedger;
                ToolTip = 'Revisa los saldos confirmados de compras, nómina y Seguridad Social al corte. Los movimientos sin vínculo o sin justificante se revisan aparte en Evidencia de pago.';

                trigger OnAction()
                var
                    Outstanding: Page "BP Cost Close Outstanding";
                begin
                    CurrPage.SaveRecord();
                    Outstanding.SetCase(Rec);
                    Outstanding.Run();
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
            action(PaymentEvidence)
            {
                Caption = 'Evidencia de pago';
                Image = LedgerEntries;
                ToolTip = 'Consulta el detalle contable y revisa justificantes sin modificar los asientos.';

                trigger OnAction()
                var
                    Evidence: Page "BP Cost Close Evidence";
                begin
                    CurrPage.SaveRecord();
                    Evidence.SetCase(Rec."Project Id");
                    Evidence.Run();
                end;
            }
            action(EstimatedCost)
            {
                Caption = 'Coste computable estimado';
                Image = AnalysisView;
                ToolTip = 'Compara el coste registrado, el acreditado, el exceso sobre límites y el coste computable estimado.';

                trigger OnAction()
                var
                    Analysis: Page "BP Cost Close Rule Analysis";
                begin
                    CurrPage.SaveRecord();
                    Analysis.SetCase(Rec."Project Id");
                    Analysis.Run();
                end;
            }
            action(CostRules)
            {
                Caption = 'Límites de liquidación';
                Image = Setup;
                AccessByPermission = tabledata "BP Cost Close Rule" = I;
                ToolTip = 'Configura los límites que se aplican al coste acreditado.';
                RunObject = page "BP Cost Close Rules";
            }
            action(DateRules)
            {
                Caption = 'Reclasificación por fechas';
                Image = Setup;
                AccessByPermission = tabledata "BP Cost Close Date Rule" = I;
                ToolTip = 'Configura las reglas que cambian la partida en la estimación, sin modificar las tareas del proyecto.';
                RunObject = page "BP Cost Close Date Rules";
            }
            action(FreezeRevision)
            {
                Caption = 'Crear revisión';
                Image = NewDocument;
                ToolTip = 'Congela el detalle, las reglas y los totales actuales en una nueva revisión independiente.';
                Enabled = not IsResolved;

                trigger OnAction()
                var
                    RevisionMgt: Codeunit "BP Cost Close Revision Mgt.";
                begin
                    CurrPage.SaveRecord();
                    RevisionMgt.CreateRevision(Rec);
                    ShowRevisions();
                end;
            }
            action(Revisions)
            {
                Caption = 'Revisiones y dossier';
                Image = Archive;
                ToolTip = 'Consulta las revisiones congeladas y descarga el dossier Excel de la revisión elegida.';

                trigger OnAction()
                begin
                    ShowRevisions();
                end;
            }
            action(UpdateWorkflow)
            {
                Caption = 'Registrar siguiente hito';
                Image = ChangeStatus;
                ToolTip = 'Registra internamente el siguiente hito; no realiza envíos ni gestiones externas.';
                Enabled = not IsResolved;

                trigger OnAction()
                var
                    Milestone: Page "BP Cost Close Milestone";
                    StartingClose: Boolean;
                begin
                    CurrPage.SaveRecord();
                    StartingClose := Rec."Workflow State" = Rec."Workflow State"::Open;
                    Milestone.SetCase(Rec);
                    if Milestone.RunModal() = Action::OK then begin
                        Milestone.Apply();
                        Rec.Get(Rec."Project Id");
                        CurrPage.Update(false);
                        if StartingClose then
                            WarnOutstandingBalances();
                    end;
                end;
            }
            action(ResolutionDetail)
            {
                Caption = 'Detalle de resolución';
                Image = CompareCost;
                Enabled = IsResolved;
                ToolTip = 'Compara la resolución con la revisión presentada. Si la resolución incluye un desglose por partidas, permite anotarlo y conciliarlo.';

                trigger OnAction()
                var
                    Resolution: Page "BP Cost Close Resolution View";
                begin
                    Resolution.SetCase(Rec."Project Id");
                    Resolution.Run();
                end;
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
            actionref(PaymentEvidence_Promoted; PaymentEvidence) { }
            actionref(OutstandingBalances_Promoted; OutstandingBalances) { }
            actionref(EstimatedCost_Promoted; EstimatedCost) { }
            actionref(Revisions_Promoted; Revisions) { }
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
        IsResolved := Rec."Workflow State" = Rec."Workflow State"::Resolved;
        RefreshSourceTotals();
        RefreshDeadlineWarning();
    end;

    local procedure RefreshDeadlineWarning()
    var
        Deadline: Date;
        CurrentDate: Date;
        WarningMessage: Text;
    begin
        CurrentDate := Today();
        if not IsNullGuid(Rec."Project Id") and Rec.IsPresentationDeadlineAlert(CurrentDate) then begin
            Deadline := Rec.GetDeadlineDate();
            if Deadline < CurrentDate then
                WarningMessage := StrSubstNo(DeadlineExpiredLbl, Rec."Project No.", Deadline)
            else
                WarningMessage := StrSubstNo(DeadlineNearLbl, Rec."Project No.", Deadline);
        end;

        if WarningMessage = LastDeadlineWarning then
            exit;
        if LastDeadlineWarning <> '' then
            DeadlineWarning.Recall();
        LastDeadlineWarning := WarningMessage;
        if WarningMessage <> '' then begin
            DeadlineWarning.Scope := NotificationScope::LocalScope;
            DeadlineWarning.Message := WarningMessage;
            DeadlineWarning.Send();
        end;
    end;

    local procedure WarnOutstandingBalances()
    var
        Outstanding: Record "BP Cost Close Outstanding";
        OutstandingMgt: Codeunit "BP Cost Close Outstanding Mgt.";
        Warning: Notification;
        OutstandingCount: Integer;
    begin
        OutstandingMgt.BuildOutstanding(Outstanding, Rec);
        OutstandingCount := Outstanding.Count();
        if OutstandingCount = 0 then
            exit;

        Warning.Scope := NotificationScope::LocalScope;
        Warning.Message := StrSubstNo(OutstandingLbl, OutstandingCount, Rec."Cut-off Date");
        Warning.Send();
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

    local procedure ShowRevisions()
    var
        RevisionList: Page "BP Cost Close Revisions";
    begin
        RevisionList.SetCase(Rec."Project Id");
        RevisionList.Run();
    end;

    var
        PostedCost: Decimal;
        SourceEntryCount: Integer;
        IsResolved: Boolean;
        DeadlineWarning: Notification;
        LastDeadlineWarning: Text;
        OutstandingLbl: Label 'Hay saldos contables pendientes en %1 movimientos vinculados al corte del %2. Consulta Saldos pendientes al cierre.', Comment = '%1 = número de movimientos contables; %2 = fecha de corte';
        DeadlineNearLbl: Label 'El plazo estimado de presentación del proyecto %1 vence el %2.', Comment = '%1 = número de proyecto; %2 = fecha límite';
        DeadlineExpiredLbl: Label 'El plazo estimado de presentación del proyecto %1 venció el %2. El expediente aún no consta como presentado.', Comment = '%1 = número de proyecto; %2 = fecha límite';
}
