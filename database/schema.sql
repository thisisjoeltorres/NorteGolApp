-- ============================================================
--  NorteGol — Schema final consolidado
--  Compatible con Supabase (PostgreSQL 15+)
-- ============================================================

-- ── Extensiones ───────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ── Enums ─────────────────────────────────────────────────────
CREATE TYPE public.estado_partido AS ENUM (
    'programado', 'en_curso', 'finalizado', 'suspendido'
);

CREATE TYPE public.posicion_jugador AS ENUM (
    'portero', 'defensa', 'mediocampista', 'delantero'
);

CREATE TYPE public.rol_usuario AS ENUM (
    'entrenador', 'arbitro', 'jugador'
);

CREATE TYPE public.tipo_evento_partido AS ENUM (
    'gol', 'asistencia', 'tarjeta_amarilla', 'tarjeta_roja',
    'sustitucion_entra', 'sustitucion_sale', 'autogol'
);

-- ── Funciones Generales ───────────────────────────────────────

CREATE FUNCTION public.fn_actualizar_marcador() RETURNS trigger
    LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.tipo_evento = 'gol' THEN
        UPDATE partidos SET
            marcador_local     = CASE WHEN fk_equipo_local     = NEW.fk_id_equipo THEN marcador_local     + 1 ELSE marcador_local     END,
            marcador_visitante = CASE WHEN fk_equipo_visitante = NEW.fk_id_equipo THEN marcador_visitante + 1 ELSE marcador_visitante END
        WHERE pk_id_partido = NEW.fk_id_partido;
    END IF;
    RETURN NEW;
END;
$$;

CREATE FUNCTION public.fn_actualizar_updated_at() RETURNS trigger
    LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

-- ── Tablas ────────────────────────────────────────────────────

CREATE TABLE public.usuarios (
    id               uuid DEFAULT extensions.uuid_generate_v4() NOT NULL,
    email            character varying(255) NOT NULL,
    nombre_completo  character varying(255) NOT NULL,
    rol              public.rol_usuario DEFAULT 'jugador' NOT NULL,
    created_at       timestamp with time zone DEFAULT now(),
    updated_at       timestamp with time zone DEFAULT now(),
    numero_documento character varying(30)
);

CREATE TABLE public.clubes (
    pk_id_club  integer NOT NULL,
    nombre_club character varying(150) NOT NULL,
    created_by  uuid,
    created_at  timestamp with time zone DEFAULT now()
);
CREATE SEQUENCE public.clubes_pk_id_club_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.clubes_pk_id_club_seq OWNED BY public.clubes.pk_id_club;
ALTER TABLE ONLY public.clubes ALTER COLUMN pk_id_club SET DEFAULT nextval('public.clubes_pk_id_club_seq'::regclass);

CREATE TABLE public.equipos (
    pk_id_equipo  integer NOT NULL,
    nombre_equipo character varying(150) NOT NULL,
    fk_id_club    integer NOT NULL,
    created_by    uuid,
    created_at    timestamp with time zone DEFAULT now()
);
CREATE SEQUENCE public.equipos_pk_id_equipo_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.equipos_pk_id_equipo_seq OWNED BY public.equipos.pk_id_equipo;
ALTER TABLE ONLY public.equipos ALTER COLUMN pk_id_equipo SET DEFAULT nextval('public.equipos_pk_id_equipo_seq'::regclass);

