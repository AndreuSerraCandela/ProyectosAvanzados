# BePremiere: estado y punto de reanudación

## F0 — Línea base y pruebas del sandbox

- **Referencia de código:** `6c6e7eab836ebd20fa941528b8792f738b3d4579`, `Proyectos_Avanzados` 1.0.3.70, plataforma y aplicación 27.0, runtime 16.0.
- **Compilación local verificada:** copia Git aislada de la referencia, AL Language 17.0.2273547 y símbolos locales BC 27.5 con `MayBe_Retenciones` 1.1.0.22. El `alc` estándar generó el `.app` (`exit 0`, sin errores, 35 avisos: 5 AL0424, 2 AL0604, 25 AL0729 y 3 AL1025). No se ejecutaron analizadores adicionales ni se publicó el paquete. Estos avisos son la línea base de esta compilación, no todos los posibles avisos de los analizadores.
- **Destino configurado:** perfil SaaS `UP_AFFILMS_290926`, con empresa inicial `029 Noche Cerrada La Película`. Acceso iniciado desde el navegador de Cursor; redirige al inicio de sesión de Microsoft. Todavía no se ha verificado el acceso efectivo, la versión instalada, los permisos ni si la empresa inicial está destinada a pruebas de escritura.
- **Pruebas funcionales en BC:** pendientes. No se han creado proyectos, registrado movimientos ni cambiado la extensión instalada.
- **Cambios de F0:** solo esta documentación y su bitácora. La configuración local de lanzamiento se conserva aparte.

### Siguiente paso exacto

1. Iniciar sesión en Microsoft en la pestaña del sandbox abierta en Cursor.
2. Confirmar en BC el entorno y la empresa. Usar una empresa de pruebas identificada para crear datos; si la empresa del perfil contiene datos que deban conservarse, usar otra para las pruebas de escritura. Consultar en **Administración de extensiones** la versión instalada de BePremiere y anotarla aquí. No asumir que coincide con la referencia local por llevar el mismo número de versión.
3. Ejecutar `REG-01` a `REG-04` de [TRAZABILIDAD.md](TRAZABILIDAD.md) contra la versión instalada y registrar qué se comprobó y qué no. Crear el proyecto ficticio de [DECISIONES.md](DECISIONES.md) en la empresa de pruebas, anotando su nº y los documentos; si ya existe un juego de prueba, verificar lo creado antes de completar lo que falte.
4. Conservar el resultado de F0 y pasar a F1: expediente y conciliación de origen, sin cambiar el registro de los movimientos existentes.

**Publicación:** la conexión para F0 no requiere publicar ni ejecutar el perfil AL. El perfil actual indica `ForceSync`; no se ha usado. Cuando se prueben cambios de esquema, usar sincronización normal o evaluar por separado la actualización necesaria.

## Fases

- **F0 — Controles y bitácora:** documentación y compilación local hechas; comprobación en BC pendiente.
- **F1 — Expediente y conciliación:** reproducir los 124.000 € de origen y navegar desde cada partida a sus documentos y movimientos.
- **F2 — Evidencia de pago y primer límite:** reproducir los 117.000 € computables del supuesto; explicar pendiente y exceso sin confundir asignación de pago con justificante.
- **F3 — Excel y revisiones:** generar el dossier y demostrar que un pago posterior no cambia una revisión ya cerrada.
- **Derechos:** sigue en alcance del proyecto general, en entregas independientes de este primer recorrido de Liquidación.

Para cerrar cada bloque, actualizar este archivo y la trazabilidad con el cambio: commit, entorno y versión si se probó en BC, resultados y siguiente paso. Usar «compilado», «probado en BC» y «validado funcionalmente» como estados distintos.
