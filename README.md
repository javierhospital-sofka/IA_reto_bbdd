# Supabase del Cotizador de Danos

Esta carpeta contiene la base de datos local del cotizador de danos: configuracion de Supabase, migracion inicial y seeds con catalogos tecnicos. El modelo esta pensado para escrituras parciales, versionado optimista en el folio raiz y trazabilidad del calculo por ubicacion.

## Repositorio independiente

| Dato | Valor |
| --- | --- |
| Carpeta local | `supabase/` |
| Repositorio remoto | `https://github.com/javierhospital-sofka/IA_reto_bbdd` |
| Consumidores | Backend `IA_reto_back` y, de forma indirecta, `IA_reto_front` |

## Contenido

| Archivo | Proposito |
| --- | --- |
| `config.toml` | Configuracion local del stack Supabase |
| `migrations/20260329130000_initial_schema.sql` | Esquema base completo |
| `seed.sql` | Catalogos, parametros y tarifas minimas |
| `.branches/`, `.temp/`, `snippets/` | Archivos auxiliares del entorno local |

## Puertos locales

| Servicio | Puerto |
| --- | --- |
| API Supabase | `54321` |
| Postgres | `54322` |
| Studio | `54323` |

## Flujo recomendado

```bash
cd supabase
supabase start
supabase db reset
```

## Arranque como repo independiente

```bash
git clone https://github.com/javierhospital-sofka/IA_reto_bbdd
cd IA_reto_bbdd
supabase start
supabase db reset
```

## Docker en este repo

Este repo no usa un `Dockerfile` manual porque Supabase CLI ya levanta el stack completo mediante contenedores Docker oficiales.

En otras palabras, el arranque portable de este repo es:

1. Tener Docker instalado.
2. Tener Supabase CLI instalado.
3. Ejecutar `supabase start`.

Eso descarga y ejecuta contenedores locales para API, Postgres y Studio usando la configuracion de [supabase/config.toml](config.toml).

Despues, configurar el backend con:

- `SUPABASE_URL=http://127.0.0.1:54321`
- `SUPABASE_SERVICE_ROLE_KEY=<service-role-key>`

## Orden recomendado de arranque en equipos nuevos

1. Clonar este repo.
2. Ejecutar `supabase start`.
3. Ejecutar `supabase db reset` para aplicar migracion y seeds.
4. Clonar y levantar `IA_reto_back` apuntando a esta instancia.
5. Clonar y levantar `IA_reto_front` apuntando al backend.

## Principios del modelo

| Principio | Aplicacion |
| --- | --- |
| Agregado raiz | `quotes` es la fuente de verdad funcional |
| Escrituras parciales | Cada seccion persiste en su propia tabla |
| Versionado optimista | La version vive en `quotes.version` |
| Trazabilidad | El calculo deja total por folio y desglose por ubicacion |
| Compatibilidad evolutiva | Las coberturas admiten formato legado y `defaults/byLocation` |

## Tablas operativas

### Resumen rapido

| Tabla | Proposito | Clave funcional |
| --- | --- | --- |
| `quotes` | Folio raiz y metadatos principales | `numero_folio` |
| `quote_location_layouts` | Layout de captura de ubicaciones | `quote_id` |
| `quote_locations` | Ubicaciones del folio | `quote_id + indice` |
| `quote_location_guarantees` | Garantias o sumas aseguradas por ubicacion | `quote_location_id` |
| `quote_coverage_options` | Coberturas del folio y overrides por ubicacion | `quote_id` |
| `quote_calculations` | Resultado consolidado del folio | `quote_id` |
| `quote_location_premiums` | Resultado por ubicacion | `quote_calculation_id + quote_location_id` |

### `quotes`