CREATE TABLE public.miembros (
    pk_id_miembro                integer NOT NULL,
    numero_documento             character varying(30) NOT NULL,
    nombre                       character varying(255) NOT NULL,
    posicion                     public.posicion_jugador,
    numero_dorsal                smallint,
    fk_id_equipo                 integer,
    fk_usuario                   uuid,
    masa_corporal                numeric(5,2),
    talla                        numeric(5,2),
    edad                         smallint,
    fc_reposo                    smallint,
    fc_maxima_teorica            smallint GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN (220 - edad) ELSE NULL END) STORED,
    fc_al_80_pct                 numeric(5,2) GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN ((220 - edad)::numeric * 0.80) ELSE NULL END) STORED,
    fc_al_85_pct                 numeric(5,2) GENERATED ALWAYS AS (CASE WHEN edad IS NOT NULL THEN ((220 - edad)::numeric * 0.85) ELSE NULL END) STORED,
    presion_arterial             character varying(20),
    saturacion_oxigeno           numeric(5,2),
    indice_masa_corporal         numeric(5,2) GENERATED ALWAYS AS (CASE WHEN masa_corporal IS NOT NULL AND talla IS NOT NULL AND talla > 0 THEN round(masa_corporal / ((talla / 100.0) ^ 2), 2) ELSE NULL END) STORED,
    porcentaje_grasa             numeric(5,2),
    indice_cintura_cadera        numeric(5,3),
    fuerza_presil_mano_derecha   numeric(5,2),
    fuerza_presil_mano_izquierda numeric(5,2),
    flexibilidad                 numeric(5,2),
    tiempos_test_cicloergonometro text,
    vatios_movidos               numeric(7,2),
    fc_durante_test              smallint,
    pct_fc_durante_test          numeric(5,2),
    vo2_maximo                   numeric(6,3),
    met_esfuerzo                 numeric(5,2),
    clasificacion_esfuerzo       character varying(50),
    recuperacion_post_esfuerzo_fc numeric(5,2),
    porcentaje_recuperacion      numeric(5,2),
    password_temporal            text,
    created_at                   timestamp with time zone DEFAULT now(),
    updated_at                   timestamp with time zone DEFAULT now()
);
CREATE SEQUENCE public.miembros_pk_id_miembro_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.miembros_pk_id_miembro_seq OWNED BY public.miembros.pk_id_miembro;
ALTER TABLE ONLY public.miembros ALTER COLUMN pk_id_miembro SET DEFAULT nextval('public.miembros_pk_id_miembro_seq'::regclass);

CREATE TABLE public.partidos (
    pk_id_partido           integer NOT NULL,
    fk_equipo_local         integer NOT NULL,
    fk_equipo_visitante     integer,
    marcador_local          smallint DEFAULT 0 NOT NULL,
    marcador_visitante      smallint DEFAULT 0 NOT NULL,
    estado                  public.estado_partido DEFAULT 'programado' NOT NULL,
    fecha_hora              timestamp with time zone NOT NULL,
    tiempo_transcurrido     smallint DEFAULT 0,
    created_by              uuid,
    created_at              timestamp with time zone DEFAULT now(),
    updated_at              timestamp with time zone DEFAULT now(),
    nombre_equipo_visitante character varying(150),
    hora_inicio             timestamp with time zone,
    CONSTRAINT chk_visitante CHECK (fk_equipo_visitante IS NOT NULL OR nombre_equipo_visitante IS NOT NULL),
    CONSTRAINT equipos_diferentes CHECK (fk_equipo_local <> fk_equipo_visitante)
);
CREATE SEQUENCE public.partidos_pk_id_partido_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.partidos_pk_id_partido_seq OWNED BY public.partidos.pk_id_partido;
ALTER TABLE ONLY public.partidos ALTER COLUMN pk_id_partido SET DEFAULT nextval('public.partidos_pk_id_partido_seq'::regclass);

CREATE TABLE public.alineaciones (
    pk_id_alineacion integer NOT NULL,
    fk_id_partido    integer NOT NULL,
    fk_id_miembro    integer NOT NULL,
    fk_id_equipo     integer NOT NULL,
    es_titular       boolean DEFAULT false NOT NULL,
    minuto_entrada   smallint DEFAULT 0 NOT NULL,
    minuto_salida    smallint
);
CREATE SEQUENCE public.alineaciones_pk_id_alineacion_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.alineaciones_pk_id_alineacion_seq OWNED BY public.alineaciones.pk_id_alineacion;
ALTER TABLE ONLY public.alineaciones ALTER COLUMN pk_id_alineacion SET DEFAULT nextval('public.alineaciones_pk_id_alineacion_seq'::regclass);

