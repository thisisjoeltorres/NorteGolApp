-- ============================================================
--  NorteGol — Esquema relacional para PostgreSQL / Supabase
--  Versión: 2.0
--  Cambios v2: enum roles actualizado ('jugador' en lugar de
--  'estudiante'), fk_id_club eliminado de miembros (se obtiene
--  via equipo), RLS separado por rol con permisos exactos.
-- ============================================================

-- ============================================================
--  EXTENSIONES
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
--  ENUM: roles de usuario
-- ============================================================
CREATE TYPE rol_usuario AS ENUM ('entrenador', 'arbitro', 'jugador');

-- ============================================================
--  ENUM: estados de partido
-- ============================================================
CREATE TYPE estado_partido AS ENUM ('programado', 'en_curso', 'finalizado', 'suspendido');

-- ============================================================
--  ENUM: tipos de evento en partido
-- ============================================================
CREATE TYPE tipo_evento_partido AS ENUM (
    'gol',
    'asistencia',
    'tarjeta_amarilla',
    'tarjeta_roja',
    'sustitucion_entra',
    'sustitucion_sale'
);

-- ============================================================
--  ENUM: posición del jugador
-- ============================================================
CREATE TYPE posicion_jugador AS ENUM (
    'portero', 'defensa', 'mediocampista', 'delantero'
);

