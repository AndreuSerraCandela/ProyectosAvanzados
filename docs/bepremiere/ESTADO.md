# BePremiere: estado y punto de reanudación

## F0 — Línea base y pruebas del sandbox

- **Referencia de código:** `6c6e7eab836ebd20fa941528b8792f738b3d4579`, `Proyectos_Avanzados` 1.0.3.70, plataforma y aplicación 27.0, runtime 16.0.
- **Compilación de referencia (BC 27.5):** copia Git aislada de 1.0.3.70, AL Language 17.0.2273547 y símbolos locales con `MayBe_Retenciones` 1.1.0.22. El `alc` estándar generó el `.app` (`exit 0`, sin errores, 35 avisos: 5 AL0424, 2 AL0604, 25 AL0729 y 3 AL1025).
- **Destino y acceso:** sesión autenticada en el sandbox SaaS `UP_AFFILMS_290926`. Empresa de pruebas: `029 La Noche Cerrada La Película`; el 7 de diciembre de 2026 el usuario autorizó crear y contabilizar datos ficticios, usar un cliente existente y pausar Sincroniza si hacía falta. Se verificó la escritura en Proyectos; el alta de un cliente de prueba se rechazó y se evitó reutilizando un cliente existente.
- **Versiones instaladas:** según el listado de Administración de extensiones facilitado el 7 de diciembre de 2026, `Proyectos_Avanzados` 1.0.3.66 y `MayBe_Retenciones` 1.1.0.25, ambas PTE; `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624 y `Base Application` y `Business Foundation` 29.1.57326.58765.
- **Compilación comparativa (BC 29.1 ES):** `3a82ea5` (1.0.3.66) y `6c6e7ea` (1.0.3.70), con `MayBe_Retenciones` 1.1.0.25 local y símbolos del feed público `MSSymbolsV2` de Microsoft. Versiones: `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624, `Base Application` 29.1.57326.58660, `Business Foundation` 29.1.57326.58728 y `System` 29.0.57304.0. AL 17 no admite el runtime 18 de esos símbolos; se usó `alc` 18.0.43.1464 en una carpeta temporal, sin cambiar el editor. Ambas compilaciones generaron `.app` (`exit 0`, 33 avisos cada una: 5 AL0424, 2 AL0604, 25 AL0729 y 1 AL1025). Los símbolos públicos no reproducen todos los hotfixes del sandbox. No se ejecutaron analizadores adicionales ni se publicó ningún paquete.
- **Alcance de las pruebas:** los resultados corresponden a 1.0.3.66. Las correcciones de la importación de compras con IRPF y de la validación del registro de nóminas con proyecto en 1.0.3.70 están compiladas, pero no probadas en BC.
- **Piloto en BC:** `BP-LIQ-PILOTO`, tarea `0100`: **100.000 €** de coste real en cuatro movimientos de uso (65.000 € factura, −2.000 € abono, 30.000 € devengado y 7.000 € SS). La factura quedó liquidada en proveedor con dos pagos contables de prueba, pero el proyecto siguió mostrando 63.000 € pendientes. El pago de empleado sin IRPF se detuvo en vista previa y no se contabilizó. Sincroniza (`1.0.2.8`) quedó restaurada en `029`. Véanse `REG-00` a `REG-04` en [TRAZABILIDAD.md](TRAZABILIDAD.md).
- **Cambios de F0 en Git:** solo documentación. La configuración local de lanzamiento se conserva aparte.

### Siguiente paso exacto

1. Retomar `REG-04` desde `PAGOS / BPF0PAG`, borrador `BP-F0-PAG-EMP` de 30.000 € sin contabilizar. Si se corrige el fallo de `Irpf()` al no existir un movimiento de retención, verificar nóminas con y sin IRPF, las aplicaciones y el vínculo a proyecto. Distinguir la discrepancia observada en pagos de proveedor contra cuenta contable del circuito bancario aún no probado. No repetir los registros ya contabilizados.
2. Separar el piloto base de los criterios de [DECISIONES.md](DECISIONES.md): los 100.000 € actuales son coste registrado, no acreditado. Faltan 24.000 € de gastos del caso completo y evidencia de pago; **124.000 €**, **117.000 €** y **121.280 €** siguen siendo importes esperados, no verificados.
3. Mantener F1 sin iniciar y cualquier verificación posterior de 1.0.3.70 separada de esta línea base.

**Publicación:** la conexión para F0 no requiere publicar ni ejecutar el perfil AL. El perfil actual indica `ForceSync`; no se ha usado. Cuando se prueben cambios de esquema, usar sincronización normal o evaluar por separado la actualización necesaria.

## Fases

- **F0 — Controles y bitácora:** acceso, compilaciones, registro de compra, abono, nómina y aplicaciones de proveedor verificados sobre el piloto de la versión instalada. Pago de empleado bloqueado en vista previa y discrepancia entre saldo de proveedor y saldo del proyecto documentada.
- **F1 — Expediente y conciliación:** reproducir los 124.000 € de origen y navegar desde cada partida a sus documentos y movimientos.
- **F2 — Evidencia de pago y primer límite:** reproducir los 117.000 € computables del supuesto; explicar pendiente y exceso sin confundir asignación de pago con justificante.
- **F3 — Excel y revisiones:** generar el dossier y demostrar que un pago posterior no cambia una revisión ya cerrada.
- **Derechos:** sigue en alcance del proyecto general, en entregas independientes de este primer recorrido de Liquidación.

Para cerrar cada bloque, actualizar este archivo y la trazabilidad con el cambio: commit, entorno y versión si se probó en BC, resultados y siguiente paso. Usar «compilado», «probado en BC» y «validado funcionalmente» como estados distintos.