CREATE TABLE public.eventos_partido (
    pk_id_evento    integer NOT NULL,
    fk_id_partido   integer NOT NULL,
    fk_id_miembro   integer NOT NULL,
    fk_id_equipo    integer NOT NULL,
    minuto          smallint NOT NULL,
    tipo_evento     public.tipo_evento_partido NOT NULL,
    fk_id_asistidor integer,
    created_at      timestamp with time zone DEFAULT now()
);
CREATE SEQUENCE public.eventos_partido_pk_id_evento_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.eventos_partido_pk_id_evento_seq OWNED BY public.eventos_partido.pk_id_evento;
ALTER TABLE ONLY public.eventos_partido ALTER COLUMN pk_id_evento SET DEFAULT nextval('public.eventos_partido_pk_id_evento_seq'::regclass);

-- ── Primary Keys ──────────────────────────────────────────────
ALTER TABLE ONLY public.usuarios        ADD CONSTRAINT usuarios_pkey               PRIMARY KEY (id);
ALTER TABLE ONLY public.usuarios        ADD CONSTRAINT usuarios_email_key           UNIQUE (email);
ALTER TABLE ONLY public.usuarios        ADD CONSTRAINT usuarios_numero_documento_key UNIQUE (numero_documento);
ALTER TABLE ONLY public.clubes          ADD CONSTRAINT clubes_pkey                 PRIMARY KEY (pk_id_club);
ALTER TABLE ONLY public.equipos         ADD CONSTRAINT equipos_pkey                PRIMARY KEY (pk_id_equipo);
ALTER TABLE ONLY public.miembros        ADD CONSTRAINT miembros_pkey               PRIMARY KEY (pk_id_miembro);
ALTER TABLE ONLY public.miembros        ADD CONSTRAINT miembros_numero_documento_key UNIQUE (numero_documento);
ALTER TABLE ONLY public.miembros        ADD CONSTRAINT miembros_fk_usuario_key     UNIQUE (fk_usuario);
ALTER TABLE ONLY public.partidos        ADD CONSTRAINT partidos_pkey               PRIMARY KEY (pk_id_partido);
ALTER TABLE ONLY public.alineaciones    ADD CONSTRAINT alineaciones_pkey           PRIMARY KEY (pk_id_alineacion);
ALTER TABLE ONLY public.alineaciones    ADD CONSTRAINT alineaciones_fk_id_partido_fk_id_miembro_key UNIQUE (fk_id_partido, fk_id_miembro);
ALTER TABLE ONLY public.eventos_partido ADD CONSTRAINT eventos_partido_pkey        PRIMARY KEY (pk_id_evento);