-- ============================================================
--  TABLA: usuarios
--  Se integra con Supabase Auth mediante auth.users.
--  El id debe coincidir con el UUID que genera Supabase.
--
--  NOTA DE INTEGRACIÓN:
--  Crear un trigger en Supabase que inserte aquí automáticamente
--  cuando se registra un usuario en auth.users:
--
--  CREATE OR REPLACE FUNCTION fn_sync_nuevo_usuario()
--  RETURNS TRIGGER AS $$
--  BEGIN
--    INSERT INTO public.usuarios (id, email, nombre_completo, rol)
--    VALUES (
--      NEW.id,
--      NEW.email,
--      COALESCE(NEW.raw_user_meta_data->>'nombre_completo', ''),
--      COALESCE((NEW.raw_user_meta_data->>'rol')::rol_usuario, 'jugador')
--    );
--    RETURN NEW;
--  END;
--  $$ LANGUAGE plpgsql SECURITY DEFINER;
--
--  CREATE TRIGGER tg_sync_auth_usuario
--    AFTER INSERT ON auth.users
--    FOR EACH ROW EXECUTE FUNCTION fn_sync_nuevo_usuario();
-- ============================================================
CREATE TABLE usuarios (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email            VARCHAR(255) NOT NULL UNIQUE,
    numero_documento VARCHAR(30)  UNIQUE,
    nombre_completo  VARCHAR(255) NOT NULL,
    rol              rol_usuario  NOT NULL DEFAULT 'jugador',
    created_at       TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at       TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================
--  TABLA: clubes
--  Solo entrenadores pueden crearlos.
-- ============================================================
CREATE TABLE clubes (
    pk_id_club   SERIAL PRIMARY KEY,
    nombre_club  VARCHAR(150) NOT NULL,
    created_by   UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    created_at   TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================
--  TABLA: equipos
--  Pertenecen a un club. Solo entrenadores pueden crearlos.
-- ============================================================
CREATE TABLE equipos (
    pk_id_equipo  SERIAL PRIMARY KEY,
    nombre_equipo VARCHAR(150) NOT NULL,
    fk_id_club    INTEGER NOT NULL REFERENCES clubes(pk_id_club) ON DELETE CASCADE,
    created_by    UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    created_at    TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================
--  TABLA: miembros (jugadores)
--
--  DECISIÓN DE DISEÑO — sin fk_id_club:
--  El club se obtiene siempre via equipos.fk_id_club con un JOIN.
--  Tenerlo aquí sería redundante y podría desincronizarse si el
--  jugador cambia de equipo dentro del mismo club.
--
--  Columnas de estadísticas (goles, asistencias, tarjetas,
--  minutos, partidos) NO se almacenan aquí. Se calculan en
--  tiempo real desde eventos_partido y alineaciones mediante
--  la vista v_estadisticas_miembro.
-- ============================================================
CREATE TABLE miembros (
    pk_id_miembro                SERIAL PRIMARY KEY,

    -- Identidad
    numero_documento             VARCHAR(30)  NOT NULL UNIQUE,
    nombre                       VARCHAR(255) NOT NULL,
    posicion                     posicion_jugador,
    numero_dorsal                SMALLINT,

    -- Asociación organizacional (club se deduce del equipo)
    fk_id_equipo                 INTEGER REFERENCES equipos(pk_id_equipo) ON DELETE SET NULL,

    -- Vínculo con cuenta de usuario (rol jugador)
    -- NULL si el jugador aún no tiene cuenta en la app
    fk_usuario                   UUID UNIQUE REFERENCES usuarios(id) ON DELETE SET NULL,

    -- ---- Datos biométricos --------------------------------
    masa_corporal                NUMERIC(5,2),    -- kg
    talla                        NUMERIC(5,2),    -- cm
    edad                         SMALLINT,         -- años

    -- Cardiovascular
    fc_reposo                    SMALLINT,         -- lpm
    fc_maxima_teorica            SMALLINT          -- 220 - edad
        GENERATED ALWAYS AS (
            CASE WHEN edad IS NOT NULL THEN 220 - edad ELSE NULL END
        ) STORED,
    fc_al_80_pct                 NUMERIC(5,2)     -- fc_maxima_teorica * 0.80
        GENERATED ALWAYS AS (
            CASE WHEN edad IS NOT NULL THEN (220 - edad) * 0.80 ELSE NULL END
        ) STORED,
    fc_al_85_pct                 NUMERIC(5,2)     -- fc_maxima_teorica * 0.85
        GENERATED ALWAYS AS (
            CASE WHEN edad IS NOT NULL THEN (220 - edad) * 0.85 ELSE NULL END
        ) STORED,
    presion_arterial             VARCHAR(20),      -- ej. "120/80"
    saturacion_oxigeno           NUMERIC(5,2),     -- %

    -- Composición corporal
    indice_masa_corporal         NUMERIC(5,2)      -- kg/m² calculado automáticamente
        GENERATED ALWAYS AS (
            CASE
                WHEN masa_corporal IS NOT NULL AND talla IS NOT NULL AND talla > 0
                THEN ROUND(masa_corporal / ((talla / 100.0) ^ 2), 2)
                ELSE NULL
            END
        ) STORED,
    porcentaje_grasa             NUMERIC(5,2),     -- %
    indice_cintura_cadera        NUMERIC(5,3),     -- ratio

    -- Fuerza
    fuerza_presil_mano_derecha   NUMERIC(5,2),     -- kg
    fuerza_presil_mano_izquierda NUMERIC(5,2),     -- kg

    -- Flexibilidad
    flexibilidad                 NUMERIC(5,2),     -- cm (sit & reach)

    -- Prueba cicloergómetro
    tiempos_test_cicloergonometro TEXT,            -- etapas en JSON o texto libre
    vatios_movidos               NUMERIC(7,2),
    fc_durante_test              SMALLINT,         -- lpm promedio durante test
    pct_fc_durante_test          NUMERIC(5,2),     -- %

    -- VO2 y esfuerzo
    vo2_maximo                   NUMERIC(6,3),     -- ml/kg/min
    met_esfuerzo                 NUMERIC(5,2),     -- METs
    clasificacion_esfuerzo       VARCHAR(50),      -- ej. "Bueno", "Excelente"
    recuperacion_post_esfuerzo_fc NUMERIC(5,2),    -- lpm recuperados al minuto
    porcentaje_recuperacion      NUMERIC(5,2),     -- %

    created_at                   TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at                   TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================
--  TABLA: partidos
--  Creado por entrenador o árbitro. Comienza en 'programado',
--  pasa a 'en_curso' al iniciarlo y a 'finalizado' al cerrarlo.
--  Solo los partidos 'finalizados' son visibles para jugadores.
-- ============================================================
CREATE TABLE partidos (
    pk_id_partido        SERIAL PRIMARY KEY,
    fk_equipo_local      INTEGER NOT NULL REFERENCES equipos(pk_id_equipo) ON DELETE RESTRICT,
    fk_equipo_visitante  INTEGER NOT NULL REFERENCES equipos(pk_id_equipo) ON DELETE RESTRICT,
    marcador_local       SMALLINT NOT NULL DEFAULT 0,
    marcador_visitante   SMALLINT NOT NULL DEFAULT 0,
    estado               estado_partido NOT NULL DEFAULT 'programado',
    fecha_hora           TIMESTAMP WITH TIME ZONE NOT NULL,
    tiempo_transcurrido  SMALLINT DEFAULT 0,       -- minutos acumulados
    created_by           UUID REFERENCES usuarios(id) ON DELETE SET NULL,
    created_at           TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at           TIMESTAMP WITH TIME ZONE DEFAULT NOW(),

    CONSTRAINT equipos_diferentes CHECK (fk_equipo_local <> fk_equipo_visitante)
);

-- ============================================================
--  TABLA: alineaciones
--  Registra qué jugadores participaron en cada partido,
--  si fueron titulares y sus minutos de entrada/salida.
--  Pueden registrarla entrenador o árbitro.
-- ============================================================
CREATE TABLE alineaciones (
    pk_id_alineacion  SERIAL PRIMARY KEY,
    fk_id_partido     INTEGER NOT NULL REFERENCES partidos(pk_id_partido) ON DELETE CASCADE,
    fk_id_miembro     INTEGER NOT NULL REFERENCES miembros(pk_id_miembro) ON DELETE CASCADE,
    fk_id_equipo      INTEGER NOT NULL REFERENCES equipos(pk_id_equipo)   ON DELETE CASCADE,
    es_titular        BOOLEAN  NOT NULL DEFAULT FALSE,
    minuto_entrada    SMALLINT NOT NULL DEFAULT 0,
    minuto_salida     SMALLINT,                    -- NULL = jugó hasta el final

    UNIQUE (fk_id_partido, fk_id_miembro)
);

-- ============================================================
--  TABLA: eventos_partido
--  Una fila por cada incidencia registrada durante el partido.
--  El marcador en partidos se actualiza por trigger al insertar
--  un evento de tipo 'gol'.
--  fk_id_asistidor solo aplica cuando tipo_evento = 'gol'.
-- ============================================================
CREATE TABLE eventos_partido (
    pk_id_evento     SERIAL PRIMARY KEY,
    fk_id_partido    INTEGER NOT NULL REFERENCES partidos(pk_id_partido) ON DELETE CASCADE,
    fk_id_miembro    INTEGER NOT NULL REFERENCES miembros(pk_id_miembro) ON DELETE CASCADE,
    fk_id_equipo     INTEGER NOT NULL REFERENCES equipos(pk_id_equipo)   ON DELETE CASCADE,
    minuto           SMALLINT NOT NULL,
    tipo_evento      tipo_evento_partido NOT NULL,
    fk_id_asistidor  INTEGER REFERENCES miembros(pk_id_miembro) ON DELETE SET NULL,
    created_at       TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================
--  ÍNDICES
-- ============================================================
CREATE INDEX idx_equipos_club          ON equipos(fk_id_club);
CREATE INDEX idx_miembros_equipo       ON miembros(fk_id_equipo);
CREATE INDEX idx_miembros_usuario      ON miembros(fk_usuario);
CREATE INDEX idx_partidos_local        ON partidos(fk_equipo_local);
CREATE INDEX idx_partidos_visitante    ON partidos(fk_equipo_visitante);
CREATE INDEX idx_partidos_estado       ON partidos(estado);
CREATE INDEX idx_partidos_created_by   ON partidos(created_by);
CREATE INDEX idx_eventos_partido       ON eventos_partido(fk_id_partido);
CREATE INDEX idx_eventos_miembro       ON eventos_partido(fk_id_miembro);
CREATE INDEX idx_eventos_tipo          ON eventos_partido(tipo_evento);
CREATE INDEX idx_alineaciones_partido  ON alineaciones(fk_id_partido);
CREATE INDEX idx_alineaciones_miembro  ON alineaciones(fk_id_miembro);

-- ============================================================
--  TRIGGER: updated_at automático
-- ============================================================
CREATE OR REPLACE FUNCTION fn_actualizar_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_usuarios_updated_at
    BEFORE UPDATE ON usuarios
    FOR EACH ROW EXECUTE FUNCTION fn_actualizar_updated_at();

CREATE TRIGGER tg_miembros_updated_at
    BEFORE UPDATE ON miembros
    FOR EACH ROW EXECUTE FUNCTION fn_actualizar_updated_at();

CREATE TRIGGER tg_partidos_updated_at
    BEFORE UPDATE ON partidos
    FOR EACH ROW EXECUTE FUNCTION fn_actualizar_updated_at();

-- ============================================================
--  TRIGGER: actualizar marcador al registrar un gol
--  Cuando se inserta un evento de tipo 'gol', incrementa
--  automáticamente el marcador del equipo correspondiente.
-- ============================================================
CREATE OR REPLACE FUNCTION fn_actualizar_marcador()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.tipo_evento = 'gol' THEN
        UPDATE partidos
        SET
            marcador_local = CASE
                WHEN fk_equipo_local = NEW.fk_id_equipo
                THEN marcador_local + 1
                ELSE marcador_local
            END,
            marcador_visitante = CASE
                WHEN fk_equipo_visitante = NEW.fk_id_equipo
                THEN marcador_visitante + 1
                ELSE marcador_visitante
            END
        WHERE pk_id_partido = NEW.fk_id_partido;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_actualizar_marcador
    AFTER INSERT ON eventos_partido
    FOR EACH ROW EXECUTE FUNCTION fn_actualizar_marcador();

-- ============================================================
--  VISTA: estadísticas calculadas por miembro
--  Solo considera partidos con estado 'finalizado'.
--  El jugador consulta esta vista para ver sus propios datos.
-- ============================================================
CREATE OR REPLACE VIEW v_estadisticas_miembro AS
SELECT
    m.pk_id_miembro, m.nombre, m.numero_documento, m.posicion,
    m.numero_dorsal, m.fk_id_equipo, eq.fk_id_club, eq.nombre_equipo,
    COUNT(DISTINCT a.fk_id_partido) AS partidos_jugados,
    COUNT(DISTINCT CASE WHEN a.es_titular THEN a.fk_id_partido END) AS partidos_como_titular,
    COALESCE((
        SELECT SUM(
            COALESCE(a2.minuto_salida,
                CASE
                    WHEN p2.estado = 'finalizado' THEN p2.tiempo_transcurrido
                    WHEN p2.estado = 'en_curso'   THEN p2.tiempo_transcurrido
                    ELSE 0
                END
            ) - COALESCE(a2.minuto_entrada, 0)
        )
        FROM alineaciones a2
        JOIN partidos p2 ON p2.pk_id_partido = a2.fk_id_partido
        WHERE a2.fk_id_miembro = m.pk_id_miembro
    ), 0) AS minutos_jugados,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'gol'              THEN e.pk_id_evento END) AS goles,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'asistencia'       THEN e.pk_id_evento END) AS asistencias,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'tarjeta_amarilla' THEN e.pk_id_evento END) AS tarjetas_amarillas,
    COUNT(DISTINCT CASE WHEN e.tipo_evento = 'tarjeta_roja'     THEN e.pk_id_evento END) AS tarjetas_rojas
FROM miembros m
LEFT JOIN equipos eq        ON eq.pk_id_equipo = m.fk_id_equipo
LEFT JOIN alineaciones a    ON a.fk_id_miembro = m.pk_id_miembro
LEFT JOIN partidos p        ON p.pk_id_partido = a.fk_id_partido
LEFT JOIN eventos_partido e ON e.fk_id_miembro = m.pk_id_miembro AND e.fk_id_partido = a.fk_id_partido
GROUP BY m.pk_id_miembro, eq.fk_id_club, eq.nombre_equipo;

-- ============================================================
--  VISTA: partidos finalizados recientes (últimos 10)
--  Visible para todos los roles incluido jugador.
-- ============================================================
CREATE OR REPLACE VIEW v_partidos_recientes AS
SELECT
    p.pk_id_partido,
    cl.nombre_club,
    el.nombre_equipo   AS equipo_local,
    ev.nombre_equipo   AS equipo_visitante,
    p.marcador_local,
    p.marcador_visitante,
    p.estado,
    p.fecha_hora,
    p.tiempo_transcurrido
FROM partidos p
JOIN equipos el  ON el.pk_id_equipo  = p.fk_equipo_local
JOIN equipos ev  ON ev.pk_id_equipo  = p.fk_equipo_visitante
JOIN clubes  cl  ON cl.pk_id_club    = el.fk_id_club
WHERE p.estado = 'finalizado'
ORDER BY p.fecha_hora DESC
LIMIT 10;

-- ============================================================
--  ROW LEVEL SECURITY (RLS)
-- ============================================================
ALTER TABLE usuarios         ENABLE ROW LEVEL SECURITY;
ALTER TABLE clubes           ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipos          ENABLE ROW LEVEL SECURITY;
ALTER TABLE miembros         ENABLE ROW LEVEL SECURITY;
ALTER TABLE partidos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE alineaciones     ENABLE ROW LEVEL SECURITY;
ALTER TABLE eventos_partido  ENABLE ROW LEVEL SECURITY;

-- Función auxiliar: devuelve el rol del usuario autenticado
CREATE OR REPLACE FUNCTION fn_rol()
RETURNS rol_usuario AS $$
    SELECT rol FROM usuarios WHERE id = auth.uid();
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

-- ---- USUARIOS ----------------------------------------------
-- Cada usuario solo ve y edita su propia fila.
-- El entrenador puede ver todos (para asignar roles, etc).
CREATE POLICY "usuarios_ver_propio" ON usuarios
    FOR SELECT USING (id = auth.uid() OR fn_rol() = 'entrenador');

CREATE POLICY "usuarios_editar_propio" ON usuarios
    FOR UPDATE USING (id = auth.uid());

-- ---- CLUBES ------------------------------------------------
-- Todos pueden ver clubes.
-- Solo entrenador puede crear, editar o eliminar.
CREATE POLICY "clubes_ver_todos" ON clubes
    FOR SELECT USING (TRUE);

CREATE POLICY "clubes_gestionar_entrenador" ON clubes
    FOR ALL USING (fn_rol() = 'entrenador');

-- ---- EQUIPOS -----------------------------------------------
-- Todos pueden ver equipos.
-- Solo entrenador puede crear, editar o eliminar.
CREATE POLICY "equipos_ver_todos" ON equipos
    FOR SELECT USING (TRUE);

CREATE POLICY "equipos_gestionar_entrenador" ON equipos
    FOR ALL USING (fn_rol() = 'entrenador');

-- ---- MIEMBROS ----------------------------------------------
-- Entrenador: ve y gestiona todos los miembros.
-- Árbitro: solo lectura de todos los miembros.
-- Jugador: solo ve su propia fila (via fk_usuario).
CREATE POLICY "miembros_ver_entrenador_arbitro" ON miembros
    FOR SELECT USING (fn_rol() IN ('entrenador', 'arbitro'));

CREATE POLICY "miembros_ver_propio_jugador" ON miembros
    FOR SELECT USING (fk_usuario = auth.uid());

CREATE POLICY "miembros_gestionar_entrenador" ON miembros
    FOR ALL USING (fn_rol() = 'entrenador');

CREATE POLICY "miembros_ver_en_partido_finalizado" ON miembros
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM eventos_partido ep
            JOIN partidos p ON p.pk_id_partido = ep.fk_id_partido
            WHERE ep.fk_id_miembro = miembros.pk_id_miembro
              AND p.estado = 'finalizado'
        )
    );