| Columna | Tipo | Uso |
| --- | --- | --- |
| `id` | `uuid` | PK |
| `numero_folio` | `text` | Identidad visible del folio |
| `estado_cotizacion` | `text` | Estado de negocio |
| `version` | `integer` | Control de concurrencia |
| `fecha_ultima_actualizacion` | `timestamptz` | Fecha funcional de actualizacion |
| `datos_asegurado` | `jsonb` | Payload del asegurado |
| `clasificacion_riesgo` | `text` | Clasificacion comercial |
| `tipo_negocio` | `text` | Tipo de negocio |
| `codigo_agente` | `text` | Agente asignado |
| `metadata` | `jsonb` | Metadatos operativos |
| `created_at` | `timestamptz` | Auditoria |
| `updated_at` | `timestamptz` | Auditoria |

### `quote_locations`

| Columna | Tipo | Uso |
| --- | --- | --- |
| `id` | `uuid` | PK |
| `quote_id` | `uuid` | FK a `quotes` |
| `indice` | `integer` | Identidad funcional dentro del folio |
| `nombre_ubicacion` | `text` | Nombre operativo |
| `direccion` | `text` | Direccion |
| `codigo_postal` | `text` | Codigo postal tarifable |
| `estado`, `municipio`, `colonia`, `ciudad` | `text` | Datos geograficos |
| `tipo_constructivo` | `text` | Dato tecnico |
| `nivel` | `integer` | Piso o nivel |
| `anio_construccion` | `integer` | Antiguedad |
| `giro_codigo` | `text` | Codigo de negocio |
| `giro_clave_incendio` | `text` | Clave tarifaria |
| `zona_catastrofica` | `text` | Dato tecnico complementario |
| `estado_validacion` | `text` | `pendiente`, `completa`, `incompleta` |
| `alertas_bloqueantes` | `jsonb` | Alertas operativas |
| `raw_payload` | `jsonb` | Espacio de extensibilidad |

Restriccion importante:

| Restriccion | Motivo |
| --- | --- |
| `unique (quote_id, indice)` | Garantiza una sola ubicacion por indice dentro del folio |

### `quote_location_guarantees`

| Columna | Tipo | Uso |
| --- | --- | --- |
| `quote_location_id` | `uuid` | FK a ubicacion |
| `guarantee_code` | `text` | Codigo de garantia |
| `guarantee_name` | `text` | Nombre opcional |
| `insured_amount` | `numeric(16,2)` | Suma asegurada |
| `deductible` | `jsonb` | Deducible estructurado |
| `metadata` | `jsonb` | Datos extra |

### `quote_coverage_options`

Tabla para coberturas del folio y sus overrides por ubicacion.

| Columna | Tipo | Uso |
| --- | --- | --- |
| `quote_id` | `uuid` | FK unica al folio |
| `options` | `jsonb` | Envelope de coberturas |
| `created_at` | `timestamptz` | Auditoria |
| `updated_at` | `timestamptz` | Auditoria |

Shape recomendado de `options`:

| Nodo | Uso |
| --- | --- |
| `defaults` | Coberturas por defecto del folio |
| `byLocation` | Overrides por `indice` de ubicacion |

Ejemplo:

```json
{
	"defaults": {
		"incendioEdificios": { "aplicar": true }
	},
	"byLocation": {
		"2": {
			"robo": { "aplicar": true },
			"equipoElectronico": { "aplicar": false }
		}
	}
}
```

### `quote_calculations`

| Columna | Tipo | Uso |
| --- | --- | --- |
| `quote_id` | `uuid` | FK unica al folio |
| `prima_neta` | `numeric(16,2)` | Total neto |
| `prima_comercial` | `numeric(16,2)` | Total comercial |
| `calculation_breakdown` | `jsonb` | Desglose agregado |
| `warnings` | `jsonb` | Advertencias globales |
| `calculated_at` | `timestamptz` | Fecha de calculo |

### `quote_location_premiums`

