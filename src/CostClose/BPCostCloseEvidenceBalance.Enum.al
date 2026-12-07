namespace MaybeCloud.BePremiere.CostClose;

enum 50411 "BP Cost Close Evidence Balance"
{
    Access = Internal;
    Extensible = false;

    value(0; Unknown) { Caption = 'Saldo no determinado'; }
    value(1; Outstanding) { Caption = 'Con saldo pendiente'; }
    value(2; "No Outstanding Balance") { Caption = 'Sin saldo pendiente'; }
}