-- ── Foreign Keys ──────────────────────────────────────────────
ALTER TABLE ONLY public.clubes          ADD CONSTRAINT clubes_created_by_fkey              FOREIGN KEY (created_by)          REFERENCES public.usuarios(id)  ON DELETE SET NULL;
ALTER TABLE ONLY public.equipos         ADD CONSTRAINT equipos_fk_id_club_fkey             FOREIGN KEY (fk_id_club)          REFERENCES public.clubes(pk_id_club) ON DELETE CASCADE;
ALTER TABLE ONLY public.equipos         ADD CONSTRAINT equipos_created_by_fkey             FOREIGN KEY (created_by)          REFERENCES public.usuarios(id)  ON DELETE SET NULL;
ALTER TABLE ONLY public.miembros        ADD CONSTRAINT miembros_fk_id_equipo_fkey          FOREIGN KEY (fk_id_equipo)        REFERENCES public.equipos(pk_id_equipo) ON DELETE SET NULL;
ALTER TABLE ONLY public.miembros        ADD CONSTRAINT miembros_fk_usuario_fkey            FOREIGN KEY (fk_usuario)          REFERENCES public.usuarios(id)  ON DELETE SET NULL;
ALTER TABLE ONLY public.partidos        ADD CONSTRAINT partidos_fk_equipo_local_fkey       FOREIGN KEY (fk_equipo_local)     REFERENCES public.equipos(pk_id_equipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.partidos        ADD CONSTRAINT partidos_fk_equipo_visitante_fkey   FOREIGN KEY (fk_equipo_visitante) REFERENCES public.equipos(pk_id_equipo) ON DELETE RESTRICT;
ALTER TABLE ONLY public.partidos        ADD CONSTRAINT partidos_created_by_fkey            FOREIGN KEY (created_by)          REFERENCES public.usuarios(id)  ON DELETE SET NULL;
ALTER TABLE ONLY public.alineaciones    ADD CONSTRAINT alineaciones_fk_id_partido_fkey     FOREIGN KEY (fk_id_partido)       REFERENCES public.partidos(pk_id_partido) ON DELETE CASCADE;
ALTER TABLE ONLY public.alineaciones    ADD CONSTRAINT alineaciones_fk_id_miembro_fkey     FOREIGN KEY (fk_id_miembro)       REFERENCES public.miembros(pk_id_miembro) ON DELETE CASCADE;
ALTER TABLE ONLY public.alineaciones    ADD CONSTRAINT alineaciones_fk_id_equipo_fkey      FOREIGN KEY (fk_id_equipo)        REFERENCES public.equipos(pk_id_equipo)   ON DELETE CASCADE;
ALTER TABLE ONLY public.eventos_partido ADD CONSTRAINT eventos_partido_fk_id_partido_fkey  FOREIGN KEY (fk_id_partido)       REFERENCES public.partidos(pk_id_partido) ON DELETE CASCADE;
ALTER TABLE ONLY public.eventos_partido ADD CONSTRAINT eventos_partido_fk_id_miembro_fkey  FOREIGN KEY (fk_id_miembro)       REFERENCES public.miembros(pk_id_miembro) ON DELETE CASCADE;
ALTER TABLE ONLY public.eventos_partido ADD CONSTRAINT eventos_partido_fk_id_equipo_fkey   FOREIGN KEY (fk_id_equipo)        REFERENCES public.equipos(pk_id_equipo)   ON DELETE CASCADE;
ALTER TABLE ONLY public.eventos_partido ADD CONSTRAINT eventos_partido_fk_id_asistidor_fkey FOREIGN KEY (fk_id_asistidor)    REFERENCES public.miembros(pk_id_miembro) ON DELETE SET NULL;

-- ── Funciones de Autenticación y Sincronización ───────────────

CREATE FUNCTION public.fn_crear_usuario_auth(p_email text, p_password text, p_nombre_completo text, p_documento text)
    RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public', 'auth', 'extensions' AS $$
DECLARE v_user_id UUID;
BEGIN
    IF EXISTS (SELECT 1 FROM public.usuarios WHERE numero_documento = p_documento) THEN
        RAISE EXCEPTION 'Ya existe un usuario con el documento %', p_documento;
    END IF;
    IF EXISTS (SELECT 1 FROM auth.users WHERE email = p_email) THEN
        RAISE EXCEPTION 'Ya existe un usuario con ese email: %', p_email;
    END IF;
    v_user_id := gen_random_uuid();
    INSERT INTO auth.users (
        id, instance_id, email, encrypted_password,
        email_confirmed_at, role, aud, created_at, updated_at,
        raw_user_meta_data, is_super_admin, raw_app_meta_data
    ) VALUES (
        v_user_id, '00000000-0000-0000-0000-000000000000',
        p_email, extensions.crypt(p_password, extensions.gen_salt('bf', 10)),
        NOW(), 'authenticated', 'authenticated', NOW(), NOW(),
        jsonb_build_object('nombre_completo', p_nombre_completo, 'rol', 'jugador'),
        FALSE, jsonb_build_object('provider', 'email', 'providers', ARRAY['email'])
    );
    INSERT INTO auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    VALUES (gen_random_uuid(), v_user_id, p_email, jsonb_build_object('sub', v_user_id::text, 'email', p_email), 'email', NOW(), NOW(), NOW());
    UPDATE public.usuarios SET numero_documento = p_documento WHERE id = v_user_id;
    RETURN v_user_id;
END;
$$;

CREATE FUNCTION public.fn_eliminar_usuario_auth(p_user_id uuid)
    RETURNS void LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public', 'auth' AS $$
BEGIN
    DELETE FROM auth.identities WHERE user_id = p_user_id;
    DELETE FROM auth.users      WHERE id      = p_user_id;
END;
$$;

CREATE FUNCTION public.fn_email_por_documento(p_documento text)
    RETURNS text LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public' AS $$
    SELECT email FROM public.usuarios WHERE numero_documento = trim(p_documento) LIMIT 1;
$$;

-- Obtener rol del usuario autenticado (con search_path seguro)
CREATE OR REPLACE FUNCTION public.fn_rol() RETURNS public.rol_usuario
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public' AS $$
    SELECT rol FROM public.usuarios WHERE id = auth.uid();
$$;

-- Sincronizar usuario desde auth.users a public.usuarios (incluye soporte para numero_documento)
CREATE OR REPLACE FUNCTION public.fn_sync_nuevo_usuario() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
    v_documento text;
BEGIN
    -- Vamos a extraer el documento cortando todo lo que este antes del '@'.
    v_documento := split_part(NEW.email, '@', 1);

    -- Insertamos el usuario ya con el documento extraído del correo
    INSERT INTO public.usuarios (id, email, nombre_completo, rol, numero_documento)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'nombre_completo', v_documento),
        COALESCE((NEW.raw_user_meta_data->>'rol')::rol_usuario, 'jugador'),
        v_documento
    )
    ON CONFLICT (id) DO UPDATE SET
        nombre_completo = EXCLUDED.nombre_completo,
        rol = EXCLUDED.rol,
        numero_documento = EXCLUDED.numero_documento;

    RETURN NEW;
