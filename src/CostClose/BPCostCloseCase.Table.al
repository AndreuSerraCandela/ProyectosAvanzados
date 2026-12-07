namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;

table 50401 "BP Cost Close Case"
{
    Caption = 'Expediente de liquidación de coste de BePremiere';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; "Project Id"; Guid)
        {
            Caption = 'Id. de proyecto';
            DataClassification = SystemMetadata;
            TableRelation = Job.SystemId;
        }
        field(2; "Project No."; Code[20])
        {
            Caption = 'N.º de proyecto';
            FieldClass = FlowField;
            CalcFormula = lookup(Job."No." where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(3; "Project Description"; Text[100])
        {
            Caption = 'Descripción del proyecto';
            FieldClass = FlowField;
            CalcFormula = lookup(Job.Description where(SystemId = field("Project Id")));
            Editable = false;
        }
        field(4; "Cut-off Date"; Date)
        {
            Caption = 'Fecha de corte del coste';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                TestField("Cut-off Date");
            end;
        }
        field(5; "Workflow State"; Enum "BP Cost Close Workflow State")
        {
            Caption = 'Estado';
            Editable = false;
        }
        field(6; "Closing Date"; Date)
        {
            Caption = 'Fecha de inicio del cierre';
            Editable = false;
        }
        field(7; "Sent to Auditor Date"; Date)
        {
            Caption = 'Fecha de envío al auditor';
            Editable = false;
        }
        field(8; "Auditor Revision No."; Integer)
        {
            Caption = 'N.º revisión enviada al auditor';
            Editable = false;
        }
        field(9; "Submitted Date"; Date)
        {
            Caption = 'Fecha de presentación';
            Editable = false;
        }
        field(10; "Submitted Revision No."; Integer)
        {
            Caption = 'N.º revisión presentada';
            Editable = false;
        }
        field(11; "Resolution Date"; Date)
        {
            Caption = 'Fecha de resolución';
            Editable = false;
        }
        field(12; "Recognized Cost (LCY)"; Decimal)
        {
            Caption = 'Coste reconocido (DL)';
            AutoFormatType = 1;
            Editable = false;
        }
        field(13; "Recognized Investment (LCY)"; Decimal)
        {
            Caption = 'Inversión reconocida (DL)';
            AutoFormatType = 1;
            Editable = false;
        }
        field(14; "Shooting Start Date"; Date) { Caption = 'Fecha de inicio del rodaje'; }
        field(15; "Shooting End Date"; Date) { Caption = 'Fecha de fin del rodaje'; }
        field(16; "Classification Date"; Date) { Caption = 'Fecha de calificación'; }
        field(17; "Nationality Date"; Date) { Caption = 'Fecha de nacionalidad'; }
        field(18; "Deadline Start Date"; Date) { Caption = 'Fecha base del plazo'; }
        field(19; "Deadline Formula"; DateFormula) { Caption = 'Fórmula de plazo'; }
        field(20; "Deadline Reference"; Text[250]) { Caption = 'Referencia del plazo'; }
        field(21; "Classification Request Date"; Date) { Caption = 'Fecha de solicitud de calificación'; }
        field(22; "Deadline Warning Days"; Integer)
        {
            Caption = 'Días de aviso antes del plazo';
            MinValue = 0;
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
        TestField("Workflow State", "Workflow State"::Open);
        CheckWorkflowFields();
    end;

    trigger OnModify()
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        PreviousCase: Record "BP Cost Close Case";
    begin
        CostClose.CheckEnabled();
        TestField("Cut-off Date");
        if ("Shooting Start Date" <> 0D) and ("Shooting End Date" <> 0D) then
            CheckDateOrder("Shooting Start Date", "Shooting End Date");
        PreviousCase.ReadIsolation := IsolationLevel::UpdLock;
        PreviousCase.Get("Project Id");
        CheckWorkflowAdvance(PreviousCase);
        CheckWorkflowFields();
    end;

    trigger OnRename()
    begin
        Error(CannotChangeProjectErr);
    end;

    procedure GetDeadlineDate(): Date
    begin
        if ("Deadline Start Date" = 0D) or (Format("Deadline Formula") = '') or ("Deadline Reference".Trim() = '') then
            exit(0D);
        exit(CalcDate("Deadline Formula", "Deadline Start Date"));
    end;

    procedure IsPresentationDeadlineAlert(AlertDate: Date): Boolean
    var
        Deadline: Date;
    begin
        if ("Workflow State" in ["Workflow State"::Submitted, "Workflow State"::Resolved]) or (AlertDate = 0D) then
            exit(false);
        Deadline := GetDeadlineDate();
        if Deadline = 0D then
            exit(false);
        exit(Deadline - AlertDate <= "Deadline Warning Days");
    end;

    local procedure CheckWorkflowAdvance(PreviousCase: Record "BP Cost Close Case")
    begin
        if ("Workflow State" <> PreviousCase."Workflow State") and
           ("Workflow State".AsInteger() <> PreviousCase."Workflow State".AsInteger() + 1)
        then
            Error(InvalidTransitionErr);

        if ((PreviousCase."Workflow State".AsInteger() >= "Workflow State"::Closing.AsInteger()) and
            ("Closing Date" <> PreviousCase."Closing Date")) or
           ((PreviousCase."Workflow State".AsInteger() >= "Workflow State"::"Sent to Auditor".AsInteger()) and
            (("Sent to Auditor Date" <> PreviousCase."Sent to Auditor Date") or ("Auditor Revision No." <> PreviousCase."Auditor Revision No."))) or
           ((PreviousCase."Workflow State".AsInteger() >= "Workflow State"::Submitted.AsInteger()) and
            (("Submitted Date" <> PreviousCase."Submitted Date") or ("Submitted Revision No." <> PreviousCase."Submitted Revision No."))) or
           ((PreviousCase."Workflow State" = "Workflow State"::Resolved) and
            (("Resolution Date" <> PreviousCase."Resolution Date") or ("Recognized Cost (LCY)" <> PreviousCase."Recognized Cost (LCY)") or
             ("Recognized Investment (LCY)" <> PreviousCase."Recognized Investment (LCY)")))
        then
            Error(ClosedMilestoneErr);
    end;

    local procedure CheckWorkflowFields()
    var
        Revision: Record "BP Cost Close Revision";
    begin
        if "Workflow State".AsInteger() >= "Workflow State"::Closing.AsInteger() then
            TestField("Closing Date")
        else
            TestField("Closing Date", 0D);

        if "Workflow State".AsInteger() >= "Workflow State"::"Sent to Auditor".AsInteger() then begin
            TestField("Sent to Auditor Date");
            CheckDateOrder("Closing Date", "Sent to Auditor Date");
            Revision.Get("Project Id", "Auditor Revision No.");
        end else begin
            TestField("Sent to Auditor Date", 0D);
            TestField("Auditor Revision No.", 0);
        end;

        if "Workflow State".AsInteger() >= "Workflow State"::Submitted.AsInteger() then begin
            TestField("Submitted Date");
            CheckDateOrder("Sent to Auditor Date", "Submitted Date");
            Revision.Get("Project Id", "Submitted Revision No.");
            if "Submitted Revision No." < "Auditor Revision No." then
                Error(OlderRevisionErr);
        end else begin
            TestField("Submitted Date", 0D);
            TestField("Submitted Revision No.", 0);
        end;

        if "Workflow State" = "Workflow State"::Resolved then begin
            TestField("Resolution Date");
            CheckDateOrder("Submitted Date", "Resolution Date");
            if ("Recognized Cost (LCY)" < 0) or ("Recognized Investment (LCY)" < 0) then
                Error(NegativeResolutionErr);
        end else begin
            TestField("Resolution Date", 0D);
            TestField("Recognized Cost (LCY)", 0);
            TestField("Recognized Investment (LCY)", 0);
        end;
    end;

    local procedure CheckDateOrder(FirstDate: Date; LastDate: Date)
    begin
        if LastDate < FirstDate then
            Error(DateOrderErr, LastDate, FirstDate);
    end;

    var
        ProjectNotFoundErr: Label 'Ya no existe el proyecto vinculado al expediente de liquidación de coste.';
        CannotChangeProjectErr: Label 'No se puede cambiar el proyecto de un expediente de liquidación de coste.';
        InvalidTransitionErr: Label 'No se puede omitir ni retroceder un estado del expediente.';
        ClosedMilestoneErr: Label 'No se puede cambiar un hito de cierre ya registrado.';
        DateOrderErr: Label 'La fecha %1 no puede ser anterior a %2.', Comment = '%1 = fecha posterior; %2 = fecha anterior';
        OlderRevisionErr: Label 'La revisión presentada no puede ser anterior a la enviada al auditor.';
        NegativeResolutionErr: Label 'El coste y la inversión reconocidos no pueden ser negativos.';
}
