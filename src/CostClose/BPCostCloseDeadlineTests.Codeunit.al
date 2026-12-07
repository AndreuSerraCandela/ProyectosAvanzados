namespace MaybeCloud.BePremiere.CostClose;

codeunit 50452 "BP Cost Close Deadline Tests"
{
    Subtype = Test;

    [Test]
    procedure DeadlineAlertsUseConfiguredCalendarWindow()
    var
        CostCloseCase: Record "BP Cost Close Case" temporary;
    begin
        CostCloseCase."Deadline Start Date" := 20261201D;
        Evaluate(CostCloseCase."Deadline Formula", '<10D>');
        CostCloseCase."Deadline Warning Days" := 3;
        AssertAlert(false, CostCloseCase.IsPresentationDeadlineAlert(20261211D));
        CostCloseCase."Deadline Reference" := 'PRUEBA · plazo ficticio';
        AssertAlert(false, CostCloseCase.IsPresentationDeadlineAlert(20261207D));
        AssertAlert(true, CostCloseCase.IsPresentationDeadlineAlert(20261208D));
        AssertAlert(true, CostCloseCase.IsPresentationDeadlineAlert(20261211D));
        AssertAlert(true, CostCloseCase.IsPresentationDeadlineAlert(20261212D));
        CostCloseCase."Deadline Warning Days" := 0;
        AssertAlert(false, CostCloseCase.IsPresentationDeadlineAlert(20261210D));
        AssertAlert(true, CostCloseCase.IsPresentationDeadlineAlert(20261211D));
        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::Submitted;
        AssertAlert(false, CostCloseCase.IsPresentationDeadlineAlert(20261212D));
        CostCloseCase."Workflow State" := CostCloseCase."Workflow State"::Resolved;
        AssertAlert(false, CostCloseCase.IsPresentationDeadlineAlert(20261212D));
    end;

    local procedure AssertAlert(Expected: Boolean; Actual: Boolean)
    begin
        if Expected <> Actual then
            Error(UnexpectedAlertErr, Expected, Actual);
    end;

    var
        UnexpectedAlertErr: Label 'Aviso de vencimiento: se esperaba %1 y se obtuvo %2.', Comment = '%1 = valor esperado; %2 = valor obtenido';
}