END;
$$;

-- ── Índices ───────────────────────────────────────────────────
CREATE INDEX idx_alineaciones_miembro  ON public.alineaciones    USING btree (fk_id_miembro);
CREATE INDEX idx_alineaciones_partido  ON public.alineaciones    USING btree (fk_id_partido);
CREATE INDEX idx_equipos_club          ON public.equipos         USING btree (fk_id_club);
CREATE INDEX idx_eventos_miembro       ON public.eventos_partido USING btree (fk_id_miembro);
CREATE INDEX idx_eventos_partido       ON public.eventos_partido USING btree (fk_id_partido);
CREATE INDEX idx_eventos_tipo          ON public.eventos_partido USING btree (tipo_evento);
CREATE INDEX idx_miembros_equipo       ON public.miembros        USING btree (fk_id_equipo);
CREATE INDEX idx_miembros_usuario      ON public.miembros        USING btree (fk_usuario);
CREATE INDEX idx_partidos_created_by   ON public.partidos        USING btree (created_by);
CREATE INDEX idx_partidos_en_curso     ON public.partidos        USING btree (estado) WHERE estado = 'en_curso';
CREATE INDEX idx_partidos_estado       ON public.partidos        USING btree (estado);
CREATE INDEX idx_partidos_local        ON public.partidos        USING btree (fk_equipo_local);
CREATE INDEX idx_partidos_visitante    ON public.partidos        USING btree (fk_equipo_visitante);

-- ── Triggers ──────────────────────────────────────────────────
CREATE TRIGGER tg_actualizar_marcador  AFTER INSERT ON public.eventos_partido FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_marcador();
CREATE TRIGGER tg_miembros_updated_at  BEFORE UPDATE ON public.miembros        FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_updated_at();
CREATE TRIGGER tg_partidos_updated_at  BEFORE UPDATE ON public.partidos        FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_updated_at();
CREATE TRIGGER tg_usuarios_updated_at  BEFORE UPDATE ON public.usuarios        FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_updated_at();

CREATE TRIGGER tg_sync_auth_usuario AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.fn_sync_nuevo_usuario();

