namespace MaybeCloud.BePremiere.CostClose;

page 50445 "BP Close Indicator Results"
{
    Caption = 'Indicadores informativos de liquidación';
    PageType = Card;
    ApplicationArea = Jobs;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(Context)
            {
                Caption = 'Revisión congelada';
                field(ProjectNo; Revision."Project No.") { Caption = 'N.º de proyecto'; ToolTip = 'Indica el número de proyecto guardado en la revisión elegida.'; }
                field(RevisionNo; Revision."Revision No.") { Caption = 'N.º de revisión'; ToolTip = 'Indica el número de la revisión elegida, no el de la última disponible.'; }
                field(CutOffDate; Revision."Cut-off Date") { Caption = 'Fecha de corte'; ToolTip = 'Indica la fecha de corte de la revisión elegida.'; }
                field(FrozenCurrency; Revision."Currency Code") { Caption = 'Divisa local'; ToolTip = 'Indica la divisa local guardada en la revisión. Todos los importes se expresan en esa divisa.'; }
                field(CalculatedAt; CalculatedAt)
                {
                    Caption = 'Consulta calculada el';
                    ToolTip = 'Indica cuándo se leyeron las declaraciones. Para incorporar cambios, vuelve a abrir la consulta.';
                }
                field(Scope; ScopeText)
                {
                    Caption = 'Alcance de la consulta';
                    MultiLine = true;
                    ToolTip = 'Describe el carácter informativo de los cálculos.';
                }
            }
            group(Spain)
            {
                Caption = 'Gasto declarado en España';
                field(SpainStatus; SpainStatus) { Caption = 'Estado'; MultiLine = true; ToolTip = 'Indica si se puede calcular el porcentaje y, en caso contrario, el motivo.'; }
                group(SpainAmounts)
                {
                    Caption = 'Importe y base';
                    Visible = SpainReady;
                    field("Spain Basis"; SpainBasisText) { Caption = 'Base congelada del gasto en España'; ToolTip = 'Identifica qué total de la revisión congelada se usa como denominador.'; }
                    field(SpainBase; SpainBase) { Caption = 'Importe de la base congelada (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el denominador exacto del porcentaje.'; }
                    field("Spain Amount"; Input."Spain Amount") { Caption = 'Importe declarado en España (DL)'; ToolTip = 'Muestra el gasto en España declarado. No se calcula a partir de domicilios.'; }
                    field("Spain Reference"; Input."Spain Reference") { Caption = 'Referencia del gasto en España'; ToolTip = 'Identifica la referencia declarada para cotejar el importe.'; }
                    field(SpainPct; SpainPct) { Caption = 'Gasto en España sobre la base (%)'; DecimalPlaces = 2 : 2; ToolTip = 'Divide el gasto declarado en España por la base congelada.'; }
                }
            }
            group(Producer)
            {
                Caption = 'Estimación de inversión del productor';
                field(ProducerStatus; ProducerStatus) { Caption = 'Estado'; MultiLine = true; ToolTip = 'Indica si se puede estimar la inversión y, en caso contrario, el motivo.'; }
                group(InvestmentAmounts)
                {
                    Caption = 'Base e inversión estimada';
                    Visible = ProducerReady;
                    field("Producer Basis"; ProducerBasisText) { Caption = 'Base congelada de la inversión'; ToolTip = 'Identifica qué total congelado se usa como punto de partida.'; }
                    field(ProducerBase; ProducerBase) { Caption = 'Importe de la base congelada (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el total congelado seleccionado antes de ayudas.'; }
                    field(ProducerAid; ProducerAid) { Caption = 'Ayudas imputadas a la inversión (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el total de las ayudas declaradas que se han marcado para este cálculo.'; }
                    field(Investment; Investment) { Caption = 'Inversión estimada del productor (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Resta las ayudas seleccionadas de la base y limita el resultado inferior a cero.'; }
                }
            }
            group(Deduction)
            {
                Caption = 'Estimación informativa de deducción';
                field(DeductionStatus; DeductionStatus) { Caption = 'Estado'; MultiLine = true; ToolTip = 'Indica si se puede estimar la deducción y, en caso contrario, el motivo.'; }
                group(DeductionAmounts)
                {
                    Caption = 'Desglose de la estimación';
                    Visible = DeductionReady;
                    field("Deduction Basis"; DeductionBasisText) { Caption = 'Base congelada de contraste'; ToolTip = 'Identifica qué total congelado se usa para contrastar el desglose declarado.'; }
                    field(FrozenCost; FrozenCost) { Caption = 'Importe de contraste congelado (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el total congelado con el que se ha contrastado la suma de producción, copias y promoción.'; }
                    field("Production Amount"; Input."Production Amount") { Caption = 'Coste declarado de producción (DL)'; ToolTip = 'Muestra el coste de producción declarado, sin copias ni promoción.'; }
                    field("Copies Promotion Amount"; Input."Copies Promotion Amount") { Caption = 'Copias y promoción declaradas (DL)'; ToolTip = 'Muestra el importe declarado de copias y promoción antes del tope.'; }
                    field("Deduction Cost Reference"; Input."Deduction Cost Reference") { Caption = 'Referencia del desglose de costes'; ToolTip = 'Identifica el soporte declarado del desglose de costes.'; }
                    field("Copies Promotion Cap %"; Input."Copies Promotion Cap %") { Caption = 'Tope de copias y promoción (%)'; ToolTip = 'Muestra el porcentaje declarado para calcular el tope sobre el coste de producción.'; }
                    field(CopiesCap; CopiesCap) { Caption = 'Tope de copias y promoción (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Aplica el porcentaje de tope al coste de producción declarado antes de ayudas.'; }
                    field(AdmittedCopies; AdmittedCopies) { Caption = 'Copias y promoción incluidas (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el menor de los importes declarado y tope de copias y promoción.'; }
                    field(DeductionAid; DeductionAid) { Caption = 'Ayudas imputadas a la base (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra las ayudas declaradas que se restan de la base de deducción.'; }
                    field(DeductionBase; DeductionBase) { Caption = 'Base estimada de deducción (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Suma producción y copias y promoción incluidas, resta las ayudas imputadas y no baja de cero.'; }
                    field("Deduction Rule Reference"; Input."Deduction Rule Reference") { Caption = 'Referencia de tramos y porcentajes'; ToolTip = 'Identifica la referencia declarada para los tramos y porcentajes utilizados.'; }
                    field(GrossDeduction; GrossDeduction) { Caption = 'Deducción por tramos antes de intensidad (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Suma el resultado de aplicar a cada parte de la base el porcentaje de su tramo.'; }
                    field("Intensity Basis Amount"; Input."Intensity Basis Amount") { Caption = 'Base de intensidad declarada (DL)'; ToolTip = 'Muestra el importe declarado sobre el que se calcula el límite de intensidad.'; }
                    field("Intensity Reference"; Input."Intensity Reference") { Caption = 'Referencia de la base de intensidad'; ToolTip = 'Identifica el soporte declarado para la base de intensidad.'; }
                    field("Intensity %"; Input."Intensity %") { Caption = 'Intensidad declarada (%)'; ToolTip = 'Muestra el porcentaje de intensidad declarado.'; }
                    field(IntensityLimit; IntensityLimit) { Caption = 'Límite de intensidad (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Aplica el porcentaje de intensidad a su base declarada.'; }
                    field(IntensityAid; IntensityAid) { Caption = 'Ayudas imputadas a intensidad (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra las ayudas declaradas que consumen parte del límite de intensidad.'; }
                    field(IntensityRoom; IntensityRoom) { Caption = 'Margen restante de intensidad (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Resta las ayudas imputadas a intensidad del límite y no baja de cero.'; }
                    field(Estimate; Estimate) { Caption = 'Deducción informativa estimada (DL)'; DecimalPlaces = 2 : 2; ToolTip = 'Muestra el menor de los importes de deducción por tramos y margen restante de intensidad.'; }
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        Indicators: Codeunit "BP Cost Close Indicator Mgt.";
        AidIssue: Text;
    begin
        CostClose.CheckEnabled();
        Indicators.GetRevision(ProjectId, SelectedRevisionNo, Revision);
        Input.ReadIsolation := IsolationLevel::ReadCommitted;
        if not Input.Get(ProjectId, SelectedRevisionNo) then begin
            Input.Init();
            Input."Project Id" := ProjectId;
            Input."Revision No." := SelectedRevisionNo;
        end;

        AidIssue := Indicators.GetAidTotals(Input, ProducerAid, DeductionAid, IntensityAid);
        SpainStatus := Indicators.GetSpain(Revision, Input, SpainBase, SpainPct);
        ProducerStatus := Indicators.GetProducer(Revision, Input, AidIssue, ProducerAid, ProducerBase, Investment);
        DeductionStatus := Indicators.GetDeduction(Revision, Input, AidIssue, DeductionAid, IntensityAid,
            FrozenCost, CopiesCap, AdmittedCopies, DeductionBase, GrossDeduction, IntensityLimit, IntensityRoom, Estimate);

        SpainReady := SpainStatus = '';
        ProducerReady := ProducerStatus = '';
        DeductionReady := DeductionStatus = '';
        if SpainReady then
            SpainStatus := CalculatedLbl;
        if ProducerReady then
            ProducerStatus := CalculatedLbl;
        if DeductionReady then
            DeductionStatus := CalculatedLbl;
        SpainBasisText := GetBasisCaption(Input."Spain Basis");
        ProducerBasisText := GetBasisCaption(Input."Producer Basis");
        DeductionBasisText := GetBasisCaption(Input."Deduction Basis");
        CalculatedAt := CurrentDateTime();
        ScopeText := ScopeLbl;
    end;

    internal procedure SetRevision(NewProjectId: Guid; NewRevisionNo: Integer)
    begin
        ProjectId := NewProjectId;
        SelectedRevisionNo := NewRevisionNo;
    end;

    local procedure GetBasisCaption(Basis: Option Unspecified,Posted,Supported,Eligible): Text
    begin
        case Basis of
            Basis::Posted:
                exit(PostedLbl);
            Basis::Supported:
                exit(SupportedLbl);
            Basis::Eligible:
                exit(EligibleLbl);
        end;
        exit(UnspecifiedLbl);
    end;

    var
        Revision: Record "BP Cost Close Revision";
        Input: Record "BP Cost Close Indicator Input";
        ProjectId: Guid;
        SelectedRevisionNo: Integer;
        CalculatedAt: DateTime;
        ScopeText: Text;
        SpainStatus: Text;
        ProducerStatus: Text;
        DeductionStatus: Text;
        SpainBasisText: Text;
        ProducerBasisText: Text;
        DeductionBasisText: Text;
        SpainReady: Boolean;
        ProducerReady: Boolean;
        DeductionReady: Boolean;
        SpainBase: Decimal;
        SpainPct: Decimal;
        ProducerBase: Decimal;
        ProducerAid: Decimal;
        Investment: Decimal;
        FrozenCost: Decimal;
        CopiesCap: Decimal;
        AdmittedCopies: Decimal;
        DeductionAid: Decimal;
        DeductionBase: Decimal;
        GrossDeduction: Decimal;
        IntensityLimit: Decimal;
        IntensityAid: Decimal;
        IntensityRoom: Decimal;
        Estimate: Decimal;
        PostedLbl: Label 'Coste registrado';
        SupportedLbl: Label 'Coste acreditado';
        EligibleLbl: Label 'Coste computable';
        UnspecifiedLbl: Label 'Sin indicar';
        CalculatedLbl: Label 'Calculado con los datos declarados.';
        ScopeLbl: Label 'Se usan costes de la revisión congelada y declaraciones editables. No es una validación fiscal ni una resolución de coste o inversión.';
}