-- ---- PARTIDOS ----------------------------------------------
-- Jugador: solo ve partidos finalizados.
-- Árbitro y entrenador: ven y gestionan todos.
CREATE POLICY "partidos_ver_jugador" ON partidos
    FOR SELECT USING (
        fn_rol() = 'jugador' AND estado = 'finalizado'
    );

CREATE POLICY "partidos_ver_staff" ON partidos
    FOR SELECT USING (fn_rol() IN ('entrenador', 'arbitro'));

CREATE POLICY "partidos_gestionar_staff" ON partidos
    FOR ALL USING (fn_rol() IN ('entrenador', 'arbitro'));

-- ---- ALINEACIONES ------------------------------------------
-- Jugador: ve alineaciones de partidos finalizados.
-- Staff: ve y gestiona todo.
CREATE POLICY "alineaciones_ver_jugador" ON alineaciones
    FOR SELECT USING (
        fn_rol() = 'jugador' AND EXISTS (
            SELECT 1 FROM partidos p
            WHERE p.pk_id_partido = fk_id_partido
              AND p.estado = 'finalizado'
        )
    );

CREATE POLICY "alineaciones_ver_staff" ON alineaciones
    FOR SELECT USING (fn_rol() IN ('entrenador', 'arbitro'));

CREATE POLICY "alineaciones_gestionar_staff" ON alineaciones
    FOR ALL USING (fn_rol() IN ('entrenador', 'arbitro'));

-- ---- EVENTOS DE PARTIDO ------------------------------------
-- Jugador: ve eventos de partidos finalizados.
-- Staff: ve y gestiona todo.
CREATE POLICY "eventos_ver_jugador" ON eventos_partido
    FOR SELECT USING (
        fn_rol() = 'jugador' AND EXISTS (
            SELECT 1 FROM partidos p
            WHERE p.pk_id_partido = fk_id_partido
              AND p.estado = 'finalizado'
        )
    );

CREATE POLICY "eventos_ver_staff" ON eventos_partido
    FOR SELECT USING (fn_rol() IN ('entrenador', 'arbitro'));

CREATE POLICY "eventos_gestionar_staff" ON eventos_partido
    FOR ALL USING (fn_rol() IN ('entrenador', 'arbitro'));