-- ── Vistas ────────────────────────────────────────────────────
CREATE VIEW public.v_estadisticas_miembro AS
SELECT
    m.pk_id_miembro, m.nombre, m.numero_documento, m.posicion,
    m.numero_dorsal, m.fk_id_equipo, eq.fk_id_club, eq.nombre_equipo,
    COUNT(DISTINCT a.fk_id_partido) AS partidos_jugados,
    COUNT(DISTINCT CASE WHEN a.es_titular THEN a.fk_id_partido ELSE NULL END) AS partidos_como_titular,
    COALESCE((
        SELECT SUM(
            COALESCE(a2.minuto_salida::integer,
                CASE
                    WHEN p2.estado = 'finalizado' THEN p2.tiempo_transcurrido::integer
                    WHEN p2.estado = 'en_curso'   THEN p2.tiempo_transcurrido::integer
                    ELSE 0
                END
            ) - COALESCE(a2.minuto_entrada::integer, 0)
        )
        FROM public.alineaciones a2
        JOIN public.partidos p2 ON p2.pk_id_partido = a2.fk_id_partido
        WHERE a2.fk_id_miembro = m.pk_id_miembro
    ), 0) AS minutos_jugados,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'gol'              THEN e.pk_id_evento ELSE NULL END) AS goles,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'asistencia'       THEN e.pk_id_evento ELSE NULL END) AS asistencias,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'tarjeta_amarilla' THEN e.pk_id_evento ELSE NULL END) AS tarjetas_amarillas,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'tarjeta_roja'     THEN e.pk_id_evento ELSE NULL END) AS tarjetas_rojas
FROM public.miembros m
LEFT JOIN public.equipos eq        ON eq.pk_id_equipo = m.fk_id_equipo
LEFT JOIN public.alineaciones a    ON a.fk_id_miembro = m.pk_id_miembro
LEFT JOIN public.partidos p        ON p.pk_id_partido = a.fk_id_partido
LEFT JOIN public.eventos_partido e ON e.fk_id_miembro = m.pk_id_miembro AND e.fk_id_partido = a.fk_id_partido
GROUP BY m.pk_id_miembro, eq.fk_id_club, eq.nombre_equipo;

CREATE VIEW public.v_partidos_recientes AS
SELECT p.pk_id_partido, cl.nombre_club,
    el.nombre_equipo AS equipo_local,
    ev.nombre_equipo AS equipo_visitante,
    p.marcador_local, p.marcador_visitante,
    p.estado, p.fecha_hora, p.tiempo_transcurrido
FROM public.partidos p
JOIN  public.equipos el ON el.pk_id_equipo = p.fk_equipo_local
LEFT JOIN public.equipos ev ON ev.pk_id_equipo = p.fk_equipo_visitante
JOIN  public.clubes  cl ON cl.pk_id_club   = el.fk_id_club
WHERE p.estado = 'finalizado'
ORDER BY p.fecha_hora DESC
LIMIT 10;

-- ── Row Level Security (RLS) ──────────────────────────────────
-- 1. Activar RLS en las tablas (incluyendo usuarios)
ALTER TABLE public.usuarios        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clubes          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.equipos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.miembros        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.partidos        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alineaciones    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.eventos_partido ENABLE ROW LEVEL SECURITY;

-- 2. Cambiar las vistas a SECURITY INVOKER (para que respeten el RLS del usuario que las consulta)
ALTER VIEW public.v_estadisticas_miembro SET (security_invoker = true);
ALTER VIEW public.v_partidos_recientes SET (security_invoker = true);

-- usuarios (Políticas actualizadas para permitir edición por Entrenador)
CREATE POLICY usuarios_ver_todos ON public.usuarios
FOR SELECT TO authenticated
USING (true);

CREATE POLICY usuarios_editar_entrenador ON public.usuarios
FOR UPDATE TO authenticated
USING (
    auth.uid() = id OR public.fn_rol() = 'entrenador'
)
WITH CHECK (
    auth.uid() = id OR public.fn_rol() = 'entrenador'
);

