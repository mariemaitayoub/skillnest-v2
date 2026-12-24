# Documentation — Concepts du Sprint IV (SkillNest V2)

Ce document regroupe les notions clés vues en classe et appliquées dans le projet **SkillNest V2**.

---

## 1. Diagramme de cas d'utilisation (Use Case)

Le **diagramme de cas d'utilisation** décrit *qui* utilise l'application (**acteurs**) et *ce qu'ils peuvent faire* (**cas d'utilisation**).

- **Diagramme du projet :** [use-case.png](./use-case.png)
- **Acteurs principaux :**
  - **Visiteur :** consulte les cours publiés, filtre par catégorie, consulte le détail et les leçons d'un cours, crée un compte.
  - **Apprenant :** se connecte, s'inscrit à des cours, suit sa progression, se déconnecte.
  - **Équipe / Concepteur / Admin :** consulte les statistiques d'activité (inscrits, durées, apprenants actifs).

---

## 2. Diagramme Entité-Association (ERD)

L'**ERD** (*Entity-Relationship Diagram*) modélise la structure de la base de données avant d'écrire le SQL :
- **Entités (tables)** : `categories`, `courses`, `users`, `lessons`, `enrollments`.
- **Clé primaire (`PK`)** : identifiant unique d'une ligne (`id INT AUTO_INCREMENT PRIMARY KEY`).
- **Clé étrangère (`FK`)** : colonne qui référence la clé primaire d'une autre table pour créer un lien (`courses.categorie_id -> categories.id`, `lessons.course_id -> courses.id`).
- **Relations :**
  - `1,N` : une catégorie contient plusieurs cours ; un cours appartient à une seule catégorie.
  - `1,N` : un cours contient plusieurs leçons (`lessons`).
  - `N,N` : un apprenant peut suivre plusieurs cours et un cours a plusieurs apprenants → résolu par la **table intermédiaire** `enrollments` avec contrainte `UNIQUE (user_id, course_id)`.
- **Diagramme du projet :** [erd_skillnest.png](./erd_skillnest.png) (correspond aux 5 tables de `sql/schema.sql`).

---

## 3. Jointures SQL et agrégations

Les jointures permettent de combiner des colonnes venant de plusieurs tables liées.

### `INNER JOIN`
Ne garde que les lignes qui ont une correspondance dans **les deux tables**.
```sql
SELECT c.titre, cat.nom AS categorie
FROM courses c
INNER JOIN categories cat ON c.categorie_id = cat.id
WHERE c.statut = 'publie';
```

### `LEFT JOIN`
Garde **toutes** les lignes de la table de gauche (`courses`), même s'il n'y a aucune ligne correspondante à droite (`enrollments`). Indispensable pour compter les cours à **0 inscrit**.
```sql
SELECT c.titre, COUNT(e.id) AS nb_inscrits
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.id
GROUP BY c.id, c.titre;
```

### Fonctions d'agrégation et clauses associées
- **`COUNT(e.id)`** : compte les valeurs non `NULL` (donc renvoie `0` s'il n'y a aucune inscription).
- **`SUM(l.duree_minutes)`** : additionne les valeurs (souvent combiné avec `COALESCE(SUM(...), 0)` pour afficher `0` au lieu de `NULL`).
- **`GROUP BY`** : regroupe les lignes pour calculer `COUNT` / `SUM` **par groupe** (ex. par cours ou par apprenant).
- **`HAVING`** : filtre **après** le `GROUP BY` (contrairement à `WHERE` qui filtre avant).
  ```sql
  SELECT u.nom, COUNT(e.id) AS nb_cours
  FROM users u
  INNER JOIN enrollments e ON e.user_id = u.id
  GROUP BY u.id, u.nom
  HAVING COUNT(e.id) >= 2;
  ```
- **`ORDER BY`** : trie les résultats (`ASC` croissant, `DESC` décroissant).

---

## 4. Normalisation

La **normalisation** consiste à organiser la base de données pour éviter la **redondance** (stocker deux fois la même information) et les **anomalies de mise à jour**.

