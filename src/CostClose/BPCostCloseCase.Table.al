namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

table 50401 "BP Cost Close Case"
{
    Caption = 'BePremiere Cost Close Case';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; "Project Id"; Guid)
        {
            Caption = 'Project ID';
            DataClassification = SystemMetadata;
            TableRelation = Job.SystemId;
        }
        field(2; "Project No."; Code[20])
        {
            Caption = 'Project No.';
            FieldClass = FlowField;
            CalcFormula = lookup(Job."No." where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(3; "Project Description"; Text[100])
        {
            Caption = 'Project Description';
            FieldClass = FlowField;
            CalcFormula = lookup(Job.Description where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(4; "Cut-off Date"; Date)
        {
            Caption = 'Cost Cut-off Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                TestField("Cut-off Date");
            end;
        }
    }

    keys
    {
        key(PK; "Project Id")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        Project: Record Job;
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        if not Project.GetBySystemId("Project Id") then
            Error(ProjectNotFoundErr);
        TestField("Cut-off Date");
    end;

    trigger OnModify()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
    begin
        CostClose.CheckEnabled();
        TestField("Cut-off Date");
    end;

    trigger OnRename()
    begin
        Error(CannotChangeProjectErr);
    end;

    var
        ProjectNotFoundErr: Label 'The project linked to the cost close case no longer exists.';
        CannotChangeProjectErr: Label 'You cannot change the project of a cost close case.';
}
