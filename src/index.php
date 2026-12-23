<?php
require_once __DIR__ . '/config/database.php';

$stmt = $pdo->query("
    SELECT c.id, c.titre, c.formateur, c.niveau, c.prix, cat.nom AS categorie
    FROM courses c
    INNER JOIN categories cat ON c.categorie_id = cat.id
    WHERE c.statut = 'publie'
    ORDER BY c.titre ASC
");
$courses = $stmt->fetchAll();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Catalogue - SkillNest V2</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-50 text-gray-800 p-6">

    <div class="max-w-5xl mx-auto">
        <h1 class="text-2xl font-bold mb-6">Catalogue des cours</h1>

        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <?php foreach ($courses as $course): ?>
                <div class="bg-white rounded-lg border border-gray-200 p-5">
                    <span class="inline-block text-xs font-semibold px-2.5 py-1 rounded bg-indigo-50 text-indigo-700 mb-3">
                        <?= htmlspecialchars($course['categorie']) ?>
                    </span>
                    <h2 class="text-lg font-semibold mb-2">
                        <?= htmlspecialchars($course['titre']) ?>
                    </h2>
                    <p class="text-sm text-gray-600">Formateur : <?= htmlspecialchars($course['formateur']) ?></p>
                    <p class="text-sm text-gray-600">Niveau : <?= htmlspecialchars($course['niveau']) ?></p>
                    <p class="text-sm font-bold text-indigo-600 mt-3">
                        <?= $course['prix'] > 0 ? $course['prix'] . ' DH' : 'Gratuit' ?>
                    </p>
                </div>
            <?php endforeach; ?>
        </div>
    </div>

</body>
</html>