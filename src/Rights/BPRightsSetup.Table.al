namespace MaybeCloud.BePremiere.Rights;

table 50460 "BP Rights Setup"
{
    Caption = 'Rights setup', Comment = 'es-ES: Configuración de Derechos';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary key', Comment = 'es-ES: Clave primaria';
            DataClassification = SystemMetadata;
        }
        field(2; Enabled; Boolean)
        {
            Caption = 'Enable Rights', Comment = 'es-ES: Activar Derechos';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}
