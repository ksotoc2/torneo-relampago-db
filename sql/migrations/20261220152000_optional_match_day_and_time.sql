-- Permitir partidos en lista única sin día (day_number = 0) ni hora (scheduled_time = '') hasta definirlos manualmente en reunión

ALTER TABLE public.matches
  DROP CONSTRAINT IF EXISTS matches_day_number_check,
  DROP CONSTRAINT IF EXISTS matches_scheduled_time_check;

ALTER TABLE public.matches
  ADD CONSTRAINT matches_day_number_check CHECK (day_number >= 0),
  ADD CONSTRAINT matches_scheduled_time_check CHECK (scheduled_time = '' OR scheduled_time ~ '^[0-2][0-9]:[0-5][0-9]$');
