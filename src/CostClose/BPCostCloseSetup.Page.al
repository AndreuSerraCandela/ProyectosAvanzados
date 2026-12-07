namespace MaybeCloud.BePremiere.CostClose;

page 50400 "BP Cost Close Setup"
{
    Caption = 'Configuración de liquidación de coste de BePremiere';
    PageType = Card;
    SourceTable = "BP Cost Close Setup";
    SourceTableView = where("Primary Key" = const(''));
    ApplicationArea = Jobs;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Indica si la liquidación de coste está disponible en esta empresa.';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Rec.Get() then
            exit;

        Rec.LockTable();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
