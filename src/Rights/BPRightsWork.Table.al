namespace MaybeCloud.BePremiere.Rights;

using System.Globalization;
using System.Telemetry;

table 50461 "BP Rights Work"
{
    Caption = 'Audiovisual work', Comment = 'es-ES: Obra audiovisual';
    DataClassification = CustomerContent;
    Access = Internal;
    LookupPageId = "BP Rights Works";
    DrillDownPageId = "BP Rights Works";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.', Comment = 'es-ES: N.º';
            DataClassification = CustomerContent;
        }
        field(2; Title; Text[150])
        {
            Caption = 'Title', Comment = 'es-ES: Título';
            DataClassification = CustomerContent;
        }
        field(3; Kind; Enum "BP Rights Work Kind")
        {
            Caption = 'Format', Comment = 'es-ES: Formato';
            DataClassification = CustomerContent;
        }
        field(4; "Parent Work No."; Code[20])
        {
            Caption = 'Parent work', Comment = 'es-ES: Obra superior';
            DataClassification = CustomerContent;
            TableRelation = if (Kind = const(Season)) "BP Rights Work"."No." where(Kind = const(Series))
                            else if (Kind = const(Episode)) "BP Rights Work"."No." where(Kind = const(Season));
        }
        field(5; "Original Language Code"; Code[10])
        {
            Caption = 'Primary original language', Comment = 'es-ES: Idioma original principal';
            DataClassification = CustomerContent;
            TableRelation = Language.Code;
        }
        field(6; "Duration Minutes"; Integer)
        {
            Caption = 'Duration (minutes)', Comment = 'es-ES: Duración (minutos)';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(7; "Premiere Date"; Date)
        {
            Caption = 'Actual premiere date', Comment = 'es-ES: Fecha efectiva de estreno';
            DataClassification = CustomerContent;
        }
        field(8; "Nationality Certificate Date"; Date)
        {
            Caption = 'Nationality certificate date', Comment = 'es-ES: Fecha del certificado de nacionalidad';
            DataClassification = CustomerContent;
        }
        field(9; Classification; Text[80])
        {
            Caption = 'Rating', Comment = 'es-ES: Calificación';
            DataClassification = CustomerContent;
        }
        field(10; Documentary; Boolean)
        {
            Caption = 'Documentary', Comment = 'es-ES: Documental';
            DataClassification = CustomerContent;
        }
        field(11; Animation; Boolean)
        {
            Caption = 'Animation', Comment = 'es-ES: Animación';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(Parent; "Parent Work No.", "No.") { }
    }

    trigger OnInsert()
    var
        Rights: Codeunit "BP Rights Mgt.";
        FeatureTelemetry: Codeunit "Feature Telemetry";
    begin
        Rights.CheckEnabled();
        CheckDefinition();
        FeatureTelemetry.LogUsage('0000PBR', 'BePremiere Rights', 'Work Created');
    end;

    trigger OnModify()
    var
        Rights: Codeunit "BP Rights Mgt.";
        StoredWork: Record "BP Rights Work";
        Child: Record "BP Rights Work";
    begin
        Rights.CheckEnabled();
        StoredWork.ReadIsolation := IsolationLevel::UpdLock;
        StoredWork.Get("No.");
        CheckDefinition();
        if Kind <> StoredWork.Kind then begin
            Child.ReadIsolation := IsolationLevel::UpdLock;
            Child.SetRange("Parent Work No.", "No.");
            if not Child.IsEmpty() then
                Error(ChildrenErr);
        end;
        if "Premiere Date" <> StoredWork."Premiere Date" then
            Rights.NotifyPremiereDateChanged(SystemId, StoredWork."Premiere Date", "Premiere Date");
    end;

    trigger OnDelete()
    var
        Rights: Codeunit "BP Rights Mgt.";
        StoredWork: Record "BP Rights Work";
        Child: Record "BP Rights Work";
        WorkProject: Record "BP Rights Work Project";
    begin
        Rights.CheckEnabled();
        StoredWork.ReadIsolation := IsolationLevel::UpdLock;
        StoredWork.Get("No.");
        Child.SetRange("Parent Work No.", "No.");
        if not Child.IsEmpty() then
            Error(ChildrenErr);
        WorkProject.SetRange("Work No.", "No.");
        if not WorkProject.IsEmpty() then
            Error(LinkedProjectsErr);
    end;

    trigger OnRename()
    begin
        Error(RenameErr);
    end;

    internal procedure CheckDefinition()
    var
        Parent: Record "BP Rights Work";
    begin
        TestField("No.");
        if Title.Trim() = '' then
            Error(TitleErr);
        if Kind = Kind::Unspecified then
            Error(KindErr);
        if "Duration Minutes" < 0 then
            Error(DurationErr);
        case Kind of
            Kind::Season, Kind::Episode:
                begin
                    TestField("Parent Work No.");
                    Parent.ReadIsolation := IsolationLevel::UpdLock;
                    if ("Parent Work No." = "No.") or not Parent.Get("Parent Work No.") then
                        Error(ParentErr);
                    if ((Kind = Kind::Season) and (Parent.Kind <> Parent.Kind::Series)) or
                       ((Kind = Kind::Episode) and (Parent.Kind <> Parent.Kind::Season))
                    then
                        Error(ParentErr);
                end;
            else
                TestField("Parent Work No.", '');
        end;
    end;

    var
        TitleErr: Label 'Enter a title for the work.', Comment = 'es-ES: Indica el título de la obra.';
        KindErr: Label 'Select the format of the work.', Comment = 'es-ES: Selecciona el formato de la obra.';
        DurationErr: Label 'Duration cannot be negative.', Comment = 'es-ES: La duración no puede ser negativa.';
        ParentErr: Label 'A season must belong to a series and an episode to a season.', Comment = 'es-ES: Una temporada debe pertenecer a una serie y un episodio a una temporada.';
        ChildrenErr: Label 'The work has seasons or episodes. Remove or move them first.', Comment = 'es-ES: La obra tiene temporadas o episodios. Elimínalos o trasládalos primero.';
        LinkedProjectsErr: Label 'Remove the project links before deleting the work.', Comment = 'es-ES: Quita los vínculos a proyectos antes de eliminar la obra.';
        RenameErr: Label 'The work number cannot be changed.', Comment = 'es-ES: No se puede cambiar el número de la obra.';
}
