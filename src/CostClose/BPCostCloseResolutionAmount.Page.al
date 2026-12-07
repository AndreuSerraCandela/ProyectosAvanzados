namespace MaybeCloud.BePremiere.CostClose;

page 50437 "BP Cost Close Resolution Amt."
{
    Caption = 'Registrar importe de la resolución';
    PageType = StandardDialog;
    ApplicationArea = Jobs;

    layout
    {
        area(Content)
        {
            field(Partida; Partida)
            {
                Caption = 'Partida de la revisión presentada';
                ToolTip = 'Identifica el capítulo y la partida de la revisión congelada.';
                Editable = false;
            }
            field(AmountText; AmountText)
            {
                Caption = 'Coste reconocido (DL)';
                ToolTip = 'Introduce el importe en moneda local con el signo que indica la resolución. Escribe 0 solo si la resolución confirma que no reconoce coste para esa partida.';
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction <> Action::OK then
            exit(true);
        if (AmountText.Trim() = '') or not Evaluate(Amount, AmountText.Trim()) then
            Error(AmountRequiredErr);
        exit(true);
    end;

    internal procedure SetPartida(Total: Record "BP Cost Close Revision Total"; ExistingAmount: Text)
    begin
        Partida := StrSubstNo(PartidaLbl, Total."Chapter Code", Total."Item Code", Total.Description);
        AmountText := CopyStr(ExistingAmount, 1, MaxStrLen(AmountText));
    end;

    internal procedure GetAmount(): Decimal
    begin
        exit(Amount);
    end;

    var
        Partida: Text;
        AmountText: Text[50];
        Amount: Decimal;
        PartidaLbl: Label '%1 / %2 — %3', Comment = '%1 = capítulo; %2 = partida; %3 = descripción';
        AmountRequiredErr: Label 'Introduce un importe numérico en moneda local tal como figura en la resolución, incluido el cero si corresponde.';
}
