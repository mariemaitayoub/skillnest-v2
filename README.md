# SkillNest V2

Application web d'apprentissage en ligne (PHP + MySQL + Docker Compose).

## Lancer le projet

```bash
docker compose up -d --build
```

- Application web : http://localhost:8080
- Base MySQL (depuis la machine hôte) : `127.0.0.1:3308` (base `skillnest`, utilisateur `root`, mot de passe `root`)

## Structure du projet

- `sql/schema.sql` : création des tables (`categories`, `courses`, `users`, `lessons`, `enrollments`)
- `sql/seed.sql` : données de test
- `sql/queries.sql` : requêtes multi-tables (`INNER JOIN`, `LEFT JOIN`, `COUNT`, `SUM`, `GROUP BY`, `HAVING`)
- `src/config/database.php` : connexion PDO à MySQL
- `src/index.php` : catalogue des cours publiés (avec catégorie)
- `src/cours.php` : détail d'un cours, leçons dans l'ordre et inscription
- `src/mes-cours.php` : liste des cours de l'apprenant connecté avec sa progression
- `src/login.php`, `src/register.php`, `src/logout.php` : gestion simple de compte et session

---

## Normalisation : pourquoi éviter la colonne `students_count` / `nombre_inscrit` ?

Dans la **V1**, la table `courses` stockait directement un compteur statique : `nombre_inscrit` (équivalent de `students_count`).

Dans la **V2**, les inscriptions réelles sont enregistrées dans la table `enrollments` (une ligne = un apprenant inscrit à un cours).

Si l'on compare les deux avec la requête :

```sql
SELECT
    c.id,
    c.titre,
    c.nombre_inscrit AS students_count_v1,
    COUNT(e.id) AS inscriptions_reelles,
    (c.nombre_inscrit - COUNT(e.id)) AS ecart
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.id, c.titre, c.nombre_inscrit;
```

On observe un écart immédiat (par exemple, le cours *HTML5 & CSS3 : Les Bases* affiche `320` dans `nombre_inscrit` alors qu'il n'y a que `2` inscriptions réelles dans `enrollments`).

### Pourquoi une même information ne doit être stockée qu'à un seul endroit

1. **Éviter les données incohérentes (anomalie de mise à jour)** : si un utilisateur s'inscrit ou se désinscrit dans `enrollments` et qu'on oublie de modifier `courses.nombre_inscrit`, les deux chiffres se contredisent.
2. **Source unique de vérité (Single Source of Truth)** : le nombre d'inscrits est une **donnée calculée** (dérivée). La table `enrollments` suffit pour l'obtenir à tout moment avec `COUNT(e.id)` et `LEFT JOIN`.
3. **Code plus simple et fiable** : pas besoin de maintenir des compteurs manuellement à chaque `INSERT` ou `DELETE` sur `enrollments`.