| Columna | Tipo | Uso |
| --- | --- | --- |
| `quote_calculation_id` | `uuid` | FK al calculo consolidado |
| `quote_location_id` | `uuid` | FK a la ubicacion |
| `es_calculable` | `boolean` | Indica si la ubicacion entro al calculo |
| `prima_neta` | `numeric(16,2)` | Prima neta de la ubicacion |
| `prima_comercial` | `numeric(16,2)` | Prima comercial de la ubicacion |
| `breakdown` | `jsonb` | Desglose tecnico por coberturas |
| `warnings` | `jsonb` | Advertencias de la ubicacion |

## Catalogos tecnicos

### Catalogos de negocio

| Tabla | Uso |
| --- | --- |
| `risk_classifications` | Clasificacion de riesgo |
| `guarantees_catalog` | Catalogo de garantias |
| `subscribers_catalog` | Suscriptores |
| `agents_catalog` | Agentes |
| `business_lines_catalog` | Giros y `clave_incendio` |

### Parametros y tarifas

| Tabla | Uso |
| --- | --- |
| `parametros_calculo` | Factores globales del calculo |
| `tarifas_incendio` | Tasa base por giro y tipo constructivo |
| `tarifas_cat` | Tasa TEV por zona CAT |
| `tarifa_fhm` | Cuota FHM |
| `factores_equipo_electronico` | Factor tecnico adicional |

### Geografia tecnica

| Tabla | Uso |
| --- | --- |
| `catalogo_cp_zonas` | Relacion CP con estado/municipio/zonas |
| `dim_zona_tev` | Catalogo de zonas TEV |
| `dim_zona_fhm` | Catalogo de zonas FHM |

## Relaciones importantes

| Origen | Destino | Tipo |
| --- | --- | --- |
| `quotes.id` | `quote_location_layouts.quote_id` | 1 a 1 funcional |
| `quotes.id` | `quote_locations.quote_id` | 1 a N |
| `quote_locations.id` | `quote_location_guarantees.quote_location_id` | 1 a N |
| `quotes.id` | `quote_coverage_options.quote_id` | 1 a 1 |
| `quotes.id` | `quote_calculations.quote_id` | 1 a 1 |
| `quote_calculations.id` | `quote_location_premiums.quote_calculation_id` | 1 a N |
| `quote_locations.id` | `quote_location_premiums.quote_location_id` | 1 a N |

## Seeds disponibles

El archivo [seed.sql](seed.sql) inserta registros minimos para desarrollo:

| Grupo | Tablas |
| --- | --- |
| Parametros | `parametros_calculo` |
| Clasificaciones | `risk_classifications` |
| Garantias | `guarantees_catalog` |
| Actores | `subscribers_catalog`, `agents_catalog` |
| Giros | `business_lines_catalog` |
| Geografia | `catalogo_cp_zonas`, `dim_zona_tev`, `dim_zona_fhm` |
| Tarifas | `tarifas_incendio`, `tarifas_cat`, `tarifa_fhm`, `factores_equipo_electronico` |

## Indices y restricciones ya creados

| Objeto | Uso |
| --- | --- |
| `quotes_numero_folio_idx` | Busqueda por folio |
| `quote_locations_quote_id_idx` | Consulta de ubicaciones por folio |
| `quote_locations_codigo_postal_idx` | Cruce tecnico por codigo postal |
| `quote_locations_quote_id_indice_key` | Unicidad de ubicacion por indice |

## Secuencia de persistencia del calculo

| Paso | Operacion |
| --- | --- |
| 1 | Leer folio, ubicaciones y coberturas |
| 2 | Resolver coberturas efectivas por ubicacion |
| 3 | Insertar o actualizar `quote_calculations` |
| 4 | Reemplazar `quote_location_premiums` del calculo vigente |
| 5 | Actualizar estado, version y fechas en `quotes` |

## Relacion con el resto del workspace

- Backend: [../backend/README.md](../backend/README.md)
- Frontend: [../frontend/README.md](../frontend/README.md)
