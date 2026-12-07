namespace MaybeCloud.BePremiere.Rights;

enum 50460 "BP Rights Work Kind"
{
    Extensible = false;

    value(0; Unspecified) { Caption = 'Unspecified', Comment = 'es-ES: Sin indicar'; }
    value(1; Feature) { Caption = 'Feature film', Comment = 'es-ES: Largometraje'; }
    value(2; Short) { Caption = 'Short film', Comment = 'es-ES: Cortometraje'; }
    value(3; Series) { Caption = 'Series', Comment = 'es-ES: Serie'; }
    value(4; Season) { Caption = 'Season', Comment = 'es-ES: Temporada'; }
    value(5; Episode) { Caption = 'Episode', Comment = 'es-ES: Episodio'; }
}
