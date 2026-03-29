create extension if not exists pgcrypto;

create table if not exists public.quotes (
  id uuid primary key default gen_random_uuid(),
  numero_folio text not null unique,
  estado_cotizacion text not null default 'draft',
  version integer not null default 1,
  fecha_ultima_actualizacion timestamptz not null default now(),
  datos_asegurado jsonb not null default '{}'::jsonb,
  clasificacion_riesgo text,
  tipo_negocio text,
  codigo_agente text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.quote_location_layouts (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null references public.quotes(id) on delete cascade,
  layout jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.quote_locations (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null references public.quotes(id) on delete cascade,
  indice integer not null,
  nombre_ubicacion text,
  direccion text,
  codigo_postal text,
  estado text,
  municipio text,
  colonia text,
  ciudad text,
  tipo_constructivo text,
  nivel integer,
  anio_construccion integer,
  giro_codigo text,
  giro_clave_incendio text,
  zona_catastrofica text,
  estado_validacion text not null default 'pendiente',
  alertas_bloqueantes jsonb not null default '[]'::jsonb,
  raw_payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint quote_locations_quote_id_indice_key unique (quote_id, indice)
);

create table if not exists public.quote_location_guarantees (
  id uuid primary key default gen_random_uuid(),
  quote_location_id uuid not null references public.quote_locations(id) on delete cascade,
  guarantee_code text not null,
  guarantee_name text,
  insured_amount numeric(16, 2),
  deductible jsonb not null default '{}'::jsonb,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.quote_coverage_options (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null unique references public.quotes(id) on delete cascade,
  options jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.quote_calculations (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null unique references public.quotes(id) on delete cascade,
  prima_neta numeric(16, 2) not null default 0,
  prima_comercial numeric(16, 2) not null default 0,
  calculation_breakdown jsonb not null default '{}'::jsonb,
  warnings jsonb not null default '[]'::jsonb,
  calculated_at timestamptz not null default now()
);

create table if not exists public.quote_location_premiums (
  id uuid primary key default gen_random_uuid(),
  quote_calculation_id uuid not null references public.quote_calculations(id) on delete cascade,
  quote_location_id uuid not null references public.quote_locations(id) on delete cascade,
  es_calculable boolean not null default false,
  prima_neta numeric(16, 2) not null default 0,
  prima_comercial numeric(16, 2) not null default 0,
  breakdown jsonb not null default '{}'::jsonb,
  warnings jsonb not null default '[]'::jsonb
);

create table if not exists public.parametros_calculo (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  valor jsonb not null default '{}'::jsonb,
  descripcion text,
  created_at timestamptz not null default now()
);

create table if not exists public.tarifas_incendio (
  id uuid primary key default gen_random_uuid(),
  giro_clave_incendio text not null,
  tipo_constructivo text not null,
  tasa numeric(12, 6) not null,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.tarifas_cat (
  id uuid primary key default gen_random_uuid(),
  zona_cat text not null,
  tasa_tev numeric(12, 6) not null,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.tarifa_fhm (
  id uuid primary key default gen_random_uuid(),
  grupo text not null,
  zona_fhm text not null,
  cuota numeric(12, 6) not null,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.factores_equipo_electronico (
  id uuid primary key default gen_random_uuid(),
  clase text not null,
  nivel_zona text not null,
  factor numeric(12, 6) not null,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.catalogo_cp_zonas (
  id uuid primary key default gen_random_uuid(),
  codigo_postal text not null unique,
  estado text not null,
  municipio text not null,
  ciudad text not null,
  zona_cat text,
  zona_tev text,
  zona_fhm text
);

create table if not exists public.dim_zona_tev (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  descripcion text not null
);

create table if not exists public.dim_zona_fhm (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  descripcion text not null
);

create table if not exists public.risk_classifications (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  descripcion text not null
);

create table if not exists public.guarantees_catalog (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  descripcion text not null,
  categoria text not null
);

create table if not exists public.subscribers_catalog (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  nombre text not null
);

create table if not exists public.agents_catalog (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  nombre text not null,
  activo boolean not null default true
);

create table if not exists public.business_lines_catalog (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  descripcion text not null,
  clave_incendio text not null
);

create index if not exists quotes_numero_folio_idx on public.quotes (numero_folio);
create index if not exists quote_locations_quote_id_idx on public.quote_locations (quote_id);
create index if not exists quote_locations_codigo_postal_idx on public.quote_locations (codigo_postal);
