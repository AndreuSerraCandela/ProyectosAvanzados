namespace MaybeCloud.BePremiere.CostClose;

enum 50410 "BP Cost Close Evidence Source"
{
    Access = Internal;
    Extensible = false;

    value(0; Unlinked) { Caption = 'Sin vínculo contable confirmado'; }
    value(1; Purchase) { Caption = 'Compra'; }
    value(2; Payroll) { Caption = 'Nómina'; }
    value(3; "Social Security") { Caption = 'Seguridad Social'; }
    value(4; Employee) { Caption = 'Otro movimiento de empleado'; }
    value(5; "Unconfirmed Employee") { Caption = 'Vínculo de empleado no confirmado'; }
    value(6; Conflict) { Caption = 'Vínculos contables en conflicto'; }
    value(7; Withholding) { Caption = 'Retención de nómina'; }
}
