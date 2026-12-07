namespace MaybeCloud.BePremiere.CostClose;

table 50400 "BP Cost Close Setup"
{
    Caption = 'Configuración de liquidación de coste de BePremiere';
    DataClassification = CustomerContent;
    Access = Internal;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Clave principal';
            DataClassification = SystemMetadata;
        }
        field(2; Enabled; Boolean)
        {
            Caption = 'Activar liquidación de coste';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
