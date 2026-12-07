namespace MaybeCloud.BePremiere.CostClose;

table 50438 "BP Cost Close Indicator Input"
{
    Access = Internal;
    Caption = 'Declaraciones de indicadores de liquidación';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Project Id"; Guid) { Caption = 'Id. de proyecto'; Editable = false; }
        field(2; "Revision No."; Integer)
        {
            Caption = 'N.º de revisión';
            Editable = false;
            TableRelation = "BP Cost Close Revision"."Revision No." where("Project Id" = field("Project Id"));
        }
        field(10; "Spain Basis"; Option)
        {
            Caption = 'Base congelada del gasto en España';
            OptionMembers = Unspecified,Posted,Supported,Eligible;
            OptionCaption = 'Sin indicar,Coste registrado,Coste acreditado,Coste computable';
        }
        field(11; "Spain Amount"; Decimal)
        {
            Caption = 'Importe declarado en España (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(12; "Spain Reference"; Text[250]) { Caption = 'Referencia del gasto en España'; }
        field(13; "Spain Declared"; Boolean) { Caption = 'Gasto en España declarado'; }
        field(20; "Producer Basis"; Option)
        {
            Caption = 'Base congelada de la inversión';
            OptionMembers = Unspecified,Posted,Supported,Eligible;
            OptionCaption = 'Sin indicar,Coste registrado,Coste acreditado,Coste computable';
        }
        field(21; "Aid Declaration"; Option)
        {
            Caption = 'Declaración de ayudas';
            OptionMembers = Pending,None,Listed;
            OptionCaption = 'Pendiente,Sin ayudas,Detalle completo';
        }
        field(22; "Aid Reference"; Text[250]) { Caption = 'Referencia de la declaración de ayudas'; }
        field(30; "Deduction Basis"; Option)
        {
            Caption = 'Base congelada de contraste';
            OptionMembers = Unspecified,Posted,Supported,Eligible;
            OptionCaption = 'Sin indicar,Coste registrado,Coste acreditado,Coste computable';
        }
        field(31; "Production Amount"; Decimal)
        {
            Caption = 'Coste de producción declarado (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(32; "Copies Promotion Amount"; Decimal)
        {
            Caption = 'Copias y promoción declaradas (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(33; "Deduction Cost Reference"; Text[250]) { Caption = 'Referencia del desglose de costes'; }
        field(34; "Copies Promotion Cap %"; Decimal)
        {
            Caption = 'Tope de copias y promoción (%)';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            MaxValue = 100;
        }
        field(35; "Intensity Basis Amount"; Decimal)
        {
            Caption = 'Base declarada de intensidad (DL)';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
        }
        field(36; "Intensity Reference"; Text[250]) { Caption = 'Referencia de la base de intensidad'; }
        field(37; "Intensity %"; Decimal)
        {
            Caption = 'Límite de intensidad (%)';
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            MaxValue = 100;
        }
        field(38; "Deduction Rule Reference"; Text[250]) { Caption = 'Referencia de los parámetros y tramos'; }
        field(39; "Deduction Declared"; Boolean) { Caption = 'Datos y parámetros de deducción declarados'; }
    }

    keys
    {
        key(PK; "Project Id", "Revision No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Revision: Record "BP Cost Close Revision";
    begin
        if not Revision.Get("Project Id", "Revision No.") or (Revision."Frozen At" = 0DT) then
            Error(MissingRevisionErr);
    end;

    trigger OnModify()
    begin
        if xRec."Spain Declared" and
           (("Spain Basis" <> xRec."Spain Basis") or ("Spain Amount" <> xRec."Spain Amount") or
            ("Spain Reference" <> xRec."Spain Reference"))
        then
            "Spain Declared" := false;

        if xRec."Deduction Declared" and
           (("Deduction Basis" <> xRec."Deduction Basis") or ("Production Amount" <> xRec."Production Amount") or
            ("Copies Promotion Amount" <> xRec."Copies Promotion Amount") or
            ("Deduction Cost Reference" <> xRec."Deduction Cost Reference") or
            ("Copies Promotion Cap %" <> xRec."Copies Promotion Cap %") or
            ("Intensity Basis Amount" <> xRec."Intensity Basis Amount") or
            ("Intensity Reference" <> xRec."Intensity Reference") or ("Intensity %" <> xRec."Intensity %") or
            ("Deduction Rule Reference" <> xRec."Deduction Rule Reference"))
        then
            "Deduction Declared" := false;
    end;

    trigger OnDelete()
    begin
        Error(KeepScopeErr);
    end;

    trigger OnRename()
    begin
        Error(KeepScopeErr);
    end;

    var
        MissingRevisionErr: Label 'Selecciona una revisión congelada existente.';
        KeepScopeErr: Label 'No se pueden eliminar las declaraciones ni reasignarlas a otra revisión.';
}
