-- Add yellow and red card tracking per team per match
ALTER TABLE public.matches
  ADD COLUMN IF NOT EXISTS home_yellow_cards integer NOT NULL DEFAULT 0 CHECK (home_yellow_cards >= 0),
  ADD COLUMN IF NOT EXISTS away_yellow_cards integer NOT NULL DEFAULT 0 CHECK (away_yellow_cards >= 0),
  ADD COLUMN IF NOT EXISTS home_red_cards integer NOT NULL DEFAULT 0 CHECK (home_red_cards >= 0),
  ADD COLUMN IF NOT EXISTS away_red_cards integer NOT NULL DEFAULT 0 CHECK (away_red_cards >= 0);