### Exemple concret dans SkillNest (`students_count` / `nombre_inscrit`)
- En **V1**, `courses` contenait une colonne statique `nombre_inscrit`.
- En **V2**, chaque inscription est une ligne dans `enrollments`.
- Si on garde `nombre_inscrit` dans `courses`, on stocke la même information à deux endroits : dès qu'un apprenant s'inscrit ou se désinscrit sans mise à jour manuelle du compteur, les chiffres deviennent faux (ex. `320` en V1 contre `2` inscriptions réelles).
- **Règle :** une donnée **calculée** ne doit pas être stockée en double ; `enrollments` est la **source unique de vérité** et on calcule le total avec `COUNT(e.id)`.

---

## 5. PDO (PHP Data Objects)

**PDO** est l'interface PHP qui permet de communiquer avec MySQL de façon propre et sécurisée.

### Connexion unique (`config/database.php`)
On centralise la connexion dans un seul fichier inclus partout avec `require_once` pour éviter de dupliquer le code :
```php
try {
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (PDOException $e) {
    die('Erreur de connexion : ' . $e->getMessage());
}
```
- `try / catch (PDOException $e)` capture proprement une erreur de connexion.
- `query()` s'utilise uniquement s'il n'y a **aucune donnée utilisateur** dans la requête.
- `prepare()` + `execute()` s'utilisent dès qu'une valeur vient de l'utilisateur (`$_GET`, `$_POST`).
- `fetch()` récupère **une seule ligne** ; `fetchAll()` récupère **toutes les lignes** dans un tableau PHP.

---

## 6. Formulaires HTML et PHP (`GET` vs `POST`)

| Méthode | Quand l'utiliser ? | Où passent les données ? | Exemple dans SkillNest |
| :--- | :--- | :--- | :--- |
| **`GET`** | Lire, rechercher, filtrer, ouvrir une page | Dans l'URL (`?id=1`, `?categorie=2`) | Catalogue filtré (`index.php`), détail cours (`cours.php?id=1`) |
| **`POST`** | Envoyer des données privées ou modifier la BDD | Dans le corps de la requête HTTP | Inscription (`register.php`), connexion (`login.php`), s'inscrire à un cours |

### Validation et affichage sécurisé
- `trim($_POST['email'] ?? '')` : enlève les espaces inutiles.
- `filter_var($email, FILTER_VALIDATE_EMAIL)` : vérifie le format d'un email.
- `filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT)` : vérifie qu'un paramètre d'URL est bien un entier.
- `htmlspecialchars($texte, ENT_QUOTES, 'UTF-8')` : échappe les caractères HTML (`<`, `>`, `"`, `&`) avant d'afficher une donnée pour empêcher les failles **XSS** (*Cross-Site Scripting*).

---

## 7. Sessions et authentification

Le protocole HTTP est sans mémoire (*stateless*). Les **sessions PHP** permettent de retenir qu'un utilisateur est connecté d'une page à l'autre.

- **`session_start()`** : démarre ou reprend la session en cours (doit être appelé **avant** tout affichage HTML).
- **`$_SESSION`** : tableau global côté serveur où l'on stocke l'utilisateur connecté (ex. `$_SESSION['user'] = ['id' => ..., 'nom' => ..., 'role' => ...]`).
- **`session_destroy()`** : détruit la session lors de la déconnexion (`logout.php`).
- **Sécurité des mots de passe :**
  - **À l'inscription :** on ne stocke jamais le mot de passe en clair ; on utilise `password_hash($password, PASSWORD_DEFAULT)`.
  - **À la connexion :** on vérifie le mot de passe saisi avec `password_verify($password, $user['password_hash'])`.

---

## 8. Injection SQL

Une **injection SQL** se produit lorsqu'un utilisateur malveillant saisit du code SQL dans un champ ou une URL, et que ce texte est collé directement dans la requête.

### Code vulnérable (à ne jamais faire)
```php
// DANGER : si $_GET['id'] vaut "1 OR 1=1", la requête est détournée
$stmt = $pdo->query("SELECT * FROM courses WHERE id = " . $_GET['id']);
```

### Protection avec les requêtes préparées (`prepare` / `execute`)
```php
$stmt = $pdo->prepare('SELECT * FROM courses WHERE id = ?');
$stmt->execute([$courseId]);
```
- Avec `prepare()`, MySQL compile d'abord la structure de la requête SQL, puis traite les paramètres envoyés dans `execute([...])` **uniquement comme des données** (jamais comme du code SQL).
- Même si l'utilisateur tape `' OR '1'='1`, la requête ne peut pas être modifiée.
