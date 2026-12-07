namespace MaybeCloud.BePremiere.CostClose;

using Microsoft.Projects.Project.Ledger;

page 50411 "BP Cost Close Review"
{
    Caption = 'Revisar justificante de coste';
    PageType = StandardDialog;
    ApplicationArea = Jobs;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Context)
            {
                Caption = 'Coste registrado';
                Editable = false;

                field(ProjectEntryNo; Draft."Project Entry No.")
                {
                    Caption = 'N.º movimiento de proyecto';
                    ToolTip = 'Indica el movimiento de proyecto que se está revisando.';
                }
                field(PostedCost; PostedCost)
                {
                    Caption = 'Coste registrado (DL)';
                    AutoFormatType = 1;
                    ToolTip = 'Indica el coste registrado con su signo, en divisa local.';
                }
                field(CutOffDate; CutOffDate)
                {
                    Caption = 'Fecha de corte';
                    ToolTip = 'Indica el último día admitido para la fecha del justificante.';
                }
            }
            group(ManualReview)
            {
                Caption = 'Revisión manual del justificante';

                field(SupportedCost; Draft."Supported Cost (LCY)")
                {
                    Caption = 'Coste respaldado (DL)';
                    AutoFormatType = 1;
                    Editable = CanEditSupportedCost;
                    ToolTip = 'Indica el coste de este movimiento respaldado por el justificante, con el signo original y en divisa local. Un saldo contable cero no justifica el coste.';
                }
                field(EvidenceReference; Draft."Evidence Reference")
                {
                    Caption = 'Referencia del justificante';
                    ToolTip = 'Identifica el justificante comprobado. Es obligatoria si se confirma un importe distinto de cero.';
                }
                field(EvidenceDate; Draft."Evidence Date")
                {
                    Caption = 'Fecha del justificante';
                    ToolTip = 'Indica la fecha del justificante comprobado. Es obligatoria para un importe distinto de cero y no puede superar el corte. Si varios justificantes sustentan el importe, indica la fecha del más reciente.';
                }
                field(Excluded; Draft.Excluded)
                {
                    Caption = 'Excluir';
                    ToolTip = 'Excluye el movimiento de la liquidación, pone el coste respaldado a cero y exige un motivo.';

                    trigger OnValidate()
                    begin
                        if Draft.Excluded then
                            Draft."Supported Cost (LCY)" := 0;
                        RefreshEditability();
                        CurrPage.Update(false);
                    end;
                }
                field(ReviewNote; Draft."Review Note")
                {
                    Caption = 'Nota de revisión';
                    MultiLine = true;
                    ToolTip = 'Describe la revisión manual. Si excluyes el coste, indica aquí el motivo.';
                }
            }
            group(RelationshipReview)
            {
                Caption = 'Proveedor vinculado';

                field(RelatedVendor; Draft."Related Vendor")
                {
                    ToolTip = 'Marca manualmente el movimiento para revisión e indica el motivo o la referencia. Sin marcar no significa que se haya descartado la vinculación. La marca no acredita, limita ni excluye el coste.';

                    trigger OnValidate()
                    begin
                        RefreshEditability();
                        CurrPage.Update(false);
                    end;
                }
                field(RelatedVendorReason; Draft."Related Vendor Reason")
                {
                    Editable = RequiresRelatedVendorReason;
                    ShowMandatory = RequiresRelatedVendorReason;
                    MultiLine = true;
                    ToolTip = 'Indica qué sustenta la marca; esta nota se borra al guardar sin la marca. Si corresponde excluir el coste, usa Excluir y deja el motivo en Nota de revisión.';
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        ProjectEntry: Record "Job Ledger Entry";
    begin
        ReviewExists := EvidenceMgt.LoadReview(CaseProjectId, CutOffDate, ProjectEntryNo, ProjectEntry, Draft);
        PostedCost := ProjectEntry."Total Cost (LCY)";
        RefreshEditability();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction = Action::OK then
            EvidenceMgt.SaveReview(CaseProjectId, CutOffDate, Draft, ReviewExists);
        exit(true);
    end;

    procedure SetSource(ProjectId: Guid; ADate: Date; EntryNo: Integer)
    begin
        CaseProjectId := ProjectId;
        CutOffDate := ADate;
        ProjectEntryNo := EntryNo;
    end;

    local procedure RefreshEditability()
    begin
        CanEditSupportedCost := not Draft.Excluded;
        RequiresRelatedVendorReason := Draft."Related Vendor";
    end;

    var
        Draft: Record "BP Cost Close Review";
        EvidenceMgt: Codeunit "BP Cost Close Evidence Mgt.";
        CaseProjectId: Guid;
        CutOffDate: Date;
        ProjectEntryNo: Integer;
        PostedCost: Decimal;
        ReviewExists: Boolean;
        CanEditSupportedCost: Boolean;
        RequiresRelatedVendorReason: Boolean;
}
