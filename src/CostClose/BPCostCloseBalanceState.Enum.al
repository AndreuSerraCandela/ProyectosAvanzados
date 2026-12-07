namespace MaybeCloud.BePremiere.CostClose;

enum 50400 "BP Cost Close Balance State"
{
    Access = Internal;
    Extensible = false;

    value(0; "Unconfirmed Link")
    {
        Caption = 'Sin vínculo de compra confirmado';
    }
    value(1; Outstanding)
    {
        Caption = 'Con saldo pendiente';
    }
    value(2; "No Outstanding Balance")
    {
        Caption = 'Sin saldo pendiente';
    }
}
