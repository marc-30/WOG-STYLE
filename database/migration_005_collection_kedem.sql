-- Migration 005 — Collection KEDEM + ses 5 produits
-- Idempotent : peut être relancée sans créer de doublons.
-- À exécuter dans phpMyAdmin (onglet SQL) en local comme en production.
-- Les images doivent exister dans public/images/COLLECTION KEDEM/ (à uploader aussi en prod).

INSERT INTO `collections` (`id`, `slug`, `nom`, `tagline`, `description`, `imageUrl`, `heroImage`, `actif`)
SELECT UUID(), 'kedem', 'Collection KEDEM', NULL,
       'KEDEM — la nouvelle collection WOG-STYLE : chemises et pièces au style affirmé.',
       '/images/COLLECTION%20KEDEM/JOURDAIN.jpeg', '/images/COLLECTION%20KEDEM/JOURDAIN.jpeg', 1
WHERE NOT EXISTS (SELECT 1 FROM `collections` WHERE `slug` = 'kedem');

SET @kedem := (SELECT `id` FROM `collections` WHERE `slug` = 'kedem' LIMIT 1);

INSERT INTO `produits` (`id`, `slug`, `nom`, `description`, `prix`, `marque`, `genre`, `statut`, `stock`, `actif`, `categorie`, `collectionId`)
SELECT UUID(), v.slug, v.nom, v.descr, v.prix, 'WOG Style', 'UNISEXE', 'NEW', 50, 1, 'vetements', @kedem
FROM (
  SELECT 'kedem-chemise-jourdain' AS slug, 'Chemise JOURDAIN' AS nom, 'Chemise JOURDAIN — collection KEDEM.' AS descr, 20000 AS prix UNION ALL
  SELECT 'kedem-chemise-lydia',    'Chemise LYDIA',    'Chemise LYDIA — collection KEDEM.',    25000 UNION ALL
  SELECT 'kedem-chemise-warriors', 'Chemise WARRIORS', 'Chemise WARRIORS — collection KEDEM.', 25000 UNION ALL
  SELECT 'kedem-chemise-elite',    'Chemise Élite',    'Chemise Élite — collection KEDEM.',    20000 UNION ALL
  SELECT 'kedem-ketonet',          'KETONET',          'KETONET — collection KEDEM.',          25000
) v
WHERE NOT EXISTS (SELECT 1 FROM `produits` p WHERE p.`slug` = v.slug);

INSERT INTO `produit_images` (`id`, `url`, `ordre`, `isHover`, `produitId`)
SELECT UUID(), v.url, 0, 0, p.`id`
FROM (
  SELECT 'kedem-chemise-jourdain' AS slug, '/images/COLLECTION%20KEDEM/JOURDAIN.jpeg' AS url UNION ALL
  SELECT 'kedem-chemise-lydia',    '/images/COLLECTION%20KEDEM/LYDIA.jpeg' UNION ALL
  SELECT 'kedem-chemise-warriors', '/images/COLLECTION%20KEDEM/WARRIORS.jpeg' UNION ALL
  SELECT 'kedem-chemise-elite',    '/images/COLLECTION%20KEDEM/ELITE.jpeg' UNION ALL
  SELECT 'kedem-ketonet',          '/images/COLLECTION%20KEDEM/KETONET.jpeg'
) v
JOIN `produits` p ON p.`slug` = v.slug
WHERE NOT EXISTS (SELECT 1 FROM `produit_images` i WHERE i.`produitId` = p.`id`);

INSERT INTO `produit_tailles` (`id`, `label`, `stock`, `disponible`, `produitId`)
SELECT UUID(), t.label, 10, 1, p.`id`
FROM `produits` p
JOIN (SELECT 'S' AS label UNION ALL SELECT 'M' UNION ALL SELECT 'L' UNION ALL SELECT 'XL' UNION ALL SELECT 'XXL') t
WHERE p.`slug` LIKE 'kedem-%'
  AND NOT EXISTS (SELECT 1 FROM `produit_tailles` x WHERE x.`produitId` = p.`id`);
