# Document Insights – Projet RH Analytics DataLendo

Date d'analyse : 16/07/2026
Périmètre : 1 500 employés, 10 départements, 18 000 évaluations de performance, 200 départs enregistrés.

## 1. Effectifs et départs

- **Employés actifs : 1 300** sur 1 500 (200 sont partis depuis 2019).
- **24 départs** enregistrés sur les 12 derniers mois (16/07/2025 → 16/07/2026).
- Répartition des départs : **50,5 % involontaires vs 49,5 % volontaires** — quasi équilibré, pas de signal fort d'un problème d'attractivité employeur, mais la moitié des départs subis mérite un suivi RH (licenciements, fins de contrat, restructurations).

## 2. Turnover par département

| Département | Taux de turnover |
|---|---|
| Direction Générale | 17,7 % (le plus élevé) |
| Opérations | 15,3 % |
| Juridique | 14,9 % |
| Informatique | 14,5 % |
| Data & Analytics | 13,8 % |
| Marketing | 13,3 % |
| Service Client | 11,8 % |
| Finance | 11,5 % |
| Ressources Humaines | 11,0 % |
| Ventes | 10,1 % (le plus bas) |

**Recommandation :** la Direction Générale et Opérations concentrent le turnover le plus élevé. À investiguer en priorité : conditions de poste, charge managériale, ou effet de petit effectif (Direction Générale = plus petit département, 130 personnes, donc chaque départ pèse plus lourd statistiquement).

## 3. Salaires

- Salaire moyen le plus élevé : **Direction Générale (3 058)** et **Finance (3 052)**.
- Salaire moyen le plus bas : **Marketing (2 694)** et **Data & Analytics (2 773)**.
- Écart max entre départements : ~364 (salaire moyen), soit ~13 % — écart modéré mais à surveiller pour l'équité interne, notamment Data & Analytics qui a un salaire bas malgré un bon niveau de performance moyen (74,7, 2e meilleur département).

## 4. Ancienneté

- **666 employés (44 %)** ont plus de 5 ans d'ancienneté — effectif globalement stable et expérimenté.
- La tranche "5+ ans" domine pour tous les postes (RH, Finance, Analyste, Développeur, Manager), ce qui confirme une bonne rétention long terme malgré un turnover courant non nul.

## 5. Performance

- Score moyen par département très homogène (73,8 à 74,9 sur 100) — **pas de département en difficulté flagrante** sur la performance globale.
- **Segmentation globale : 55,1 % "Moyen", 44,9 % "Élevé", 0 % "Faible"** (avec seuils <50 faible / 50-75 moyen / >75 élevé) — distribution positive, aucun employé n'a une moyenne historique inférieure à 50.
- Sur les 3 derniers trimestres évalués (2024-04, 2024-07, 2024-10), le top employé atteint 98,3 (Direction Générale) contre un plancher ~59-64 pour les 10 moins performants (recensés tous départements confondus, sans concentration sur un seul département).
- **100 % des employés actifs ont reçu au moins une évaluation en 2024** (dernière année disponible dans les données) — aucun trou de feedback identifié sur cette période.

## 6. Rétention par cohorte d'embauche

| Cohorte | Rétention |
|---|---|
| 2019 | 87,5 % |
| 2020 | 85,4 % |
| 2021 | 88,5 % (meilleure) |
| 2022 | 85,5 % |
| 2023 | 86,3 % |

Rétention stable autour de 85-88 % toutes cohortes confondues, sans dégradation nette dans le temps — bon signal de fidélisation.

## 7. Recrutement

Ressources Humaines (164), Juridique (161) et Informatique/Ventes (159) sont les départements ayant recruté le plus grand nombre de personnes au global depuis 2019.

## Recommandations RH prioritaires

1. **Investiguer le turnover de la Direction Générale et d'Opérations** (17,7 % et 15,3 %) — entretiens de départ ciblés pour distinguer cause structurelle vs bruit statistique (petits effectifs).
2. **Revoir l'équité salariale de Data & Analytics** : performance dans la moyenne haute mais rémunération la plus basse — risque de départs volontaires futurs si non corrigé.
3. **Capitaliser sur les 666 employés à forte ancienneté** : programme de mentorat / transmission de compétences, en particulier pour les départements à turnover élevé.
4. **Suivre la part de départs involontaires (50,5 %)** : vérifier si concentrés sur une cause (performance, restructuration, fin de période d'essai) via le champ `raison`/`type_depart` de la table turnover.
5. **Maintenir le rythme de feedback trimestriel** (aucun trou détecté en 2024) — bonne pratique à documenter et pérenniser.

*Toutes les requêtes SQL sources sont disponibles dans `queries.sql`. Le dataset enrichi complet est disponible dans `employes_enrichi.csv`.*
