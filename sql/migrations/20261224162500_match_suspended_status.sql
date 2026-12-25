-- Allow 'suspended' status on matches (counts as played with 0 points for both teams)
ALTER TABLE public.matches
  DROP CONSTRAINT IF EXISTS matches_status_check;

ALTER TABLE public.matches
  ADD CONSTRAINT matches_status_check
  CHECK (status IN ('scheduled', 'first_half', 'halftime', 'second_half', 'played', 'suspended'));
