-- =====================================================================
-- Khotwa · STOCKAGE des guides PDF officiels
--
-- Dossier public « guides » (Supabase Storage). La table resources pointe
-- vers ces fichiers, par exemple :
--   https://<projet>.supabase.co/storage/v1/object/public/guides/Guide_Orientations_Bac_2026.pdf
-- Les PDF eux-mêmes s'ajoutent à la main : Storage → guides → Upload file.
-- =====================================================================
insert into storage.buckets (id, name, public)
values ('guides', 'guides', true)
on conflict (id) do update set public = true;
