-- ============================================================
-- Projet RH Analytics - DataLendo
-- Scripts SQL complets pour les 15 questions business
-- Date de référence utilisée pour les calculs "aujourd'hui" : 2026-07-16
-- SGBD : SQLite (syntaxe compatible avec adaptation mineure pour
-- PostgreSQL / MySQL, voir README)
-- ============================================================

-- ------------------------------------------------------------
-- Q1. Combien d'employés sont actuellement actifs ?
-- Actif = pas de date_depart renseignée
-- ------------------------------------------------------------
SELECT COUNT(*) AS nb_employes_actifs
FROM employes
WHERE date_depart IS NULL OR date_depart = '';


-- ------------------------------------------------------------
-- Q2. Combien de départs avons-nous eu sur les 12 derniers mois ?
-- Référence : 2026-07-16 -> fenêtre [2025-07-16 ; 2026-07-16]
-- ------------------------------------------------------------
SELECT COUNT(*) AS nb_departs_12_derniers_mois
FROM turnover
WHERE date_depart >= DATE('2026-07-16', '-12 months')
  AND date_depart <= '2026-07-16';


-- ------------------------------------------------------------
-- Q3. Quels départements ont le turnover le plus élevé ?
-- Turnover rate = départs (table turnover) / effectif total ayant
-- appartenu au département (approx : effectif actuel + départs)
-- ------------------------------------------------------------
SELECT
  d.nom_departement,
  COUNT(DISTINCT t.id_employe)                                   AS nb_departs,
  COUNT(DISTINCT e.id_employe)                                    AS effectif_historique,
  ROUND(100.0 * COUNT(DISTINCT t.id_employe) / COUNT(DISTINCT e.id_employe), 1) AS taux_turnover_pct
FROM departements d
JOIN employes e ON e.departement_id = d.id_departement
LEFT JOIN turnover t ON t.id_employe = e.id_employe
GROUP BY d.id_departement, d.nom_departement
ORDER BY taux_turnover_pct DESC;


-- ------------------------------------------------------------
-- Q4. Quel est le salaire moyen par département ?
-- ------------------------------------------------------------
SELECT
  d.nom_departement,
  COUNT(e.id_employe)        AS nb_employes,
  ROUND(AVG(e.salaire), 0)   AS salaire_moyen
FROM departements d
JOIN employes e ON e.departement_id = d.id_departement
GROUP BY d.id_departement, d.nom_departement
ORDER BY salaire_moyen DESC;


