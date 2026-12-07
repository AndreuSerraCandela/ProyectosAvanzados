# BePremiere: trazabilidad y pruebas

Cada ID enlaza el requisito, el origen u objeto AL, la comprobación y su resultado. Cuando haya implementación, añadir la ruta de los objetos de prueba y el commit correspondiente. Al ejecutar en BC, dejar entorno, empresa, versión instalada, proyecto/documento de prueba, resultado y evidencia sin datos personales. No marcar como probado lo que solo se ha compilado.

## Regresión de la línea base — F0

- **REG-00 · Preparar el proyecto piloto.** El 7 de diciembre de 2026, en `UP_AFFILMS_290926` / `029 La Noche Cerrada La Película` con `Proyectos_Avanzados` 1.0.3.66, se guardó `BP-LIQ-PILOTO` con descripción `PRUEBA F0 - Liquidación BePremiere`. La tarea `0100` no se guardó porque el proyecto no tiene nº de cliente. El alta de `PRUEBA F0 - Cliente BePremiere` se descartó tras el error «No tiene permisos para insertar en esta tabla: Cliente». Las búsquedas `PRUEBA` y `TEST` no devolvieron clientes. **Estado:** ficha creada; pendiente de cliente ficticio y tareas. Sin documentos ni movimientos registrados.
- **REG-01 · Compras con proyecto.** En una empresa de pruebas con configuración existente, usar la plantilla de compras para una factura ficticia con proyecto y tarea. Revisar antes de registrar: proveedor, fechas, cuenta o artículo, dimensiones, base y, en un caso con IRPF, grupo en cabecera y porcentaje de línea. Registrar solo la factura ficticia y contrastar el movimiento de proyecto con la línea de factura. Referencias: `Cod50100.ProcesosProyectos.al` (`ImportarFacturasCompraDesdeExcel`) y `Cod50101.Eventosproyectos.al` (registro de compras). **Estado:** pendiente en BC.
- **REG-02 · Abono.** Registrar un abono ficticio contra la compra de prueba con el mismo proyecto y tarea. Comparar importes y signo en documento, mayor y coste del proyecto. No asumir que todas las variantes de abono usan el mismo enlace. **Estado:** pendiente en BC.
- **REG-03 · Nóminas.** Preparar una nómina ficticia de un empleado de pruebas, con cuentas configuradas y tareas de devengado y SS. Desde Nóminas, generar el diario `GENERAL / NOMINAS`, revisar y registrar solo esas líneas. Verificar mayor de empleado y movimientos de proyecto, con sus enlaces y sin duplicados. Revisar el caso de error de cuenta faltante con un empleado ficticio independiente si la empresa permite el ajuste de configuración. Referencias: `Pag50217.Nominas.al`, `Cod50100.ProcesosProyectos.al` (`CrearMovimientosProyectoDesdeNomina`) y `Cod50101.Eventosproyectos.al` (eventos de registro). **Estado:** pendiente en BC.
- **REG-04 · Aplicación de pagos.** Aplicar un pago parcial ficticio al proveedor y, para nóminas, un pago de empleado cuando la configuración lo permita. Revisar aplicación, documento de origen, movimiento de proyecto, importe asignado y pendiente. Anotar cualquier diferencia del comportamiento actual; el piloto no modifica este proceso. Referencia: `Cod50102.GestionPagosProyecto.al`. **Estado:** pendiente en BC.

Las pruebas de registro se hacen con contrapartidas y documentos ficticios en la empresa de pruebas; no se generan transferencias ni se aplican pagos a documentos reales. Si falta configuración, registrar qué parte no se pudo comprobar en lugar de alterar cuentas o movimientos ajenos al juego de prueba.

## Liquidación

- **LIQ-01 · Expediente independiente (F1).** Crear un expediente por obra con referencia al proyecto y fecha de corte. Con el módulo desactivado, no se usa el expediente ni cambian los registros existentes. **Estado:** diseñado, sin AL.
- **LIQ-02 · Conciliación de origen (F1).** El piloto muestra 124.000 € y permite localizar la factura, el abono negativo, la nómina y sus partidas. Conciliar repartos por tarea y evitar el doble cómputo entre factura y Job Ledger Entry. Dejar visibles los gastos sin mapeo. **Estado:** diseñado, sin AL.
- **LIQ-03 · Pago acreditado (F2).** Mostrar pagos y saldo del gasto por separado en la fecha de corte. La factura pendiente de 4.000 € figura en el aviso y no se computa en el primer supuesto. Dos aplicaciones no generan dos costes; una desliquidación se distingue del registro de un nuevo pago. **Estado:** diseñado, sin AL.
- **LIQ-04 · Límites configurables (F2).** Con la base del supuesto y el 7 % configurado, mostrar 10.000 € de gastos generales, 3.000 € de exceso y 7.000 € computables en esa partida. El total computable esperado es 117.000 €. **Estado:** diseñado, sin AL.
- **LIQ-05 · Dossier y revisiones (F3).** Excel con resumen por partidas, detalle, aplicaciones y excepciones. En una segunda revisión, el pago posterior cambia el computable a 121.280 €, sin alterar la revisión de 117.000 €. **Estado:** diseñado, sin AL.

## Derechos — en espera del piloto de Liquidación

- **DER-01 · Contratos y cobertura:** distinguir aportaciones no cubiertas de exclusividades y holdbacks. Mostrar cobertura parcial y fechas aún indeterminadas.
- **DER-02 · Alertas e integración:** vencimientos y entregables, documentos estándar en borrador, y vínculo a financiación cuando se identifique su maestro. Sin reparto de ingresos.
