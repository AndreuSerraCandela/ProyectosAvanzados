# BePremiere: decisiones de alcance

- **D-01 · Producto y aislamiento.** BePremiere y `ProyectosAvanzados` son la misma solución. Los módulos serán opcionales e independientes entre sí dentro de la app. Liquidación comienza desactivada y lee los movimientos que ya genera BePremiere. Si hace falta cambiar un registro existente, identificar el cambio y su regresión aparte. Mantener fuera el reparto de ingresos.
- **D-02 · Adjuntos.** Usar adjuntos estándar de Business Central. BeConnect es un proyecto propio y queda fuera de esta fase: sin enlace, dependencia ni adaptador específico.
- **D-03 · Primer entregable.** Validar Liquidación antes de desarrollar Derechos. Un expediente por obra y un Excel con resumen por partidas, detalle trazable, evidencia de pago, diferencias y revisión. Usar el [modelo público del ICAA](https://www.cultura.gob.es/cultura/areas/cine/informacion-servicios/in/procedimientos-administrativos/presupuesto-coste-pelicula.html) como guía, sin afirmar que el Excel reproduce exactamente el formulario oficial ni que sustituye el informe del auditor.
- **D-04 · Fuente de coste y de pago.** Job Ledger Entry es el eje para imputar coste; documento registrado, nómina, mayor y soporte justifican y concilian. Proyecto Movimiento Pago es una asignación interna, no certifica por sí solo el pago. No duplicar un coste por tener varias aplicaciones. Congelar cada revisión enviada con sus reglas y evidencias.
- **D-05 · Alcance normativo.** Configuración versionada con fuente, vigencia, base y ámbito. Para el primer caso, usar las reglas del supuesto de abajo, con referencia al [BOE consolidado, art. 2](https://www.boe.es/buscar/act.php?id=BOE-A-2015-14022#a2). El piloto no registra facturas ni pagos automáticamente, no presenta nada al ICAA y no liquida impuestos.
- **D-06 · Primer incremento de conciliación.** En F1 la obra se identifica con `Job` y el expediente se enlaza por `Job.SystemId` para no depender de su número. Una fecha de corte inclusiva filtra movimientos de **uso** de `Job Ledger Entry`; se suma `Total Cost (LCY)` con su signo, sin traer importes de pagos o duplicar documentos. La vista es en directo, no una revisión congelada. La tarea registrada se muestra tal cual: la equivalencia por capítulo y partida oficial será explícita y los costes sin equivalencia seguirán visibles.
- **D-07 · IDs y distribución.** Reservar 50400–50439 para Liquidación (`MaybeCloud.BePremiere.CostClose`) y dejar 50440–50499 para Derechos, ambos dentro del rango de la app actual. La distribución sigue siendo PTE. El análisis de AppSource detecta que el rango actual y varios metadatos de `app.json` no cumplen sus requisitos; la migración requiere rango asignado al partner y planificación con el núcleo. No se renumeran objetos existentes ni se declara compatibilidad con AppSource.

## Caso ficticio de referencia: `BP-LIQ-PILOTO`

Largometraje de imagen real con una productora, EUR y sin divisa ni reparto intercompañía. Importes base sin IVA recuperable. Se supone que se cumplen los demás requisitos del perfil. Identificadores ficticios; no usar información de clientes para construir este caso.

1. **Realización acreditada: 100.000 €.** Factura por 65.000 €, abono vinculado por −2.000 €, dos pagos de 40.000 € y 23.000 €, y nóminas imputadas y justificadas por 37.000 €.
2. **Realización pendiente: 4.000 €.** Segunda factura pendiente en el primer corte; debe aparecer en conciliación y en el aviso por proveedor y documento.
3. **Gastos generales: 10.000 €.** Pagados. Con el tope configurable del 7 % sobre la base de realización del supuesto, resultan 7.000 € computables y 3.000 € de exceso.
4. **Publicidad y promoción: 8.000 €; copias: 2.000 €.** Pagadas y admisibles en el supuesto; se muestran por separado.

**Resultados esperados:** coste de origen 124.000 € y computable 117.000 €, con 4.000 € pendientes más 3.000 € de exceso. En un corte entre los dos pagos de la primera factura, debe verse su saldo sin duplicar coste. Si se paga la segunda factura antes de un nuevo corte y no hay otros cambios, la base de realización sube a 104.000 €, el tope a 7.280 € y el nuevo computable a 121.280 €. La revisión anterior conserva 117.000 €.

**Diferencia entre el supuesto y el sandbox:** el piloto tiene 100.000 € registrados, pero los 7.000 € de SS del movimiento **216** siguen pendientes. Los resultados de 117.000 € y 121.280 € suponen que esos 7.000 € están justificados. En F2 habrá que conciliar esa obligación ficticia y su evidencia o registrar el resultado alternativo; no marcarla como pagada por el mero registro del gasto.

## Pendiente de contraste funcional

Validar con un auditor el formato final, la evidencia exigida para nómina y pagos parciales, y el tratamiento de compensaciones, históricos y casos sin enlace. No es requisito para preparar el piloto. Confirmar si existe un maestro externo de financiación antes de implementar el vínculo de licencias.
