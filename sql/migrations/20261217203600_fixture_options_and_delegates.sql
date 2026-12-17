-- Soporte para múltiples opciones de fixture (borrador, fijado, seleccionado) y 2 delegados por equipo

CREATE TABLE public.fixture_options (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tournament_id BIGINT NOT NULL REFERENCES public.tournaments(id) ON DELETE CASCADE,
  label TEXT NOT NULL CHECK (char_length(trim(label)) > 0 AND char_length(label) <= 100),
  team_count INTEGER NOT NULL CHECK (team_count >= 2 AND team_count <= 24),
  days_count INTEGER NOT NULL CHECK (days_count >= 1 AND days_count <= 14),
  days_config JSONB NOT NULL,
  matches_data JSONB NOT NULL,
  audit_data JSONB NOT NULL,
  is_locked BOOLEAN NOT NULL DEFAULT FALSE,
  is_selected BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX fixture_options_tournament_idx
  ON public.fixture_options (tournament_id, team_count, created_at DESC);

CREATE TRIGGER fixture_options_set_updated_at
  BEFORE UPDATE ON public.fixture_options
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.fixture_options ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.tournaments
  ADD COLUMN IF NOT EXISTS active_fixture_id BIGINT NULL REFERENCES public.fixture_options(id) ON DELETE SET NULL;

ALTER TABLE public.team_slots
  ADD COLUMN IF NOT EXISTS delegate_one TEXT NOT NULL DEFAULT '' CHECK (char_length(delegate_one) <= 120),
  ADD COLUMN IF NOT EXISTS delegate_two TEXT NOT NULL DEFAULT '' CHECK (char_length(delegate_two) <= 120);
