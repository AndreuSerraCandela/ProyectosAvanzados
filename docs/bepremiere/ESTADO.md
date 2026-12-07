# BePremiere: estado y punto de reanudación

## F0 — Línea base y pruebas del sandbox

- **Referencia de código:** `6c6e7eab836ebd20fa941528b8792f738b3d4579`, `Proyectos_Avanzados` 1.0.3.70, plataforma y aplicación 27.0, runtime 16.0.
- **Compilación de referencia (BC 27.5):** copia Git aislada de 1.0.3.70, AL Language 17.0.2273547 y símbolos locales con `MayBe_Retenciones` 1.1.0.22. El `alc` estándar generó el `.app` (`exit 0`, sin errores, 35 avisos: 5 AL0424, 2 AL0604, 25 AL0729 y 3 AL1025).
- **Destino y acceso:** sesión autenticada en el sandbox SaaS `UP_AFFILMS_290926`. Empresa de pruebas: `029 La Noche Cerrada La Película`; el 7 de diciembre de 2026 el usuario autorizó crear y contabilizar datos ficticios en el sandbox. La automatización del navegador no expone el contenido de BC y Cursor Computer Use no arranca porque otro proceso ocupa su canal. No se han podido comprobar los permisos efectivos de registro.
- **Versiones instaladas:** según el listado de Administración de extensiones facilitado el 7 de diciembre de 2026, `Proyectos_Avanzados` 1.0.3.66 y `MayBe_Retenciones` 1.1.0.25, ambas PTE; `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624 y `Base Application` y `Business Foundation` 29.1.57326.58765.
- **Compilación comparativa (BC 29.1 ES):** `3a82ea5` (1.0.3.66) y `6c6e7ea` (1.0.3.70), con `MayBe_Retenciones` 1.1.0.25 local y símbolos del feed público `MSSymbolsV2` de Microsoft. Versiones: `Application` 29.1.57326.57497, `System Application` 29.1.57326.58624, `Base Application` 29.1.57326.58660, `Business Foundation` 29.1.57326.58728 y `System` 29.0.57304.0. AL 17 no admite el runtime 18 de esos símbolos; se usó `alc` 18.0.43.1464 en una carpeta temporal, sin cambiar el editor. Ambas compilaciones generaron `.app` (`exit 0`, 33 avisos cada una: 5 AL0424, 2 AL0604, 25 AL0729 y 1 AL1025). Los símbolos públicos no reproducen todos los hotfixes del sandbox. No se ejecutaron analizadores adicionales ni se publicó ningún paquete.
- **Alcance de las pruebas:** el historial de Git entre la referencia local 1.0.3.66 (`3a82ea5`) y la 1.0.3.70 (`6c6e7ea`) incluye cambios en la importación de compras con IRPF y en la validación del registro de nóminas con proyecto. Las pruebas sobre la instalación actual documentarán el comportamiento de 1.0.3.66; no validarán esas correcciones de 1.0.3.70.
- **Pruebas funcionales en BC:** pendientes. No se han creado proyectos, registrado movimientos ni cambiado la extensión instalada.
- **Cambios de F0:** solo esta documentación y su bitácora. La configuración local de lanzamiento se conserva aparte.

### Siguiente paso exacto

1. Recuperar el control del escritorio: revisar **Ver → Salida → Cursor Computer Use** y liberar el canal si otra instancia de Cursor lo está usando. Después, volver a la empresa `029` y comprobar acceso a Proyectos y a los documentos/diarios de prueba.
2. Crear el proyecto ficticio de [DECISIONES.md](DECISIONES.md) en la empresa de pruebas, anotando su nº. Ejecutar `REG-01` a `REG-04` de [TRAZABILIDAD.md](TRAZABILIDAD.md) contra la versión instalada y registrar documentos y resultados. Si ya existe un juego de prueba, verificar lo creado antes de completar lo que falte.
3. Conservar el resultado de F0 y pasar a F1: expediente y conciliación de origen, sin cambiar el registro de los movimientos existentes. Mantener por separado cualquier verificación posterior de 1.0.3.70.

**Publicación:** la conexión para F0 no requiere publicar ni ejecutar el perfil AL. El perfil actual indica `ForceSync`; no se ha usado. Cuando se prueben cambios de esquema, usar sincronización normal o evaluar por separado la actualización necesaria.

## Fases

- **F0 — Controles y bitácora:** acceso, versiones, empresa y compilación comparativa verificados; creación del piloto y regresiones en BC pendientes.
- **F1 — Expediente y conciliación:** reproducir los 124.000 € de origen y navegar desde cada partida a sus documentos y movimientos.
- **F2 — Evidencia de pago y primer límite:** reproducir los 117.000 € computables del supuesto; explicar pendiente y exceso sin confundir asignación de pago con justificante.
- **F3 — Excel y revisiones:** generar el dossier y demostrar que un pago posterior no cambia una revisión ya cerrada.
- **Derechos:** sigue en alcance del proyecto general, en entregas independientes de este primer recorrido de Liquidación.

Para cerrar cada bloque, actualizar este archivo y la trazabilidad con el cambio: commit, entorno y versión si se probó en BC, resultados y siguiente paso. Usar «compilado», «probado en BC» y «validado funcionalmente» como estados distintos.
