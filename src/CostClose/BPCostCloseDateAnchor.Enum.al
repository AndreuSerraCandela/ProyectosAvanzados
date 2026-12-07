namespace MaybeCloud.BePremiere.CostClose;

enum 50430 "BP Cost Close Date Anchor"
{
    Access = Internal;
    Extensible = false;

    value(0; None) { Caption = 'Sin límite'; }
    value(1; "Shooting Start") { Caption = 'Inicio de rodaje'; }
    value(2; "Shooting End") { Caption = 'Fin de rodaje'; }
    value(3; Classification) { Caption = 'Solicitud de calificación'; }
}
