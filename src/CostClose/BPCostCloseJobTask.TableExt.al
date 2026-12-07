namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;
using Microsoft.Projects.Project.Ledger;

tableextension 50400 "BP Cost Close Job Task" extends "Job Task"
{
    fields
    {
        field(50400; "BP Cost Chapter Code"; Code[20])
        {
            Caption = 'Cód. capítulo de liquidación';
            DataClassification = CustomerContent;
        }
        field(50401; "BP Cost Item Code"; Code[20])
        {
            Caption = 'Cód. partida de liquidación';
            DataClassification = CustomerContent;
        }
        field(50402; "BP Cost Usage Count"; Integer)
        {
            Caption = 'Movimientos de coste al corte';
            FieldClass = FlowField;
            Editable = false;
            CalcFormula = count("Job Ledger Entry" where("Job No." = field("Job No."),
                "Job Task No." = field("Job Task No."), "Entry Type" = const(Usage),
                "Posting Date" = field("Posting Date Filter")));
        }
    }
}
