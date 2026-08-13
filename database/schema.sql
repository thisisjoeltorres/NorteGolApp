-- =============================================================================
-- NORTEGOL - ESQUEMA DE BASE DE DATOS Y FUNCIONES (SUPABASE / POSTGRESQL)
-- Proyecto de Gestión Deportiva y Análisis Biométrico
-- Universidad de Pamplona - Sede Villa del Rosario
-- =============================================================================

-- 1. EXTENSIONES
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. TIPOS ENUM PERSONALIZADOS
DO $$ BEGIN
    CREATE TYPE public.rol_usuario AS ENUM ('admin', 'entrenador', 'jugador');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE public.posicion_jugador AS ENUM ('Portero', 'Defensa', 'Mediocampista', 'Delantero');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE public.estado_partido AS ENUM ('programado', 'en_vivo', 'finalizado', 'suspendido');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE TYPE public.tipo_evento_partido AS ENUM ('gol', 'asistencia', 'tarjeta_amarilla', 'tarjeta_roja', 'falta', 'sustitucion');
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- 3. TABLAS PRINCIPALES

-- 3.1. Usuarios (Perfil extendido)
CREATE TABLE IF NOT EXISTS public.usuarios (
    id UUID NOT NULL PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR NOT NULL UNIQUE,
    nombre_completo VARCHAR NOT NULL,
    numero_documento VARCHAR UNIQUE,
    rol public.rol_usuario NOT NULL DEFAULT 'jugador'::public.rol_usuario,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.2. Clubes
CREATE TABLE IF NOT EXISTS public.clubes (
    pk_id_club SERIAL PRIMARY KEY,
    nombre_club VARCHAR NOT NULL,
    created_by UUID REFERENCES public.usuarios(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.3. Equipos
CREATE TABLE IF NOT EXISTS public.equipos (
    pk_id_equipo SERIAL PRIMARY KEY,
    nombre_equipo VARCHAR NOT NULL,
    fk_id_club INTEGER NOT NULL REFERENCES public.clubes(pk_id_club) ON DELETE CASCADE,
    created_by UUID REFERENCES public.usuarios(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.4. Miembros (Jugadores, Datos Biométricos y Pruebas Físicas)
CREATE TABLE IF NOT EXISTS public.miembros (
    pk_id_miembro SERIAL PRIMARY KEY,
    numero_documento VARCHAR NOT NULL UNIQUE,
    nombre VARCHAR NOT NULL,
    posicion public.posicion_jugador,
    numero_dorsal SMALLINT,
    fk_id_equipo INTEGER REFERENCES public.equipos(pk_id_equipo) ON DELETE SET NULL,
    fk_usuario UUID UNIQUE REFERENCES public.usuarios(id) ON DELETE SET NULL,
    
    -- Mediciones Antropométricas Básicas
    masa_corporal NUMERIC,
    talla NUMERIC,
    edad SMALLINT,
    
    -- Cálculos Fisiológicos Automatizados (Generated Columns)
    fc_reposo SMALLINT,
    fc_maxima_teorica SMALLINT GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN (220 - edad) ELSE NULL END) STORED,
    fc_al_80_pct NUMERIC GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN ((220 - edad)::NUMERIC * 0.80) ELSE NULL END) STORED,
    fc_al_85_pct NUMERIC GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN ((220 - edad)::NUMERIC * 0.85) ELSE NULL END) STORED,
    indice_masa_corporal NUMERIC GENERATED ALWAYS AS (
        CASE WHEN masa_corporal IS NOT NULL AND talla IS NOT NULL AND talla > 0 
             THEN ROUND((masa_corporal / ((talla / 100.0) ^ 2)), 2)
             ELSE NULL 
        END
    ) STORED,
    
    -- Parámetros Físicos Adicionales
    presion_arterial VARCHAR,
    saturacion_oxigeno NUMERIC,
    porcentaje_grasa NUMERIC,
    indice_cintura_cadera NUMERIC,
    fuerza_presil_mano_derecha NUMERIC,
    fuerza_presil_mano_izquierda NUMERIC,
    flexibilidad NUMERIC,
    
    -- Pruebas de Esfuerzo (Cicloergómetro y VO2 Max)
    tiempos_test_cicloergonometro TEXT,
    vatios_movidos NUMERIC,
    fc_durante_test SMALLINT,
    pct_fc_durante_test NUMERIC,
    vo2_maximo NUMERIC,
    met_esfuerzo NUMERIC,
    clasificacion_esfuerzo VARCHAR,
    recuperacion_post_esfuerzo_fc NUMERIC,
    porcentaje_recuperacion NUMERIC,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3.5. Partidos
CREATE TABLE IF NOT EXISTS public.partidos (
    pk_id_partido SERIAL PRIMARY KEY,
    fk_equipo_local INTEGER NOT NULL REFERENCES public.equipos(pk_id_equipo) ON DELETE CASCADE,
    fk_equipo_visitante INTEGER REFERENCES public.equipos(pk_id_equipo) ON DELETE SET NULL,
    nombre_equipo_visitante VARCHAR(150),
    marcador_local SMALLINT NOT NULL DEFAULT 0,
    marcador_visitante SMALLINT NOT NULL DEFAULT 0,
    estado public.estado_partido NOT NULL DEFAULT 'programado'::public.estado_partido,
    fecha_hora TIMESTAMP WITH TIME ZONE NOT NULL,
    hora_inicio TIMESTAMP WITH TIME ZONE,
    tiempo_transcurrido SMALLINT DEFAULT 0,
    created_by UUID REFERENCES public.usuarios(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT chk_visitante CHECK (fk_equipo_visitante IS NOT NULL OR nombre_equipo_visitante IS NOT NULL)
);

-- 3.6. Alineaciones
CREATE TABLE IF NOT EXISTS public.alineaciones (
    pk_id_alineacion SERIAL PRIMARY KEY,
    fk_id_partido INTEGER NOT NULL REFERENCES public.partidos(pk_id_partido) ON DELETE CASCADE,
    fk_id_miembro INTEGER NOT NULL REFERENCES public.miembros(pk_id_miembro) ON DELETE CASCADE,
    fk_id_equipo INTEGER NOT NULL REFERENCES public.equipos(pk_id_equipo) ON DELETE CASCADE,
    es_titular BOOLEAN NOT NULL DEFAULT false,
    minuto_entrada SMALLINT NOT NULL DEFAULT 0,
    minuto_salida SMALLINT
);

-- 3.7. Eventos de Partido
CREATE TABLE IF NOT EXISTS public.eventos_partido (
    pk_id_evento SERIAL PRIMARY KEY,
    fk_id_partido INTEGER NOT NULL REFERENCES public.partidos(pk_id_partido) ON DELETE CASCADE,
    fk_id_miembro INTEGER NOT NULL REFERENCES public.miembros(pk_id_miembro) ON DELETE CASCADE,
    fk_id_equipo INTEGER NOT NULL REFERENCES public.equipos(pk_id_equipo) ON DELETE CASCADE,
    minuto SMALLINT NOT NULL,
    tipo_evento public.tipo_evento_partido NOT NULL,
    fk_id_asistidor INTEGER REFERENCES public.miembros(pk_id_miembro) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. TRIGGERS DE AUTENTICACIÓN Y SINCRONIZACIÓN
CREATE OR REPLACE FUNCTION public.fn_sync_nuevo_usuario()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.usuarios (id, email, nombre_completo, rol)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'nombre_completo', split_part(NEW.email, '@', 1)),
        COALESCE((NEW.raw_user_meta_data->>'rol')::public.rol_usuario, 'jugador')
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;

DROP TRIGGER IF EXISTS tg_sync_auth_usuario ON auth.users;
CREATE TRIGGER tg_sync_auth_usuario
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.fn_sync_nuevo_usuario();

-- 5. FUNCIONES RPC DE AUTENTICACIÓN
CREATE OR REPLACE FUNCTION public.fn_crear_usuario_auth(
    p_email TEXT, p_password TEXT, p_nombre_completo TEXT, p_documento TEXT
) RETURNS UUID AS $$
DECLARE
    v_user_id UUID;
BEGIN
    IF EXISTS (SELECT 1 FROM public.usuarios WHERE numero_documento = p_documento) THEN
        RAISE EXCEPTION 'Ya existe un usuario con el documento %', p_documento;
    END IF;
    IF EXISTS (SELECT 1 FROM auth.users WHERE email = p_email) THEN
        RAISE EXCEPTION 'Ya existe un usuario con ese email: %', p_email;
    END IF;

    v_user_id := gen_random_uuid();

    INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, role, aud, created_at, updated_at, raw_user_meta_data, is_super_admin, raw_app_meta_data)
    VALUES (
        v_user_id, '00000000-0000-0000-0000-000000000000', p_email,
        extensions.crypt(p_password, extensions.gen_salt('bf', 10)),
        NOW(), 'authenticated', 'authenticated', NOW(), NOW(),
        jsonb_build_object('nombre_completo', p_nombre_completo, 'rol', 'jugador'),
        FALSE, jsonb_build_object('provider', 'email', 'providers', ARRAY['email'])
    );

    INSERT INTO auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    VALUES (gen_random_uuid(), v_user_id, p_email, jsonb_build_object('sub', v_user_id::text, 'email', p_email), 'email', NOW(), NOW(), NOW());

    UPDATE public.usuarios SET numero_documento = p_documento WHERE id = v_user_id;
    RETURN v_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;

CREATE OR REPLACE FUNCTION public.fn_email_por_documento(p_documento TEXT)
RETURNS TEXT AS $$
    SELECT email FROM public.usuarios WHERE numero_documento = trim(p_documento) LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE SET search_path = public;

CREATE OR REPLACE FUNCTION public.fn_eliminar_usuario_auth(p_user_id UUID)
RETURNS VOID AS $$
BEGIN
    DELETE FROM auth.identities WHERE user_id = p_user_id;
    DELETE FROM auth.users WHERE id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth;

-- 6. SEGURIDAD Y POLÍTICAS RLS (ROW LEVEL SECURITY)
ALTER TABLE public.usuarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clubes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.equipos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.miembros ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.partidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alineaciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.eventos_partido ENABLE ROW LEVEL SECURITY;

-- Políticas predeterminadas de lectura
DROP POLICY IF EXISTS "usuarios_ver_propio" ON public.usuarios;
CREATE POLICY "usuarios_ver_propio" ON public.usuarios FOR SELECT USING (id = auth.uid());

DROP POLICY IF EXISTS "Permitir lectura de clubes a autenticados" ON public.clubes;
CREATE POLICY "Permitir lectura de clubes a autenticados" ON public.clubes FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Permitir lectura de equipos a autenticados" ON public.equipos;
CREATE POLICY "Permitir lectura de equipos a autenticados" ON public.equipos FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Permitir lectura de miembros a autenticados" ON public.miembros;
CREATE POLICY "Permitir lectura de miembros a autenticados" ON public.miembros FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Permitir lectura de partidos a autenticados" ON public.partidos;
CREATE POLICY "Permitir lectura de partidos a autenticados" ON public.partidos FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Permitir lectura de alineaciones a autenticados" ON public.alineaciones;
CREATE POLICY "Permitir lectura de alineaciones a autenticados" ON public.alineaciones FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "Permitir lectura de eventos a autenticados" ON public.eventos_partido;
CREATE POLICY "Permitir lectura de eventos a autenticados" ON public.eventos_partido FOR SELECT TO authenticated USING (true);