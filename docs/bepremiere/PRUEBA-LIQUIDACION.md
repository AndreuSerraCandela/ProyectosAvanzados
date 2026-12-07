# Prueba de aceptación de Liquidación de coste

Ejecutar en `UP_AFFILMS_290926`, empresa de pruebas `029 La Noche Cerrada La Película`. Usar `BP-LIQ-PILOTO` para importes y dossier; probar hitos finales solo en un expediente identificado como ficticio. No reenviar compras, registrar pagos ni cambiar equivalencias del proyecto `029` para reproducir estas pruebas.

## 1. Saldos y vencimiento

1. Abrir **Expediente de liquidación de coste** de `BP-LIQ-PILOTO`, corte `07/12/2026`: **124.000,00 € y ocho movimientos**. Entrar en **Saldos pendientes al cierre**: esperar cinco filas, cuatro compras de 4.000, 10.000, 8.000 y 2.000 €, y Seguridad Social de 7.000 €. La nómina y la factura liquidada no aparecen, pero siguen en **Evidencia de pago**. Una factura con dos líneas de proyecto y saldo debe aparecer una sola vez (control `BP-REG05-AUTO`, 600 € pendientes).
2. En un expediente ficticio sin presentar, elegir fecha base `01/12/2026`, fórmula `10D`, referencia `PRUEBA SINTÉTICA · sin valor normativo` y antelación `5`. Si la fecha del entorno es el 07/12/2026, aparece un aviso para el **11/12/2026**. Con antelación `3`, no corresponde todavía. El aviso usa la fecha de calendario, no la fecha de trabajo de BC. Borrar esos datos al terminar si el expediente se reutiliza para otras pruebas.

## 2. Evidencia, límites y congelación

1. En **Evidencia de pago**, abrir la factura ficticia del movimiento **213**, verificar la ficha estándar de la factura y luego sus adjuntos. El abono **214** debe abrir como abono. La nómina **215** no debe tener acción de documento de compra habilitada.
2. En el piloto exclusivamente, ensayar dos declaraciones: **213** (65.000 €) y **220** (10.000 €). Usar fecha `07/12/2026` y referencia y nota `PRUEBA SINTÉTICA · sin justificante real`. No subir documentos bancarios simulados. Estos importes solo prueban el algoritmo y no cambian el saldo de proveedor.
3. En **Límites de liquidación**, crear una regla activa de prueba vigente al corte, ámbito `BP-LIQ-PILOTO`, objetivo `PRUEBA-G/GEN`, base `PRUEBA-R/REAL` y 7 %. El análisis debe mostrar **10.000 € acreditados**, **5.450 € de exceso**, **4.550 € computables** en Generales y **69.550 € computables** en total. Seis movimientos siguen pendientes de acreditación. En el `029` esa regla no debe aparecer ni aplicarse.
4. Crear revisión posterior y descargar el dossier. Cotejar 124.000 € registrados, 75.000 € acreditados y 69.550 € computables. La regla debe indicar su ámbito. Volver a descargar la revisión 1: sigue con 124.000 € registrados y 0 € acreditados. Desactivar la regla y borrar o revertir la revisión manual de prueba si el piloto va a volver a usarse sin esos supuestos; no borrar revisiones congeladas.

## 3. Indicadores y resolución

1. En **Revisiones y dossier → Indicadores de liquidación**, abrir la revisión de prueba. Declarar 62.000 € de gasto en España sobre coste registrado 124.000 €, con referencia explícita: **50 %**. Probar una base cero, un importe mayor que la base y una referencia vacía: el resultado debe explicar por qué falta información en vez de mostrar una estimación cero.
2. Distinguir declaración «Sin ayudas» de «Pendiente» y probar una línea de ayuda ficticia, marcando por separado si resta de inversión, resta de la base de deducción o consume intensidad. Al introducir tramos fiscales ficticios, verificar límites crecientes y último tramo abierto. Los resultados son estimaciones, no una comprobación de elegibilidad ni una declaración.
3. En un expediente ficticio separado, crear y seleccionar una revisión. Registrar los hitos exclusivamente como prueba interna; comprobar que no se puede presentar una revisión anterior a la anotada para el auditor. Registrar una resolución agregada y verificar que el desglose queda pendiente. Si se proporciona desglose ficticio, anotar sus partidas, incluir ceros confirmados cuando proceda y comprobar que la aplicación no da por conciliados importes que no suman el total reconocido. Conciliar la suma exacta y comprobar que las líneas quedan solo lectura. No aplicar estos hitos al `029`.

El dossier se valida como documento de trabajo. El encaje con el formulario oficial, la evidencia exigida y la tramitación de una convocatoria concreta requieren contraste con el auditor. Registrar en [TRAZABILIDAD.md](TRAZABILIDAD.md) solo los resultados realmente ejecutados.
