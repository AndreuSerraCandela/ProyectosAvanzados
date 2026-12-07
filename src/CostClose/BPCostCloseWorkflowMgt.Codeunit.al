namespace MaybeCloud.BePremiere.CostClose;

codeunit 50422 "BP Cost Close Workflow Mgt."
{
    Access = Internal;
    Permissions =
        tabledata "BP Cost Close Case" = m,
        tabledata "BP Cost Close Resolution" = im,
        tabledata "BP Cost Close Resolution Line" = imd;

    procedure StartClosing(var CostCloseCase: Record "BP Cost Close Case"; ClosingDate: Date)
    begin
        ReloadForUpdate(CostCloseCase);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::Open);
        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::Closing;
        CostCloseCase."Closing Date" := ClosingDate;
        CostCloseCase.Modify(true);
    end;

    procedure SendToAuditor(var CostCloseCase: Record "BP Cost Close Case"; RevisionNo: Integer; SentDate: Date)
    begin
        ReloadForUpdate(CostCloseCase);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::Closing);
        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::"Sent to Auditor";
        CostCloseCase."Sent to Auditor Date" := SentDate;
        CostCloseCase."Auditor Revision No." := RevisionNo;
        CostCloseCase.Modify(true);
    end;

    procedure Submit(var CostCloseCase: Record "BP Cost Close Case"; RevisionNo: Integer; SubmittedDate: Date)
    begin
        ReloadForUpdate(CostCloseCase);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::"Sent to Auditor");
        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::Submitted;
        CostCloseCase."Submitted Date" := SubmittedDate;
        CostCloseCase."Submitted Revision No." := RevisionNo;
        CostCloseCase.Modify(true);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure Resolve(var CostCloseCase: Record "BP Cost Close Case"; ResolutionDate: Date; RecognizedCost: Decimal; RecognizedInvestment: Decimal)
    var
        Resolution: Record "BP Cost Close Resolution";
        Revision: Record "BP Cost Close Revision";
    begin
        ReloadForUpdate(CostCloseCase);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::Submitted);
        Revision.Get(CostCloseCase."Project Id", CostCloseCase."Submitted Revision No.");
        CountRequiredPartidas(Revision);

        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::Resolved;
        CostCloseCase."Resolution Date" := ResolutionDate;
        CostCloseCase."Recognized Cost (LCY)" := RecognizedCost;
        CostCloseCase."Recognized Investment (LCY)" := RecognizedInvestment;
        CostCloseCase.Modify(true);

        // Only this transition creates the marker. Existing resolved cases remain aggregate-only.
        Resolution."Project Id" := CostCloseCase."Project Id";
        Resolution."Revision No." := CostCloseCase."Submitted Revision No.";
        Resolution.Insert();
    end;

    internal procedure ReadResolution(ProjectId: Guid; var CostCloseCase: Record "BP Cost Close Case"; var Revision: Record "BP Cost Close Revision"; var Resolution: Record "BP Cost Close Resolution"; var ReportedLines: Record "BP Cost Close Resolution Line" temporary; var MissingCount: Integer; var ReportedCost: Decimal): Boolean
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        CostCloseCase.ReadIsolation := IsolationLevel::ReadCommitted;
        if IsNullGuid(ProjectId) or not CostCloseCase.Get(ProjectId) then
            Error(OpenFromCaseErr);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::Resolved);
        Revision.ReadIsolation := IsolationLevel::ReadCommitted;
        Revision.Get(ProjectId, CostCloseCase."Submitted Revision No.");

        Clear(Resolution);
        Resolution.ReadIsolation := IsolationLevel::ReadCommitted;
        if not Resolution.Get(ProjectId) then
            exit(false);
        Resolution.TestField("Revision No.", Revision."Revision No.");

        ReadBreakdown(Revision, ReportedLines, MissingCount, ReportedCost);
        if Resolution."Detail Reconciled" then
            CheckReconciliation(CostCloseCase, ReportedLines, MissingCount, ReportedCost);
        exit(true);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    internal procedure SetResolutionAmount(ProjectId: Guid; ExpectedVersion: Integer; ChapterCode: Code[20]; ItemCode: Code[20]; HasAmount: Boolean; Amount: Decimal)
    var
        CostCloseCase: Record "BP Cost Close Case";
        Resolution: Record "BP Cost Close Resolution";
        Total: Record "BP Cost Close Revision Total";
        ReportedLine: Record "BP Cost Close Resolution Line";
    begin
        LockPendingResolution(ProjectId, ExpectedVersion, CostCloseCase, Resolution);
        CheckPartida(Total, ProjectId, Resolution."Revision No.", ChapterCode, ItemCode);
        if ReportedLine.Get(ProjectId, Resolution."Revision No.", ChapterCode, ItemCode) then begin
            if not HasAmount then
                ReportedLine.Delete()
            else begin
                if ReportedLine."Recognized Cost (LCY)" = Amount then
                    exit;
                ReportedLine."Recognized Cost (LCY)" := Amount;
                ReportedLine.Modify();
            end;
        end else begin
            if not HasAmount then
                exit;
            ReportedLine."Project Id" := ProjectId;
            ReportedLine."Revision No." := Resolution."Revision No.";
            ReportedLine."Chapter Code" := ChapterCode;
            ReportedLine."Item Code" := ItemCode;
            ReportedLine."Recognized Cost (LCY)" := Amount;
            ReportedLine.Insert();
        end;

        Resolution."Detail Version" += 1;
        Resolution.Modify();
    end;

    [CommitBehavior(CommitBehavior::Error)]
    internal procedure ReconcileResolution(ProjectId: Guid; ExpectedVersion: Integer)
    var
        CostCloseCase: Record "BP Cost Close Case";
        Resolution: Record "BP Cost Close Resolution";
        Revision: Record "BP Cost Close Revision";
        ReportedLines: Record "BP Cost Close Resolution Line" temporary;
        MissingCount: Integer;
        ReportedCost: Decimal;
    begin
        LockPendingResolution(ProjectId, ExpectedVersion, CostCloseCase, Resolution);
        Revision.Get(ProjectId, Resolution."Revision No.");
        ReadBreakdown(Revision, ReportedLines, MissingCount, ReportedCost);
        CheckReconciliation(CostCloseCase, ReportedLines, MissingCount, ReportedCost);
        Resolution."Detail Reconciled" := true;
        Resolution."Detail Version" += 1;
        Resolution.Modify();
    end;

    local procedure LockPendingResolution(ProjectId: Guid; ExpectedVersion: Integer; var CostCloseCase: Record "BP Cost Close Case"; var Resolution: Record "BP Cost Close Resolution")
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        CostCloseCase."Project Id" := ProjectId;
        // The case row serializes registering, editing and reconciling its resolution.
        ReloadForUpdate(CostCloseCase);
        CostCloseCase.TestField("Workflow State", CostCloseCase."Workflow State"::Resolved);
        Resolution.ReadIsolation := IsolationLevel::UpdLock;
        if not Resolution.Get(ProjectId) then
            Error(LegacyResolutionErr);
        Resolution.TestField("Revision No.", CostCloseCase."Submitted Revision No.");
        if Resolution."Detail Reconciled" then
            Error(ReconciledErr);
        if Resolution."Detail Version" <> ExpectedVersion then
            Error(DetailChangedErr);
    end;

    local procedure ReadBreakdown(Revision: Record "BP Cost Close Revision"; var ReportedLines: Record "BP Cost Close Resolution Line" temporary; var MissingCount: Integer; var ReportedCost: Decimal)
    var
        Total: Record "BP Cost Close Revision Total";
        ReportedLine: Record "BP Cost Close Resolution Line";
    begin
        if not ReportedLines.IsTemporary() then
            Error(TemporaryBufferErr);
        ReportedLines.Reset();
        ReportedLines.DeleteAll();
        MissingCount := CountRequiredPartidas(Revision);
        ReportedCost := 0;

        Total.ReadIsolation := IsolationLevel::ReadCommitted;
        ReportedLine.ReadIsolation := IsolationLevel::ReadCommitted;
        ReportedLine.SetRange("Project Id", Revision."Project Id");
        if ReportedLine.FindSet() then
            repeat
                ReportedLine.TestField("Revision No.", Revision."Revision No.");
                CheckPartida(Total, Revision."Project Id", Revision."Revision No.", ReportedLine."Chapter Code", ReportedLine."Item Code");
                if Total."Eligible Cost (LCY)" <> 0 then
                    MissingCount -= 1;
                ReportedCost += ReportedLine."Recognized Cost (LCY)";
                ReportedLines.TransferFields(ReportedLine);
                ReportedLines.Insert();
            until ReportedLine.Next() = 0;
    end;

    local procedure CountRequiredPartidas(Revision: Record "BP Cost Close Revision"): Integer
    var
        Total: Record "BP Cost Close Revision Total";
        RequiredCount: Integer;
        SubmittedCost: Decimal;
    begin
        Total.ReadIsolation := IsolationLevel::ReadCommitted;
        Total.SetRange("Project Id", Revision."Project Id");
        Total.SetRange("Revision No.", Revision."Revision No.");
        if Total.FindSet() then
            repeat
                if (Total."Chapter Code" = '') <> (Total."Item Code" = '') then
                    Error(InvalidPartidaErr, Total."Chapter Code", Total."Item Code", Revision."Revision No.");
                if Total."Eligible Cost (LCY)" <> 0 then begin
                    if Total."Item Code" = '' then
                        Error(UnmappedCostErr, Revision."Revision No.");
                    RequiredCount += 1;
                end;
                SubmittedCost += Total."Eligible Cost (LCY)";
            until Total.Next() = 0;
        if SubmittedCost <> Revision."Eligible Cost (LCY)" then
            Error(FrozenTotalsErr, Revision."Revision No.", SubmittedCost, Revision."Eligible Cost (LCY)");
        exit(RequiredCount);
    end;

    local procedure CheckPartida(var Total: Record "BP Cost Close Revision Total"; ProjectId: Guid; RevisionNo: Integer; ChapterCode: Code[20]; ItemCode: Code[20])
    begin
        if (ChapterCode = '') or (ItemCode = '') or not Total.Get(ProjectId, RevisionNo, ChapterCode, ItemCode) then
            Error(InvalidPartidaErr, ChapterCode, ItemCode, RevisionNo);
    end;

    local procedure CheckReconciliation(CostCloseCase: Record "BP Cost Close Case"; var ReportedLines: Record "BP Cost Close Resolution Line" temporary; MissingCount: Integer; ReportedCost: Decimal)
    begin
        if ReportedLines.IsEmpty() then
            Error(NoBreakdownErr);
        if MissingCount <> 0 then
            Error(MissingAmountsErr, MissingCount);
        if ReportedCost <> CostCloseCase."Recognized Cost (LCY)" then
            Error(RecognizedTotalsErr, ReportedCost, CostCloseCase."Recognized Cost (LCY)");
    end;

    local procedure ReloadForUpdate(var CostCloseCase: Record "BP Cost Close Case")
    var
        CurrentCase: Record "BP Cost Close Case";
    begin
        CurrentCase.ReadIsolation := IsolationLevel::UpdLock;
        CurrentCase.Get(CostCloseCase."Project Id");
        CostCloseCase := CurrentCase;
    end;

    var
        OpenFromCaseErr: Label 'Abre la resolución ICAA desde un expediente de liquidación de coste.';
        LegacyResolutionErr: Label 'La resolución es histórica y solo conserva importes agregados.';
        ReconciledErr: Label 'El desglose ya está conciliado y no se puede modificar.';
        DetailChangedErr: Label 'El desglose ha cambiado en otra sesión. Actualiza la página antes de continuar.';
        TemporaryBufferErr: Label 'La consulta de importes requiere un búfer temporal.';
        InvalidPartidaErr: Label 'El capítulo %1 y la partida %2 no identifican una partida válida de la revisión presentada %3.', Comment = '%1 = capítulo; %2 = partida; %3 = revisión presentada';
        UnmappedCostErr: Label 'La fila sin equivalencia de la revisión %1 contiene coste computable. No se puede conciliar por partida.', Comment = '%1 = revisión presentada';
        FrozenTotalsErr: Label 'La suma del coste computable por partida de la revisión %1 (%2) no coincide con su total congelado (%3).', Comment = '%1 = revisión presentada; %2 = suma de partidas; %3 = total de revisión';
        NoBreakdownErr: Label 'No se puede conciliar sin al menos un importe comunicado por partida.';
        MissingAmountsErr: Label 'Faltan importes comunicados en %1 partidas con coste presentado. Si la resolución no los indica, deja el desglose pendiente.', Comment = '%1 = número de partidas sin importe comunicado';
        RecognizedTotalsErr: Label 'La suma de los importes por partida (%1) no coincide con el coste total reconocido (%2).', Comment = '%1 = suma por partida; %2 = coste total reconocido';
}
