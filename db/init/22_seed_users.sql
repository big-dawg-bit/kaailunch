-- KaaiLunch: testgebruikers
-- ENKEL TESTDATA. Alle personen, e-mailadressen en entra_oid's zijn verzonnen.
-- Het domein .test bestaat niet echt, dus er kan nooit mail naartoe vertrekken.

-- Studenten en docenten loggen in via Microsoft (Entra ID): ze hebben een
-- entra_oid en geen wachtwoord. Elk heeft een andere voorkeurstaal (nl, fr, en),
-- zodat de drie talen van de app getest kunnen worden.
INSERT INTO users (name, email, role, auth_provider, entra_oid, prefers_vegetarian, preferred_language) VALUES
    ('Lina Peeters',      'lina.peeters@student.kaailunch.test',      'student', 'entra_id', 'cf5c759f-89a8-4279-8acc-0253e139a293', TRUE,  'nl'),
    ('Youssef El Amrani', 'youssef.elamrani@student.kaailunch.test',  'student', 'entra_id', '378f36b0-3113-4ac7-b776-a95f15f32c8f', FALSE, 'fr'),
    ('Sarah Janssens',    'sarah.janssens@kaailunch.test',            'teacher', 'entra_id', 'b974c411-f608-4c61-94dd-582b41d5df94', FALSE, 'en');

-- De keuken logt in met werkmail en wachtwoord. password_hash is een bcrypt-hash
-- (cost 10) van het testwachtwoord "Keuken2026!". Dit wachtwoord staat hier in
-- klare tekst en mag dus nooit in productie gebruikt worden.
INSERT INTO users (name, email, role, auth_provider, password_hash) VALUES
    ('Marc De Smet', 'keuken@kaailunch.test', 'kitchen', 'local',
     '$2a$10$imhidEQBpFxccCxEdMVBUe4hpXz4/RfkYOWN/b16w2BnZ9xsf5bLG');

-- Lina is vegetarisch en heeft allergenen ingevuld in haar profiel. De id's
-- worden op naam opgezocht: een tikfout geeft NULL en laat het script falen.
INSERT INTO user_allergen (user_id, allergen_id)
SELECT (SELECT id FROM users     WHERE email = v.email),
       (SELECT id FROM allergens WHERE name  = v.allergen)
FROM (VALUES
    ('lina.peeters@student.kaailunch.test', 'Noten'),
    ('lina.peeters@student.kaailunch.test', 'Pinda''s')
) AS v (email, allergen);
