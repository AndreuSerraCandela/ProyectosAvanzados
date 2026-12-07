namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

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
    }
}