-- clubes
CREATE POLICY clubes_ver_todos            ON public.clubes FOR SELECT USING (true);
CREATE POLICY clubes_gestionar_entrenador ON public.clubes USING (public.fn_rol() = 'entrenador');

-- equipos
CREATE POLICY equipos_ver_todos            ON public.equipos FOR SELECT USING (true);
CREATE POLICY equipos_gestionar_entrenador ON public.equipos USING (public.fn_rol() = 'entrenador');

-- miembros
CREATE POLICY miembros_ver_entrenador_arbitro       ON public.miembros FOR SELECT USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));
CREATE POLICY miembros_ver_propio_jugador           ON public.miembros FOR SELECT USING (fk_usuario = auth.uid());
CREATE POLICY miembros_ver_en_partido_finalizado    ON public.miembros FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.eventos_partido ep JOIN public.partidos p ON p.pk_id_partido = ep.fk_id_partido WHERE ep.fk_id_miembro = miembros.pk_id_miembro AND p.estado = 'finalizado')
);
CREATE POLICY miembros_gestionar_entrenador ON public.miembros USING (public.fn_rol() = 'entrenador');

-- partidos
CREATE POLICY partidos_ver_jugador   ON public.partidos FOR SELECT USING (public.fn_rol() = 'jugador' AND estado = 'finalizado');
CREATE POLICY partidos_ver_staff     ON public.partidos FOR SELECT USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));
CREATE POLICY partidos_gestionar_staff ON public.partidos USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));

-- alineaciones
CREATE POLICY alineaciones_ver_jugador ON public.alineaciones FOR SELECT USING (
    public.fn_rol() = 'jugador' AND EXISTS (SELECT 1 FROM public.partidos p WHERE p.pk_id_partido = fk_id_partido AND p.estado = 'finalizado')
);
CREATE POLICY alineaciones_ver_staff       ON public.alineaciones FOR SELECT USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));
CREATE POLICY alineaciones_gestionar_staff ON public.alineaciones USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));

-- eventos_partido
CREATE POLICY eventos_ver_jugador ON public.eventos_partido FOR SELECT USING (
    public.fn_rol() = 'jugador' AND EXISTS (SELECT 1 FROM public.partidos p WHERE p.pk_id_partido = fk_id_partido AND p.estado = 'finalizado')
);
CREATE POLICY eventos_ver_staff       ON public.eventos_partido FOR SELECT USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));
CREATE POLICY eventos_gestionar_staff ON public.eventos_partido USING (public.fn_rol() = ANY (ARRAY['entrenador'::public.rol_usuario, 'arbitro'::public.rol_usuario]));

-- ── Permisos y Grants ─────────────────────────────────────────
GRANT USAGE ON SCHEMA public TO postgres, anon, authenticated, service_role;

-- Permisos sobre tablas
GRANT ALL ON ALL TABLES IN SCHEMA public TO postgres, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon;

-- Permisos sobre secuencias
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO postgres, service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated, anon;

-- Permisos sobre funciones y rutinas
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO postgres, service_role;
GRANT EXECUTE ON ALL ROUTINES IN SCHEMA public TO authenticated, anon;

-- Permisos específicos para funciones SECURITY DEFINER
GRANT EXECUTE ON FUNCTION public.fn_email_por_documento(text) TO anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.fn_crear_usuario_auth(text, text, text, text) FROM PUBLIC, anon;
GRANT  EXECUTE ON FUNCTION public.fn_crear_usuario_auth(text, text, text, text) TO authenticated;
REVOKE EXECUTE ON FUNCTION public.fn_eliminar_usuario_auth(uuid) FROM PUBLIC, anon;
GRANT  EXECUTE ON FUNCTION public.fn_eliminar_usuario_auth(uuid) TO authenticated;

-- Permisos por defecto para futuras tablas y secuencias
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO anon;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE, SELECT ON SEQUENCES TO authenticated, anon;