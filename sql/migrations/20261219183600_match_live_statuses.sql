-- Soporte para seguimiento en tiempo real de partidos (1er tiempo, entretiempo, 2do tiempo, finalizado)

ALTER TABLE public.matches
  DROP CONSTRAINT IF EXISTS matches_status_check;

ALTER TABLE public.matches
  ADD CONSTRAINT matches_status_check
  CHECK (status IN ('scheduled', 'first_half', 'halftime', 'second_half', 'played'));
