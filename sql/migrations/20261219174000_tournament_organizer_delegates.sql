-- Sector organizador del campeonato y sus 2 delegados organizadores (independientes de los equipos participantes)

ALTER TABLE public.tournaments
  ADD COLUMN IF NOT EXISTS organizer_sector TEXT NOT NULL DEFAULT '' CHECK (char_length(organizer_sector) <= 120),
  ADD COLUMN IF NOT EXISTS organizer_delegate_one TEXT NOT NULL DEFAULT '' CHECK (char_length(organizer_delegate_one) <= 120),
  ADD COLUMN IF NOT EXISTS organizer_delegate_two TEXT NOT NULL DEFAULT '' CHECK (char_length(organizer_delegate_two) <= 120);
