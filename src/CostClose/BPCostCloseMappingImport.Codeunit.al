namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Job;
using System.Utilities;

codeunit 50401 "BP Cost Close Mapping Import"
{
    Access = Internal;
    Permissions = tabledata "Job Task" = m, tabledata "BP Cost Close Item" = i;

    procedure Import(ProjectNo: Code[20])
    var
        CostClose: Codeunit "BP Cost Close Mgt.";
        TempBlob: Codeunit "Temp Blob";
        Upload: InStream;
        Input: InStream;
        Output: OutStream;
        Changed: Integer;
        Unchanged: Integer;
    begin
        CostClose.CheckEnabled();
        if not UploadIntoStream(FileFilterLbl, Upload) then
            exit;

        TempBlob.CreateOutStream(Output);
        CopyStream(Output, Upload);
        TempBlob.CreateInStream(Input, TextEncoding::UTF8);
        ApplyMappings(ProjectNo, Input, Changed, Unchanged);
        Message(ImportedMsg, Changed, Unchanged);
    end;

    internal procedure ApplyMappings(ProjectNo: Code[20]; var Input: InStream; var Changed: Integer; var Unchanged: Integer)
    var
        Task: Record "Job Task";
        Item: Record "BP Cost Close Item";
        CostClose: Codeunit "BP Cost Close Mgt.";
        SeenTasks: List of [Code[20]];
        Parts: List of [Text];
        Line: Text;
        TaskNo: Code[20];
        ChapterCode: Code[20];
        ItemCode: Code[20];
        RowNo: Integer;
        Tab: Char;
    begin
        CostClose.CheckEnabled();
        Clear(Changed);
        Clear(Unchanged);
        Tab := 9;
        if (Input.ReadText(Line) = 0) or (Line <> Header(Format(Tab))) then
            Error(HeaderErr);

        Item.LockTable();
        Task.LockTable();
        RowNo := 1;
        while not Input.EOS() do begin
            Input.ReadText(Line);
            RowNo += 1;
            if Line.Trim() <> '' then begin
                Parts := Line.Split(Format(Tab));
                CheckRow(Parts, ProjectNo, RowNo);
                TaskNo := CopyStr(Parts.Get(2).Trim(), 1, MaxStrLen(TaskNo));
                ChapterCode := CopyStr(Parts.Get(3).Trim(), 1, MaxStrLen(ChapterCode));
                ItemCode := CopyStr(Parts.Get(4).Trim(), 1, MaxStrLen(ItemCode));

                if SeenTasks.Contains(TaskNo) then
                    Error(DuplicateTaskErr, RowNo, TaskNo);
                SeenTasks.Add(TaskNo);
                if not Task.Get(ProjectNo, TaskNo) or (Task."Job Task Type" <> Task."Job Task Type"::Posting) then
                    Error(InvalidTaskErr, RowNo, TaskNo, ProjectNo);
                if (Task."BP Cost Chapter Code" = ChapterCode) and (Task."BP Cost Item Code" = ItemCode) then begin
                    EnsureItem(Item, ChapterCode, ItemCode, Parts.Get(5).Trim());
                    Unchanged += 1;
                end else begin
                    if (Task."BP Cost Chapter Code" <> '') or (Task."BP Cost Item Code" <> '') then
                        Error(MappingExistsErr, RowNo, TaskNo);
                    EnsureItem(Item, ChapterCode, ItemCode, Parts.Get(5).Trim());
                    Task."BP Cost Chapter Code" := ChapterCode;
                    Task."BP Cost Item Code" := ItemCode;
                    Task.Modify(true);
                    Changed += 1;
                end;
            end;
        end;

        if SeenTasks.Count() = 0 then
            Error(EmptyErr);
    end;

    local procedure CheckRow(Parts: List of [Text]; ProjectNo: Code[20]; RowNo: Integer)
    var
        Task: Record "Job Task";
        Item: Record "BP Cost Close Item";
    begin
        if Parts.Count() <> 5 then
            Error(InvalidRowErr, RowNo);
        if (Parts.Get(1).Trim() <> ProjectNo) or
           not ValidLength(Parts.Get(2).Trim(), MaxStrLen(Task."Job Task No.")) or
           not ValidLength(Parts.Get(3).Trim(), MaxStrLen(Item."Chapter Code")) or
           not ValidLength(Parts.Get(4).Trim(), MaxStrLen(Item."Item Code")) or
           not ValidLength(Parts.Get(5).Trim(), MaxStrLen(Item.Description))
        then
            Error(InvalidRowErr, RowNo);
    end;

    local procedure Header(Separator: Text): Text
    begin
        exit(StrSubstNo(HeaderLbl, Separator));
    end;

    local procedure ValidLength(Value: Text; MaxLength: Integer): Boolean
    begin
        exit((StrLen(Value) > 0) and (StrLen(Value) <= MaxLength));
    end;

    local procedure EnsureItem(var Item: Record "BP Cost Close Item"; ChapterCode: Code[20]; ItemCode: Code[20]; Description: Text)
    begin
        if Item.Get(ChapterCode, ItemCode) then
            exit;
        Item.Init();
        Item."Chapter Code" := ChapterCode;
        Item."Item Code" := ItemCode;
        Item.Description := CopyStr(Description, 1, MaxStrLen(Item.Description));
        Item.Insert(true);
    end;

    var
        FileFilterLbl: Label 'Equivalencias (*.tsv;*.txt)|*.tsv;*.txt';
        HeaderLbl: Label 'Proyecto%1Tarea%1Capítulo%1Partida%1Descripción', Locked = true, Comment = '%1 = tabulador';
        HeaderErr: Label 'La primera fila del fichero debe contener Proyecto, Tarea, Capítulo, Partida y Descripción, separados por tabuladores (UTF-8).';
        InvalidRowErr: Label 'Fila %1: revisa las cinco columnas y comprueba que Proyecto coincide con el expediente.', Comment = '%1 = número de fila';
        DuplicateTaskErr: Label 'Fila %1: la tarea %2 aparece más de una vez.', Comment = '%1 = número de fila, %2 = número de tarea';
        InvalidTaskErr: Label 'Fila %1: %2 no es una tarea de registro del proyecto %3.', Comment = '%1 = número de fila, %2 = número de tarea, %3 = número de proyecto';
        MappingExistsErr: Label 'Fila %1: la tarea %2 ya tiene otra equivalencia. Revísala en la lista antes de importar.', Comment = '%1 = número de fila, %2 = número de tarea';
        EmptyErr: Label 'El fichero no contiene equivalencias.';
        ImportedMsg: Label 'Equivalencias asignadas: %1. Equivalencias sin cambios: %2.', Comment = '%1 = asignadas, %2 = sin cambios';
}
