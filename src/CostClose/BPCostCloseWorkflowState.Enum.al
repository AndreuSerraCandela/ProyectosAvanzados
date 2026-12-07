namespace MaybeCloud.BePremiere.CostClose;

enum 50420 "BP Cost Close Workflow State"
{
    Access = Internal;
    Extensible = false;
    Caption = 'Estado del expediente de liquidación';

    value(0; Open) { Caption = 'Abierta'; }
    value(1; Closing) { Caption = 'En cierre'; }
    value(2; "Sent to Auditor") { Caption = 'Enviada al auditor'; }
    value(3; Submitted) { Caption = 'Presentada'; }
    value(4; Resolved) { Caption = 'Resuelta'; }
}
