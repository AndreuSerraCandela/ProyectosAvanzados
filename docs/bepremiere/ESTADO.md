# BePremiere: estado y punto de reanudación

## F0 — Línea base y pruebas del sandbox

- **Referencia de código:** `6c6e7eab836ebd20fa941528b8792f738b3d4579`, `Proyectos_Avanzados` 1.0.3.70, plataforma y aplicación 27.0, runtime 16.0.
- **Compilación de referencia (BC 27.5):** copia Git aislada de 1.0.3.70, AL Language 17.0.2273547 y símbolos locales con `MayBe_Retenciones` 1.1.0.22. El `alc` estándar generó el `.app` (`exit 0`, sin errores, 35 avisos: 5 AL0424, 2 AL0604, 25 AL0729 y 3 AL1025).
- **Destino y acceso:** sesión autenticada en el sandbox SaaS `UP_AFFILMS_290926`. Empresa de pruebas: `029 La Noche Cerrada La Película`; el 7 de diciembre de 2026 el usuario autorizó crear y contabilizar datos ficticios, usar un cliente existente y pausar Sincroniza si hacía falta. Se verificó la escritura en Proyectos; el alta de un cliente de prueba se rechazó y se evitó reutilizando un cliente existente.
- **Versiones de partida:** según el listado de Administración de extensiones facilitado el 7 de diciembre de 2026, `Proyectos_Avanzados` 1.0.3.66 y `MayBe_Retenciones` 1.1.0.25, ambas PTE; `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624 y `Base Application` y `Business Foundation` 29.1.57326.58765.
- **Compilación comparativa (BC 29.1 ES):** `3a82ea5` (1.0.3.66) y `6c6e7ea` (1.0.3.70), con `MayBe_Retenciones` 1.1.0.25 local y símbolos del feed público `MSSymbolsV2` de Microsoft. Versiones: `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624, `Base Application` 29.1.57326.58660, `Business Foundation` 29.1.57326.58728 y `System` 29.0.57304.0. AL 17 no admite el runtime 18 de esos símbolos; se usó `alc` 18.0.43.1464 en una carpeta temporal, sin cambiar el editor. Ambas compilaciones generaron `.app` (`exit 0`, 33 avisos cada una: 5 AL0424, 2 AL0604, 25 AL0729 y 1 AL1025). Los símbolos públicos no reproducen todos los hotfixes del sandbox. No se ejecutaron analizadores adicionales ni se publicaron estos paquetes.
- **Versión instalada en F0:** `933c3be`, `Proyectos_Avanzados` **1.0.3.71**, compilada con BC 29.1 ES (0 errores, 35 avisos) y publicada como PTE el 7 de diciembre de 2026 en `UP_AFFILMS_290926`, con sincronización normal. No se publicó en producción ni se copió al buzón.
- **Alcance de las pruebas:** `REG-00` a `REG-03` y las aplicaciones de proveedor se ejecutaron con 1.0.3.66; en 1.0.3.71 se verificó el arreglo del pago de nómina sin IRPF (`REG-04`). No se revalidó el pago de una nómina con IRPF ni las correcciones anteriores de importación de compras con IRPF y diagnóstico de registro de nóminas con proyecto.
- **Piloto en BC:** `BP-LIQ-PILOTO`, tarea `0100`, conserva **100.000 €** de coste real en cuatro movimientos de uso: 65.000 € de factura, −2.000 € de abono, 30.000 € de devengado y 7.000 € de SS. El pago de empleado `BP-F0-PAG-EMP` cerró los 30.000 € en empleado y proyecto y cuadró con el mayor; los 7.000 € de SS siguen pendientes. La factura `FCR-260067` quedó liquidada en proveedor con dos pagos contables de prueba, pero el proyecto sigue mostrando 63.000 € pendientes por ella. Sincroniza (`1.0.2.8`) quedó restaurada en `029` durante las primeras pruebas y no se tocó en la actualización. Evidencias en [TRAZABILIDAD.md](TRAZABILIDAD.md).
- **Corrección de proveedor (1.0.3.72):** el proyecto conservaba la primera aplicación porque las siguientes intentaban volver a insertar con la misma clave. Ahora se actualiza la liquidación acumulada y se puede recalcular un histórico seleccionado con **Liquidar pago**. Compilado con BC 27.5 y 29.1 ES; pendiente de publicar y verificar en sandbox. Véase `REG-05`. Sin cambios de esquema; la configuración local de lanzamiento se conserva aparte.

### Siguiente paso exacto

1. Publicar 1.0.3.72 en `UP_AFFILMS_290926` y seguir `REG-05`: ejecutar **Liquidar pago** sobre `FCR-260067` (proveedor **886**) y el abono `ACR260006`, y verificar el proyecto **213/214** y sus aplicaciones. Repetir la acción para comprobar que no duplica datos. En un documento ficticio independiente, comprobar dos aplicaciones y una desliquidación. No repetir `N260035`, `BP-F0-PAG-EMP` ni los pagos de proveedor ya contabilizados. El circuito bancario y el pago de una nómina con IRPF siguen sin probarse.
2. Separar el piloto base de los criterios de [DECISIONES.md](DECISIONES.md): los 100.000 € actuales son coste registrado, no acreditado. Faltan 24.000 € de gastos del caso completo y evidencia de pago; **124.000 €**, **117.000 €** y **121.280 €** siguen siendo importes esperados, no verificados.
3. Mantener F1 sin iniciar y documentar por separado las regresiones de las correcciones anteriores aún no probadas en BC.

**Publicación:** 1.0.3.71 se instaló desde Administración de extensiones, **Versión actual / Agregar**. El usuario usa F6 con el perfil AL `UP_AFFILMS_290926` para publicar. Ese perfil local indica `ForceSync`; 1.0.3.72 no cambia el esquema y se puede publicar con `Synchronize`. El `startupCompany` del perfil omite «La» respecto al nombre de la empresa de pruebas. No se modificó el perfil.

## Fases

- **F0 — Controles y bitácora:** acceso, compilaciones, registro de compra, abono, nómina y aplicaciones de proveedor verificados. Pago de empleado sin IRPF corregido y conciliado. La corrección del saldo de proveedor en el proyecto está pendiente de verificar.
- **F1 — Expediente y conciliación:** reproducir los 124.000 € de origen y navegar desde cada partida a sus documentos y movimientos.
- **F2 — Evidencia de pago y primer límite:** reproducir los 117.000 € computables del supuesto; explicar pendiente y exceso sin confundir asignación de pago con justificante.
- **F3 — Excel y revisiones:** generar el dossier y demostrar que un pago posterior no cambia una revisión ya cerrada.
- **Derechos:** sigue en alcance del proyecto general, en entregas independientes de este primer recorrido de Liquidación.

Para cerrar cada bloque, actualizar este archivo y la trazabilidad con el cambio: commit, entorno y versión si se probó en BC, resultados y siguiente paso. Usar «compilado», «probado en BC» y «validado funcionalmente» como estados distintos.
