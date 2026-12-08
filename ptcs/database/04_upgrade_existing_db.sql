-- =====================================================================
-- EduNest | OPTIONAL upgrade for a database you created BEFORE the "Skills & Tips" feature.
-- Adds the skill.tip column and fills the default tips. Run it ONCE:
--     mysql -u root -p ptcs < database/04_upgrade_existing_db.sql
-- (A fresh install via 01_schema.sql already has this column: do not run this file.)
-- The app also adds the column by itself on start-up, so this file is only a manual alternative.
-- =====================================================================
USE ptcs;
ALTER TABLE skill ADD COLUMN tip TEXT;
UPDATE skill SET tip = 'Read a picture book together for 15 minutes daily and ask the child to retell it.' WHERE name = 'Literacy' AND tip IS NULL;
UPDATE skill SET tip = 'Count everyday objects (steps, fruits) and practise simple sorting games.' WHERE name = 'Numeracy' AND tip IS NULL;
UPDATE skill SET tip = 'Try drawing, colouring, bead threading and playdough for 10 minutes a day.' WHERE name = 'Motor Skills' AND tip IS NULL;
UPDATE skill SET tip = 'Arrange short group play and practise taking turns and saying please/thank you.' WHERE name = 'Social Skills' AND tip IS NULL;
