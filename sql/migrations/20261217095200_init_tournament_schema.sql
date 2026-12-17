-- Esquema inicial del sistema de Campeonato Relámpago
-- Tablas con acceso exclusivo desde el backend NestJS (service_role)

CREATE TABLE public.admins (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email TEXT NOT NULL UNIQUE CHECK (char_length(trim(email)) > 3 AND char_length(email) <= 254),
  display_name TEXT NOT NULL DEFAULT '' CHECK (char_length(display_name) <= 120),
  created_by TEXT NOT NULL DEFAULT 'system' CHECK (char_length(created_by) <= 254),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.tournaments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name TEXT NOT NULL CHECK (char_length(trim(name)) > 0 AND char_length(name) <= 140),
  sport TEXT NOT NULL DEFAULT 'Fútbol' CHECK (char_length(trim(sport)) > 0 AND char_length(sport) <= 60),
  team_count INTEGER NOT NULL CHECK (team_count >= 2 AND team_count <= 24),
  days_count INTEGER NOT NULL DEFAULT 3 CHECK (days_count >= 1 AND days_count <= 14),
  win_points INTEGER NOT NULL DEFAULT 3 CHECK (win_points >= 0),
  draw_points INTEGER NOT NULL DEFAULT 1 CHECK (draw_points >= 0),
  loss_points INTEGER NOT NULL DEFAULT 0 CHECK (loss_points >= 0),
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'active', 'finished')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE public.tournament_days (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tournament_id BIGINT NOT NULL REFERENCES public.tournaments(id) ON DELETE CASCADE,
  day_number INTEGER NOT NULL CHECK (day_number >= 1),
  label TEXT NOT NULL CHECK (char_length(trim(label)) > 0 AND char_length(label) <= 60),
  event_date DATE NULL,
  start_time TEXT NOT NULL CHECK (start_time ~ '^[0-2][0-9]:[0-5][0-9]$'),
  end_time TEXT NOT NULL CHECK (end_time ~ '^[0-2][0-9]:[0-5][0-9]$'),
  match_count INTEGER NOT NULL CHECK (match_count >= 0),
  UNIQUE (tournament_id, day_number)
);

CREATE TABLE public.team_slots (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tournament_id BIGINT NOT NULL REFERENCES public.tournaments(id) ON DELETE CASCADE,
  slot_number INTEGER NOT NULL CHECK (slot_number >= 1),
  placeholder_name TEXT NOT NULL CHECK (char_length(trim(placeholder_name)) > 0 AND char_length(placeholder_name) <= 60),
  real_name TEXT NULL CHECK (real_name IS NULL OR char_length(real_name) <= 100),
  delegation TEXT NOT NULL DEFAULT '' CHECK (char_length(delegation) <= 100),
  color TEXT NOT NULL DEFAULT '#2563eb' CHECK (color ~ '^#[0-9a-fA-F]{6}$'),
  UNIQUE (tournament_id, slot_number)
);

CREATE TABLE public.matches (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tournament_id BIGINT NOT NULL REFERENCES public.tournaments(id) ON DELETE CASCADE,
  day_number INTEGER NOT NULL CHECK (day_number >= 1),
  order_in_day INTEGER NOT NULL CHECK (order_in_day >= 1),
  global_order INTEGER NOT NULL CHECK (global_order >= 1),
  scheduled_time TEXT NOT NULL CHECK (scheduled_time ~ '^[0-2][0-9]:[0-5][0-9]$'),
  home_slot INTEGER NOT NULL CHECK (home_slot >= 1),
  away_slot INTEGER NOT NULL CHECK (away_slot >= 1),
  home_score INTEGER NULL CHECK (home_score IS NULL OR home_score >= 0),
  away_score INTEGER NULL CHECK (away_score IS NULL OR away_score >= 0),
  status TEXT NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'played')),
  notes TEXT NOT NULL DEFAULT '' CHECK (char_length(notes) <= 300),
  CHECK (home_slot <> away_slot)
);

CREATE INDEX tournament_days_tournament_idx ON public.tournament_days (tournament_id, day_number);
CREATE INDEX team_slots_tournament_idx ON public.team_slots (tournament_id, slot_number);
CREATE INDEX matches_tournament_order_idx ON public.matches (tournament_id, day_number, order_in_day);
CREATE INDEX matches_tournament_global_idx ON public.matches (tournament_id, global_order);

CREATE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.set_updated_at() FROM PUBLIC;

CREATE TRIGGER tournaments_set_updated_at
  BEFORE UPDATE ON public.tournaments
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- RLS habilitado sin permisos directos para anon/authenticated (solo backend service_role)
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tournaments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tournament_days ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matches ENABLE ROW LEVEL SECURITY;

-- Administrador inicial
INSERT INTO public.admins (email, display_name, created_by)
VALUES ('sotocruz2k@gmail.com', 'Administrador Principal', 'system')
ON CONFLICT (email) DO NOTHING;
