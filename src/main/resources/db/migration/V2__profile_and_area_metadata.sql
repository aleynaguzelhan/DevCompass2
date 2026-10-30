-- These columns were added after the original schema was created.
-- IF NOT EXISTS allows this migration to upgrade databases already updated by Hibernate.
ALTER TABLE kullanicilar
    ADD COLUMN IF NOT EXISTS egitim_asamasi VARCHAR(30);

ALTER TABLE ogrenme_alanlari
    ADD COLUMN IF NOT EXISTS sira INTEGER;

ALTER TABLE ogrenme_alanlari
    ADD COLUMN IF NOT EXISTS kategori VARCHAR(50);
