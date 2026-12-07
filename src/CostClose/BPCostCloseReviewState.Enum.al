namespace MaybeCloud.BePremiere.CostClose;

enum 50412 "BP Cost Close Review State"
{
    Access = Internal;
    Extensible = false;

    value(0; Pending) { Caption = 'Sin revisión'; }
    value(1; "No Support") { Caption = 'Revisado sin importe respaldado'; }
    value(2; Supported) { Caption = 'Importe respaldado manualmente'; }
    value(3; Excluded) { Caption = 'Excluido'; }
    value(4; "After Cut") { Caption = 'Revisión fuera del corte'; }
}
