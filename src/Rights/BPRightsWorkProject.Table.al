namespace MaybeCloud.BePremiere.Rights;

using Microsoft.Projects.Project.Job;

table 50462 "BP Rights Work Project"
{
    Caption = 'Rights work project link', Comment = 'es-ES: Vínculo entre obra y proyecto';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; "Work No."; Code[20])
        {
            Caption = 'Work no.', Comment = 'es-ES: N.º de obra';
            DataClassification = CustomerContent;
            TableRelation = "BP Rights Work"."No.";
        }
        field(2; "Project Id"; Guid)
        {
            Caption = 'Project ID', Comment = 'es-ES: ID de proyecto';
            DataClassification = SystemMetadata;
            TableRelation = Job.SystemId;
        }
        field(3; "Project No."; Code[20])
        {
            Caption = 'Project no.', Comment = 'es-ES: N.º de proyecto';
            FieldClass = FlowField;
            CalcFormula = lookup(Job."No." where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(4; "Project Description"; Text[100])
        {
            Caption = 'Project description', Comment = 'es-ES: Descripción del proyecto';
            FieldClass = FlowField;
            CalcFormula = lookup(Job.Description where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(5; "Work Title"; Text[150])
        {
            Caption = 'Work title', Comment = 'es-ES: Título de la obra';
            FieldClass = FlowField;
            CalcFormula = lookup("BP Rights Work".Title where("No." = field("Work No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Work No.", "Project Id") { Clustered = true; }
        key(Project; "Project Id", "Work No.") { }
    }

    trigger OnInsert()
    var
        Work: Record "BP Rights Work";
        Project: Record Job;
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
        TestField("Work No.");
        Work.ReadIsolation := IsolationLevel::UpdLock;
        Work.Get("Work No.");
        if not Project.GetBySystemId("Project Id") then
            Error(MissingProjectErr);
    end;

    trigger OnDelete()
    var
        Rights: Codeunit "BP Rights Mgt.";
    begin
        Rights.CheckEnabled();
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    var
        MissingProjectErr: Label 'The project no longer exists.', Comment = 'es-ES: El proyecto ya no existe.';
        RenameErr: Label 'Remove the link and create a new one instead.', Comment = 'es-ES: Quita el vínculo y crea uno nuevo.';
}
