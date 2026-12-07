# BePremiere: estado y punto de reanudación

## F0 — Línea base y pruebas del sandbox

- **Referencia de código:** `6c6e7eab836ebd20fa941528b8792f738b3d4579`, `Proyectos_Avanzados` 1.0.3.70, plataforma y aplicación 27.0, runtime 16.0.
- **Compilación local verificada:** copia Git aislada de la referencia, AL Language 17.0.2273547 y símbolos locales BC 27.5 con `MayBe_Retenciones` 1.1.0.22. El `alc` estándar generó el `.app` (`exit 0`, sin errores, 35 avisos: 5 AL0424, 2 AL0604, 25 AL0729 y 3 AL1025). No se ejecutaron analizadores adicionales ni se publicó el paquete. Estos avisos son la línea base de esta compilación, no todos los posibles avisos de los analizadores.
- **Destino y acceso:** sesión autenticada en el sandbox SaaS `UP_AFFILMS_290926`. La cabecera de BC muestra la empresa `029 La Noche Cerrada La Película`. No se pudo leer la administración de extensiones: BC carga el contenido en un marco interno que la automatización del navegador no expone; el control de escritorio tampoco estaba disponible. Siguen pendientes la versión instalada, los permisos y la empresa autorizada para pruebas de escritura.
- **Pruebas funcionales en BC:** pendientes. No se han creado proyectos, registrado movimientos ni cambiado la extensión instalada.
- **Cambios de F0:** solo esta documentación y su bitácora. La configuración local de lanzamiento se conserva aparte.

### Siguiente paso exacto

1. Consultar en **Administración de extensiones** la versión instalada de `Proyectos_Avanzados` y anotarla aquí. No asumir que coincide con la referencia local por llevar el mismo número de versión.
2. Confirmar si se pueden registrar datos ficticios en la empresa `029` del sandbox o identificar otra empresa de pruebas. Para retomar la ejecución automatizada, comprobar que el control de escritorio de Cursor está disponible.
3. Crear el proyecto ficticio de [DECISIONES.md](DECISIONES.md) en la empresa de pruebas, anotando su nº. Ejecutar `REG-01` a `REG-04` de [TRAZABILIDAD.md](TRAZABILIDAD.md) contra la versión instalada y registrar documentos y resultados. Si ya existe un juego de prueba, verificar lo creado antes de completar lo que falte.
4. Conservar el resultado de F0 y pasar a F1: expediente y conciliación de origen, sin cambiar el registro de los movimientos existentes.

**Publicación:** la conexión para F0 no requiere publicar ni ejecutar el perfil AL. El perfil actual indica `ForceSync`; no se ha usado. Cuando se prueben cambios de esquema, usar sincronización normal o evaluar por separado la actualización necesaria.

## Fases

- **F0 — Controles y bitácora:** documentación y compilación local hechas; comprobación en BC pendiente.
- **F1 — Expediente y conciliación:** reproducir los 124.000 € de origen y navegar desde cada partida a sus documentos y movimientos.
- **F2 — Evidencia de pago y primer límite:** reproducir los 117.000 € computables del supuesto; explicar pendiente y exceso sin confundir asignación de pago con justificante.
- **F3 — Excel y revisiones:** generar el dossier y demostrar que un pago posterior no cambia una revisión ya cerrada.
- **Derechos:** sigue en alcance del proyecto general, en entregas independientes de este primer recorrido de Liquidación.

Para cerrar cada bloque, actualizar este archivo y la trazabilidad con el cambio: commit, entorno y versión si se probó en BC, resultados y siguiente paso. Usar «compilado», «probado en BC» y «validado funcionalmente» como estados distintos.