-- ------------------------------------------------------------
-- Q5. Quels employés ont plus de 5 ans d'ancienneté ?
-- Ancienneté = date_depart (ou aujourd'hui si actif) - date_embauche
-- ------------------------------------------------------------
SELECT
  e.id_employe,
  e.nom,
  e.prenom,
  d.nom_departement,
  e.date_embauche,
  ROUND(
    (JULIANDAY(COALESCE(NULLIF(e.date_depart, ''), '2026-07-16')) - JULIANDAY(e.date_embauche)) / 365.25
  , 1) AS anciennete_annees
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
WHERE (JULIANDAY(COALESCE(NULLIF(e.date_depart, ''), '2026-07-16')) - JULIANDAY(e.date_embauche)) / 365.25 > 5
ORDER BY anciennete_annees DESC;


-- ------------------------------------------------------------
-- Q6. Classez les départements par performance moyenne trimestrielle
-- ------------------------------------------------------------
SELECT
  d.nom_departement,
  ROUND(AVG(p.score), 1) AS score_moyen
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY d.id_departement, d.nom_departement
ORDER BY score_moyen DESC;


-- ------------------------------------------------------------
-- Q7. Identifier les 10 meilleurs employés sur les 3 derniers trimestres
-- (les 3 dernières dates d'évaluation disponibles dans les données : 2024-04-01, 2024-07-01, 2024-10-01)
-- ------------------------------------------------------------
WITH derniers_trimestres AS (
  SELECT DISTINCT date_evaluation
  FROM performances
  ORDER BY date_evaluation DESC
  LIMIT 3
)
SELECT
  e.id_employe,
  e.nom,
  e.prenom,
  d.nom_departement,
  ROUND(AVG(p.score), 1) AS score_moyen_3_derniers_trimestres
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
WHERE p.date_evaluation IN (SELECT date_evaluation FROM derniers_trimestres)
GROUP BY e.id_employe, e.nom, e.prenom, d.nom_departement
ORDER BY score_moyen_3_derniers_trimestres DESC
LIMIT 10;


-- ------------------------------------------------------------
-- Q8. Identifier les employés les moins performants et leur département
-- (moyenne toutes évaluations confondues, 10 derniers du classement)
-- ------------------------------------------------------------
SELECT
  e.id_employe,
  e.nom,
  e.prenom,
  d.nom_departement,
  ROUND(AVG(p.score), 1) AS score_moyen
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY e.id_employe, e.nom, e.prenom, d.nom_departement
ORDER BY score_moyen ASC
LIMIT 10;


-- ------------------------------------------------------------
-- Q9. Calculer la rétention moyenne par cohorte d'embauche
-- Cohorte = année d'embauche. Rétention = % toujours actifs
-- ------------------------------------------------------------
SELECT
  STRFTIME('%Y', e.date_embauche) AS cohorte_embauche,
  COUNT(*)                                                         AS nb_embauches,
  SUM(CASE WHEN e.date_depart IS NULL OR e.date_depart = '' THEN 1 ELSE 0 END) AS nb_toujours_actifs,
  ROUND(100.0 * SUM(CASE WHEN e.date_depart IS NULL OR e.date_depart = '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS taux_retention_pct
FROM employes e
GROUP BY cohorte_embauche
ORDER BY cohorte_embauche;


-- ------------------------------------------------------------
-- Q10. Quels départements recrutent le plus souvent ?
-- (nombre d'embauches par département, tous les ans confondus)
-- ------------------------------------------------------------
SELECT
  d.nom_departement,
  COUNT(e.id_employe) AS nb_embauches_total
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY d.id_departement, d.nom_departement
ORDER BY nb_embauches_total DESC;


-- ------------------------------------------------------------
-- Q11. Quelle proportion des départs est volontaire vs involontaire ?
-- ------------------------------------------------------------
SELECT
  type_depart,
  COUNT(*) AS nb_departs,
  ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM turnover), 1) AS pct
FROM turnover
GROUP BY type_depart;


-- ------------------------------------------------------------
-- Q12. Quelle est la distribution des postes par ancienneté ?
-- Tranches d'ancienneté : <1 an, 1-3 ans, 3-5 ans, 5+ ans
-- ------------------------------------------------------------
SELECT
  e.poste,
  CASE
    WHEN anc < 1 THEN '< 1 an'
    WHEN anc < 3 THEN '1-3 ans'
    WHEN anc < 5 THEN '3-5 ans'
    ELSE '5+ ans'
  END AS tranche_anciennete,
  COUNT(*) AS nb_employes
FROM (
  SELECT
    e.id_employe,
    e.poste,
    (JULIANDAY(COALESCE(NULLIF(e.date_depart, ''), '2026-07-16')) - JULIANDAY(e.date_embauche)) / 365.25 AS anc
  FROM employes e
) e
GROUP BY e.poste, tranche_anciennete
ORDER BY e.poste, tranche_anciennete;


-- ------------------------------------------------------------
-- Q13. Quels employés n'ont pas encore reçu de feedback cette année ?
-- "Cette année" = 2026 (aucune évaluation dans les données ne va jusqu'en 2026,
-- donc la question est traitée pour la dernière année disponible : 2024)
-- -> Employés actifs sans évaluation en 2024
-- ------------------------------------------------------------
SELECT
  e.id_employe,
  e.nom,
  e.prenom,
  d.nom_departement
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
WHERE (e.date_depart IS NULL OR e.date_depart = '')
  AND e.id_employe NOT IN (
    SELECT id_employe FROM performances WHERE STRFTIME('%Y', date_evaluation) = '2024'
  )
ORDER BY d.nom_departement, e.nom;


-- ------------------------------------------------------------
-- Q14. Segmentez les employés par niveau de performance : faible / moyen / élevé
-- Seuils : <50 = faible, 50-75 = moyen, >75 = élevé (sur score moyen global)
-- ------------------------------------------------------------
SELECT
  segment_performance,
  COUNT(*) AS nb_employes
FROM (
  SELECT
    e.id_employe,
    CASE
      WHEN AVG(p.score) < 50 THEN 'Faible'
      WHEN AVG(p.score) <= 75 THEN 'Moyen'
      ELSE 'Élevé'
    END AS segment_performance
  FROM employes e
  JOIN performances p ON p.id_employe = e.id_employe
  GROUP BY e.id_employe
) seg
GROUP BY segment_performance
ORDER BY
  CASE segment_performance WHEN 'Faible' THEN 1 WHEN 'Moyen' THEN 2 ELSE 3 END;


-- ------------------------------------------------------------
-- Q15. Générer un tableau résumé avec KPIs par département et par cohorte
-- ------------------------------------------------------------
SELECT
  d.nom_departement,
  STRFTIME('%Y', e.date_embauche)                                            AS cohorte_embauche,
  COUNT(e.id_employe)                                                        AS nb_employes,
  ROUND(AVG(e.salaire), 0)                                                   AS salaire_moyen,
  SUM(CASE WHEN e.date_depart IS NULL OR e.date_depart = '' THEN 1 ELSE 0 END) AS nb_actifs,
  SUM(CASE WHEN e.date_depart IS NOT NULL AND e.date_depart <> '' THEN 1 ELSE 0 END) AS nb_departs,
  (SELECT ROUND(AVG(p.score), 1)
     FROM performances p
     WHERE p.id_employe IN (
       SELECT id_employe FROM employes e2
       WHERE e2.departement_id = d.id_departement
         AND STRFTIME('%Y', e2.date_embauche) = STRFTIME('%Y', e.date_embauche)
     )
  ) AS score_moyen_performance
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY d.id_departement, d.nom_departement, cohorte_embauche
ORDER BY d.nom_departement, cohorte_embauche;
