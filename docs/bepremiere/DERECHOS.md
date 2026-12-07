# BePremiere Derechos

## Alcance y punto de partida

Derechos es la prioridad actual. Continuamos sobre `Proyectos_Avanzados` 1.0.3.83 (`8c0455a`); Liquidación conserva su recorrido de piloto y su lista de validación. No hay dependencia de Liquidación ni BeConnect, ni cambios en el registro actual de proyectos, compras, ventas, nóminas o pagos. Quedan fuera el reparto de ingresos, el recobro de inversiones, CAMA y la contabilización automática.

- La producción sigue siendo `Job`; sus capítulos, partidas y costes siguen en `Job Task` y `Job Ledger Entry`. Una **obra jurídica** no se identifica con un capítulo ni se obliga a corresponder a un único proyecto. Los vínculos guardan `Job.SystemId`; un cambio de número de proyecto no obliga a modificar el vínculo.
- El maestro `Language` de BC sirve para el idioma original principal. Contratos y disponibilidad distinguirán idioma de versión (VO, doblaje o subtítulos) y no deducirán derechos de ese idioma principal.
- Reutilizaremos proveedores, clientes, contactos, `Document Attachment`, dimensiones, documentos de venta y compra y, más adelante, Job Queue y notificaciones. No se encontró una fuente de financiación identificable en este repositorio: `Vendor.Inversor` es una marca del proveedor, no una fuente. No se creará un duplicado sin identificar ese maestro.
- `src/Rights`, namespace `MaybeCloud.BePremiere.Rights`, IDs 50460–50499. Se distribuye como parte de la misma app PTE. Mantener el español verificado en la interfaz; captions y mensajes de origen en inglés y destinos `es-ES`.

## DER-01 — Obras y maestros

- **Configuración** por empresa, desactivada por defecto. Instalación, actualización y apertura de la ficha inicializan el mismo registro sin sobrescribir una configuración previa.
- **Obra:** número estable, título, formato, idioma original principal, duración, estreno efectivo, certificado y calificación. Documental y animación son atributos independientes: también pueden ser series o cortos. Serie → temporada → episodio, sin herencia automática de derechos entre ellos. Una obra puede vincularse a varios proyectos, y un proyecto a varias obras. El vínculo es único; se puede quitar sin borrar la obra ni el proyecto.
- **Maestros editables:** medios y territorios con árboles independientes, códigos de país de dos letras (el administrador debe usar el ISO válido, no se precarga el listado), tipos de contrato y referencias al idioma estándar. No hay árbol comercial ni interpretación contractual precargados. Los grupos superpuestos que se utilicen en contratos posteriores, como «Latinoamérica excepto X», necesitarán pertenencia explícita o exclusiones; no se resolverán por prefijo. Poder configurar un ámbito no concede un derecho.
- **Objetos AL:** tablas 50460–50464; páginas 50460–50465; extensiones de página 50460–50462; enums 50460–50461; codeunits 50460–50463 y permission sets `BP RIGHTS USER` / `BP RIGHTS ADMIN`. Se publican `OnBeforeLinkProject`, `OnAfterLinkProject` y `OnPremiereDateChanged` (dentro de la transacción, antes de persistir la nueva fecha). Telemetría de alta de obra y nuevos vínculos sin contenido contractual.

### Cómo probar DER-01

Solo sandbox, con referencias ficticias `BP-DER-*` y un proyecto de prueba; no usar `029` como código de proyecto para estas altas.

1. Abrir **Proyectos** sin activar Derechos: no debe aparecer el catálogo ni la acción de la ficha de proyecto. Activar **Configuración de Derechos de BePremiere** solo en la empresa piloto y reabrir Proyectos. Con un usuario sin el permiso administrativo, la configuración no debe abrirse.
2. Desde **Proyectos → Relacionado → Proyecto → Obras audiovisuales de BePremiere**, crear una serie `BP-DER-S`, su temporada `BP-DER-T1` y el episodio `BP-DER-E1`. Comprobar que un episodio no puede utilizar directamente la serie como padre. Informar el estreno efectivo en la obra de prueba y reabrir.
3. En **Proyectos** de la obra, vincular `BP-REG05-AUTO` o un proyecto dedicado. Repetir el vínculo y comprobar que no se duplica. Abrir la obra desde **Obras audiovisuales vinculadas** de la ficha de ese proyecto. Quitar el vínculo y comprobar que ninguno de los dos registros se borra.
4. Crear un medio y su hijo. Intentar que el padre dependa del hijo: debe rechazarse. Crear `ES` como país bajo un grupo territorial y comprobar que no admite hijos. Probar alta, edición y bloqueo de un tipo de contrato con el perfil administrador.
5. Desactivar y reabrir las páginas de proyecto: no mostrar las acciones; una URL directa de las páginas funcionales tampoco debe permitir abrirlas. Reactivar y comprobar que se conservan obras y maestros. Pruebas AL: `BPRightsMasterTests.Codeunit.al`, con reversión automática.

## Entregas siguientes

1. **DER-02 · Contratos y aportaciones.** Obra y aportación (guion, música, archivo, intérpretes, etc.), inventario revisado, contrato entrante/saliente, contraparte estándar, versión firmada y líneas con modalidad, territorio/versión, idioma de explotación, fechas y fórmula relativa, exclusividad, facultad de sublicenciar, pases y restricciones. Hitos y adjuntos estándar. No equiparar contrato «firmado» con permiso vigente hoy, ni fecha prevista con fecha efectiva.
2. **DER-03 · Disponibilidad y firma.** Calcular cobertura por **cada** aportación exigible y restar exclusividades, reservas y holdbacks. Explicar el motivo y el tramo afectado. Una fecha de estreno desconocida o un inventario sin revisar no significan «disponible». Probar España/SVOD 2027–2029, TV abierta en paralelo sin holdback, Latinoamérica sin cobertura y vencimiento a 18 meses desde estreno. Optimizar filtros y claves y medir con 500 contratos y 20.000 líneas antes de afirmar menos de 2 s.
3. **DER-04 · Operación.** Calendario, alertas, entregables, informes, API de lectura y documentos en borrador mediante una acción explícita. Confirmar maestro y momento del vínculo de la financiación antes de implementar ese conector.

**Decisiones a confirmar antes de automatizar la firma:** cuándo una opción reserva el ámbito, si puede anularse un aviso de cobertura y quién documenta la excepción, si la adquisición de serie se extiende a episodios y cómo se declaran exclusiones territoriales y facultad de sublicencia. Estos puntos no impiden continuar con la ficha ni capturar borradores. Un contrato de entrada y otro de salida anonimizados servirán para contrastar estas decisiones; el piloto puede empezar con supuestos ficticios explícitos.
