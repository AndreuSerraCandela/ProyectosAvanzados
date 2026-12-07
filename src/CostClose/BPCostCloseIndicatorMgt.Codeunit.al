namespace MaybeCloud.BePremiere.CostClose;

codeunit 50444 "BP Cost Close Indicator Mgt."
{
    Access = Internal;

    internal procedure Prepare(ProjectId: Guid; RevisionNo: Integer)
    var
        Input: Record "BP Cost Close Indicator Input";
        Revision: Record "BP Cost Close Revision";
    begin
        GetRevision(ProjectId, RevisionNo, Revision);
        Input.ReadIsolation := IsolationLevel::ReadCommitted;
        if Input.Get(ProjectId, RevisionNo) then
            exit;

        Input.Init();
        Input."Project Id" := ProjectId;
        Input."Revision No." := RevisionNo;
        if not Input.Insert(true) then
            Input.Get(ProjectId, RevisionNo);
    end;

    internal procedure GetRevision(ProjectId: Guid; RevisionNo: Integer; var Revision: Record "BP Cost Close Revision")
    begin
        Revision.ReadIsolation := IsolationLevel::ReadCommitted;
        if IsNullGuid(ProjectId) or (RevisionNo <= 0) then
            Error(MissingRevisionErr);
        if not Revision.Get(ProjectId, RevisionNo) or (Revision."Frozen At" = 0DT) then
            Error(MissingRevisionErr);
    end;

    internal procedure GetSpain(Revision: Record "BP Cost Close Revision"; Input: Record "BP Cost Close Indicator Input"; var BaseAmount: Decimal; var SpainPct: Decimal): Text
    begin
        CheckScope(Revision, Input);
        Clear(BaseAmount);
        Clear(SpainPct);
        if not Input."Spain Declared" or (Input."Spain Reference".Trim() = '') then
            exit(SpainPendingLbl);
        if not GetFrozenBase(Revision, Input."Spain Basis", BaseAmount) then
            exit(SpainPendingLbl);
        if BaseAmount <= 0 then
            exit(SpainBaseErr);
        if (Input."Spain Amount" < 0) or (Input."Spain Amount" > BaseAmount) then
            exit(SpainAmountErr);

        SpainPct := Round(Input."Spain Amount" / BaseAmount * 100, 0.01);
    end;

    internal procedure GetAidTotals(Input: Record "BP Cost Close Indicator Input"; var ProducerAid: Decimal; var DeductionAid: Decimal; var IntensityAid: Decimal): Text
    var
        Aid: Record "BP Cost Close Indicator Aid";
        ProducerTotal: Decimal;
        DeductionTotal: Decimal;
        IntensityTotal: Decimal;
    begin
        Clear(ProducerAid);
        Clear(DeductionAid);
        Clear(IntensityAid);
        if (Input."Aid Declaration" = Input."Aid Declaration"::Pending) or (Input."Aid Reference".Trim() = '') then
            exit(AidsPendingLbl);

        Aid.ReadIsolation := IsolationLevel::ReadCommitted;
        Aid.SetRange("Project Id", Input."Project Id");
        Aid.SetRange("Revision No.", Input."Revision No.");
        if not Aid.FindSet() then begin
            if Input."Aid Declaration" = Input."Aid Declaration"::None then
                exit('');
            exit(AidsEmptyLbl);
        end;

        if Input."Aid Declaration" = Input."Aid Declaration"::None then
            exit(AidsConflictLbl);
        repeat
            if not Aid.Declared or (Aid.Code = '') or (Aid.Description.Trim() = '') or
               (Aid.Reference.Trim() = '') or (Aid.Amount < 0)
            then
                exit(StrSubstNo(AidLinePendingLbl, Aid.Code));
            if Aid."For Producer" then
                ProducerTotal += Aid.Amount;
            if Aid."For Deduction" then
                DeductionTotal += Aid.Amount;
            if Aid."For Intensity" then
                IntensityTotal += Aid.Amount;
        until Aid.Next() = 0;
        ProducerAid := ProducerTotal;
        DeductionAid := DeductionTotal;
        IntensityAid := IntensityTotal;
    end;

    internal procedure GetProducer(Revision: Record "BP Cost Close Revision"; Input: Record "BP Cost Close Indicator Input"; AidIssue: Text; ProducerAid: Decimal; var BaseAmount: Decimal; var Investment: Decimal): Text
    begin
        CheckScope(Revision, Input);
        Clear(BaseAmount);
        Clear(Investment);
        if not GetFrozenBase(Revision, Input."Producer Basis", BaseAmount) then
            exit(ProducerPendingLbl);
        if BaseAmount < 0 then
            exit(ProducerBaseErr);
        if AidIssue <> '' then
            exit(AidIssue);

        Investment := AtLeastZero(BaseAmount - ProducerAid);
    end;

    internal procedure GetDeduction(Revision: Record "BP Cost Close Revision"; Input: Record "BP Cost Close Indicator Input"; AidIssue: Text; DeductionAid: Decimal; IntensityAid: Decimal; var FrozenCost: Decimal; var CopiesCap: Decimal; var AdmittedCopies: Decimal; var DeductionBase: Decimal; var GrossDeduction: Decimal; var IntensityLimit: Decimal; var IntensityRoom: Decimal; var Estimate: Decimal): Text
    var
        Band: Record "BP Cost Close Indicator Band";
        BandIssue: Text;
    begin
        CheckScope(Revision, Input);
        Clear(FrozenCost);
        Clear(CopiesCap);
        Clear(AdmittedCopies);
        Clear(DeductionBase);
        Clear(GrossDeduction);
        Clear(IntensityLimit);
        Clear(IntensityRoom);
        Clear(Estimate);
        if not Input."Deduction Declared" or (Input."Deduction Cost Reference".Trim() = '') or
           (Input."Intensity Reference".Trim() = '') or (Input."Deduction Rule Reference".Trim() = '')
        then
            exit(DeductionPendingLbl);
        if not GetFrozenBase(Revision, Input."Deduction Basis", FrozenCost) then
            exit(DeductionPendingLbl);
        if (Input."Production Amount" < 0) or (Input."Copies Promotion Amount" < 0) or
           (Input."Production Amount" + Input."Copies Promotion Amount" > FrozenCost)
        then
            exit(DeclaredCostsErr);
        if not IsPercentage(Input."Copies Promotion Cap %") or
           not IsPercentage(Input."Intensity %") or (Input."Intensity Basis Amount" < 0)
        then
            exit(ParametersErr);
        if AidIssue <> '' then
            exit(AidIssue);

        CopiesCap := PercentageAmount(Input."Production Amount", Input."Copies Promotion Cap %");
        AdmittedCopies := LowerAmount(Input."Copies Promotion Amount", CopiesCap);
        DeductionBase := AtLeastZero(Input."Production Amount" + AdmittedCopies - DeductionAid);
        Band.ReadIsolation := IsolationLevel::ReadCommitted;
        Band.SetRange("Project Id", Input."Project Id");
        Band.SetRange("Revision No.", Input."Revision No.");
        BandIssue := CalculateBands(Band, DeductionBase, GrossDeduction);
        if BandIssue <> '' then
            exit(BandIssue);

        IntensityLimit := PercentageAmount(Input."Intensity Basis Amount", Input."Intensity %");
        IntensityRoom := AtLeastZero(IntensityLimit - IntensityAid);
        Estimate := LowerAmount(GrossDeduction, IntensityRoom);
    end;

    local procedure CalculateBands(var Band: Record "BP Cost Close Indicator Band"; BaseAmount: Decimal; var Deduction: Decimal): Text
    var
        PreviousBound: Decimal;
        Slice: Decimal;
        Total: Decimal;
        HasOpenEnd: Boolean;
    begin
        if Band.FindSet() then
            repeat
                if HasOpenEnd then
                    exit(OpenBandLastLbl);
                if not Band.Declared or not IsPercentage(Band."Rate %") then
                    exit(StrSubstNo(BandPendingLbl, Band."Line No."));
                if Band."Open End" then begin
                    if Band."Upper Bound" <> 0 then
                        exit(OpenBandBoundLbl);
                    Slice := AtLeastZero(BaseAmount - PreviousBound);
                    HasOpenEnd := true;
                end else begin
                    if Band."Upper Bound" <= PreviousBound then
                        exit(AscendingBandsLbl);
                    Slice := AtLeastZero(LowerAmount(BaseAmount, Band."Upper Bound") - PreviousBound);
                    PreviousBound := Band."Upper Bound";
                end;
                Total += Slice * Band."Rate %" / 100;
            until Band.Next() = 0;
        if not HasOpenEnd then
            exit(OpenBandMissingLbl);
        Deduction := Round(Total, 0.01);
    end;

    local procedure CheckScope(Revision: Record "BP Cost Close Revision"; Input: Record "BP Cost Close Indicator Input")
    begin
        if (Revision."Frozen At" = 0DT) or (Revision."Project Id" <> Input."Project Id") or
           (Revision."Revision No." <> Input."Revision No.")
        then
            Error(ScopeErr);
    end;

    local procedure GetFrozenBase(Revision: Record "BP Cost Close Revision"; Basis: Option Unspecified,Posted,Supported,Eligible; var Amount: Decimal): Boolean
    begin
        case Basis of
            Basis::Posted:
                Amount := Revision."Posted Cost (LCY)";
            Basis::Supported:
                Amount := Revision."Supported Cost (LCY)";
            Basis::Eligible:
                Amount := Revision."Eligible Cost (LCY)";
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure IsPercentage(Value: Decimal): Boolean
    begin
        exit((Value >= 0) and (Value <= 100));
    end;

    local procedure PercentageAmount(Amount: Decimal; Percentage: Decimal): Decimal
    begin
        exit(Round(Amount * Percentage / 100, 0.01));
    end;

    local procedure AtLeastZero(Amount: Decimal): Decimal
    begin
        if Amount > 0 then
            exit(Amount);
        exit(0);
    end;

    local procedure LowerAmount(FirstAmount: Decimal; SecondAmount: Decimal): Decimal
    begin
        if FirstAmount < SecondAmount then
            exit(FirstAmount);
        exit(SecondAmount);
    end;

    var
        MissingRevisionErr: Label 'Selecciona una revisión congelada existente.';
        ScopeErr: Label 'Las declaraciones no corresponden a la revisión congelada seleccionada.';
        SpainPendingLbl: Label 'Pendiente: declara el importe en España, la referencia y la base congelada.';
        SpainBaseErr: Label 'Sin porcentaje: la base congelada del gasto en España debe ser positiva.';
        SpainAmountErr: Label 'Sin porcentaje: el gasto en España declarado debe estar entre cero y la base congelada.';
        AidsPendingLbl: Label 'Pendiente: completa la declaración de ayudas y su referencia, incluso si no hay ayudas.';
        AidsEmptyLbl: Label 'Pendiente: el detalle de ayudas se ha declarado completo, pero no contiene ninguna línea.';
        AidsConflictLbl: Label 'Incoherencia: se ha declarado que no hay ayudas, pero existen líneas de ayuda.';
        AidLinePendingLbl: Label 'Pendiente: completa y declara el importe, la imputación y las referencias de la ayuda %1.', Comment = '%1 = código de la ayuda';
        ProducerPendingLbl: Label 'Pendiente: elige la base congelada de la inversión.';
        ProducerBaseErr: Label 'Sin estimación: la base congelada de la inversión es negativa.';
        DeductionPendingLbl: Label 'Pendiente: declara el desglose de costes, la base de contraste y los parámetros de deducción e intensidad con sus referencias.';
        DeclaredCostsErr: Label 'Sin estimación: declara importes de producción, copias y promoción no negativos y sin superar en conjunto la base de contraste.';
        ParametersErr: Label 'Sin estimación: revisa los porcentajes y el importe de la base de intensidad.';
        OpenBandLastLbl: Label 'Sin estimación: el tramo sin límite superior debe ser el último.';
        BandPendingLbl: Label 'Pendiente: revisa y declara el límite y el porcentaje del tramo en la línea %1.', Comment = '%1 = número de línea';
        OpenBandBoundLbl: Label 'Sin estimación: el tramo sin límite superior no debe tener un límite acumulado.';
        AscendingBandsLbl: Label 'Sin estimación: los límites acumulados deben ser positivos y estrictamente crecientes.';
        OpenBandMissingLbl: Label 'Pendiente: configura un último tramo sin límite superior, incluso si su porcentaje es cero.';
}
