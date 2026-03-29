insert into public.parametros_calculo (codigo, valor, descripcion)
values
  ('FACTOR_PRIMA_COMERCIAL', '{"factor": 1.18}'::jsonb, 'Factor simple para convertir prima neta en prima comercial'),
  ('RECARGO_DERECHO_POLIZA', '{"monto": 250.00}'::jsonb, 'Cargo fijo inicial de referencia')
on conflict (codigo) do nothing;

insert into public.risk_classifications (codigo, descripcion)
values
  ('RC1', 'Riesgo bajo'),
  ('RC2', 'Riesgo medio'),
  ('RC3', 'Riesgo alto')
on conflict (codigo) do nothing;

insert into public.guarantees_catalog (codigo, descripcion, categoria)
values
  ('INC_EDI', 'Incendio edificios', 'incendio'),
  ('INC_CONT', 'Incendio contenidos', 'incendio'),
  ('CAT_TEV', 'CAT TEV', 'catastrofico'),
  ('CAT_FHM', 'CAT FHM', 'catastrofico'),
  ('EQ_ELEC', 'Equipo electronico', 'especial')
on conflict (codigo) do nothing;

insert into public.subscribers_catalog (codigo, nombre)
values
  ('SUS001', 'Suscriptor central'),
  ('SUS002', 'Suscriptor regional')
on conflict (codigo) do nothing;

insert into public.agents_catalog (codigo, nombre, activo)
values
  ('AG001', 'Agente Demo 1', true),
  ('AG002', 'Agente Demo 2', true)
on conflict (codigo) do nothing;

insert into public.business_lines_catalog (codigo, descripcion, clave_incendio)
values
  ('COM_ALI', 'Comercio de alimentos', 'GIRO-ALIM'),
  ('COM_TEX', 'Comercio textil', 'GIRO-TEXT')
on conflict (codigo) do nothing;

insert into public.catalogo_cp_zonas (codigo_postal, estado, municipio, ciudad, zona_cat, zona_tev, zona_fhm)
values
  ('11000', 'CDMX', 'Miguel Hidalgo', 'Ciudad de Mexico', 'CAT-A', 'TEV-1', 'FHM-1'),
  ('44100', 'JAL', 'Guadalajara', 'Guadalajara', 'CAT-B', 'TEV-2', 'FHM-2')
on conflict (codigo_postal) do nothing;

insert into public.dim_zona_tev (codigo, descripcion)
values
  ('TEV-1', 'Zona TEV 1'),
  ('TEV-2', 'Zona TEV 2')
on conflict (codigo) do nothing;

insert into public.dim_zona_fhm (codigo, descripcion)
values
  ('FHM-1', 'Zona FHM 1'),
  ('FHM-2', 'Zona FHM 2')
on conflict (codigo) do nothing;

insert into public.tarifas_incendio (giro_clave_incendio, tipo_constructivo, tasa, metadata)
values
  ('GIRO-ALIM', 'CONCRETO', 0.014200, '{"moneda":"MXN"}'::jsonb),
  ('GIRO-TEXT', 'ACERO', 0.016800, '{"moneda":"MXN"}'::jsonb)
on conflict do nothing;

insert into public.tarifas_cat (zona_cat, tasa_tev, metadata)
values
  ('CAT-A', 0.003200, '{}'::jsonb),
  ('CAT-B', 0.004100, '{}'::jsonb)
on conflict do nothing;

insert into public.tarifa_fhm (grupo, zona_fhm, cuota, metadata)
values
  ('GRUPO-1', 'FHM-1', 0.001900, '{}'::jsonb),
  ('GRUPO-2', 'FHM-2', 0.002100, '{}'::jsonb)
on conflict do nothing;

insert into public.factores_equipo_electronico (clase, nivel_zona, factor, metadata)
values
  ('A', '1', 1.050000, '{}'::jsonb),
  ('B', '2', 1.120000, '{}'::jsonb)
on conflict do nothing;
