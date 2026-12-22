USE skillnest;

--  APPRENANT : Cours publiés avec le nom de leur catégorie
--    (INNER JOIN sur 2 tables + ORDER BY)
SELECT c.id, c.titre, c.formateur, c.prix, cat.nom AS categorie
FROM courses c
INNER JOIN categories cat ON c.categorie_id = cat.id
WHERE c.statut = 'publie'
ORDER BY c.titre ASC;

--  APPRENANT : Leçons d'un cours dans l'ordre
--    (INNER JOIN sur 2 tables + ORDER BY)
SELECT c.titre AS cours, l.ordre, l.titre AS lecon, l.duree_minutes
FROM lessons l
INNER JOIN courses c ON l.course_id = c.id
WHERE c.id = 1
ORDER BY l.ordre ASC;

-- APPRENANT : Liste de mes cours avec ma progression
--    (INNER JOIN sur 3 tables + ORDER BY)
SELECT u.nom AS apprenant, c.titre AS cours, e.progress, e.statut, e.enrolled_at
FROM enrollments e
INNER JOIN users u ON e.user_id = u.id
INNER JOIN courses c ON e.course_id = c.id
WHERE u.id = 2
ORDER BY e.enrolled_at DESC;

--  ÉQUIPE : Nombre d'inscrits par cours (0 compris)
--    (LEFT JOIN + COUNT + GROUP BY)
SELECT c.id, c.titre, COUNT(e.id) AS nb_inscrits
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.id, c.titre
ORDER BY nb_inscrits DESC, c.titre ASC;

--  ÉQUIPE : Durée totale des leçons de chaque cours
--    (LEFT JOIN + SUM + GROUP BY)
SELECT c.id, c.titre, COALESCE(SUM(l.duree_minutes), 0) AS duree_totale_minutes
FROM courses c
LEFT JOIN lessons l ON l.course_id = c.id
GROUP BY c.id, c.titre
ORDER BY duree_totale_minutes DESC, c.titre ASC;

-- ÉQUIPE : Apprenants inscrits à au moins 2 cours
--    (INNER JOIN + COUNT + GROUP BY + HAVING)
SELECT u.id, u.nom, u.email, COUNT(e.id) AS nb_cours
FROM users u
INNER JOIN enrollments e ON e.user_id = u.id
WHERE u.role = 'apprenant'
GROUP BY u.id, u.nom, u.email
HAVING COUNT(e.id) >= 2
ORDER BY nb_cours DESC;

--  CONCEPTEUR : Comparer la colonne V1 (nombre_inscrit / students_count)
--    au nombre réel d'inscriptions dans enrollments
SELECT
    c.id,
    c.titre,
    c.nombre_inscrit AS students_count_v1,
    COUNT(e.id) AS inscriptions_reelles,
    (c.nombre_inscrit - COUNT(e.id)) AS ecart
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.id, c.titre, c.nombre_inscrit
ORDER BY c.id ASC;

