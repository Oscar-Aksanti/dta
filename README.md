# Projet RH Analytics – DataLendo

Analyse SQL des effectifs et de la performance RH de DataLendo, à partir de 4 tables sources.

## 1. Tables sources

| Table | Colonnes | Description |
|---|---|---|
| `employes` | id_employe, nom, prenom, poste, departement_id, date_embauche, date_depart, salaire | 1 500 employés. `date_depart` vide = employé actif. |
| `departements` | id_departement, nom_departement, manager, budget | 10 départements. |
| `performances` | id_performance, id_employe, date_evaluation, score, objectifs_atteints | 18 000 évaluations trimestrielles (2022-01-01 → 2024-10-01). |
| `turnover` | id_depart, id_employe, date_depart, type_depart, anciennete | 200 départs, volontaires ou involontaires. |

## 2. Transformations & colonnes dérivées

Le fichier `data/processed/employes_enrichi.csv` ajoute aux données brutes :

- **statut** : `Actif` / `Parti` (basé sur `date_depart`)
- **anciennete_annees** : `(date_depart ou date du jour − date_embauche) / 365.25`
- **cohorte_embauche** : année d'embauche (`STRFTIME('%Y', date_embauche)`)
- **score_moyen** : moyenne de tous les scores de performance de l'employé
- **categorie_performance** : `Faible` (<50) / `Moyen` (50-75) / `Élevé` (>75), basée sur `score_moyen`

## 3. Hypothèses retenues

- **Date de référence ("aujourd'hui")** : 2026-07-16, utilisée pour tous les calculs d'ancienneté et de fenêtre glissante ("12 derniers mois").
- **Employé actif** = `date_depart` NULL ou vide dans `employes` (cohérent avec les 200 lignes de `turnover`, qui correspondent exactement aux 200 employés ayant une `date_depart` renseignée).
- **"Cette année" (Q13)** : les données de performance s'arrêtent au 2024-10-01 (aucune évaluation 2025/2026 dans le jeu de données). La question a donc été traitée sur la dernière année disponible (2024) plutôt que sur l'année calendaire réelle.
- **"3 derniers trimestres" (Q7)** : correspond aux 3 dernières dates d'évaluation présentes dans les données (2024-04-01, 2024-07-01, 2024-10-01), et non à une fenêtre calendaire glissante.
- **Turnover par département (Q3)** : taux = nb de départs enregistrés dans `turnover` / effectif total historique du département (actifs + partis), afin de refléter le poids relatif des départs par rapport à la taille du département.
- **Segmentation performance (Q14)** : seuils arbitraires mais standards (50 / 75) faute de barème officiel fourni dans l'énoncé — à ajuster si l'entreprise a une échelle RH définie.

## 4. Méthodologie

1. Récupération des 4 CSV (liens Google Drive fournis dans la mission) → `data/raw/`.
2. Chargement dans une base **SQLite** (`data/processed/rh_datalendo.db`) avec un schéma relationnel simple (`departements` → `employes` → `performances`/`turnover`).
3. Écriture et exécution des 15 requêtes SQL business (`sql/queries.sql`), une section par question.
4. Génération du dataset enrichi (`data/processed/employes_enrichi.csv`) avec les colonnes dérivées.
5. Synthèse des résultats et recommandations dans `insights/INSIGHTS.md`.

## 5. Portabilité SQL

Les requêtes utilisent des fonctions SQLite (`JULIANDAY`, `STRFTIME`, `DATE`). Pour PostgreSQL/MySQL :
- `JULIANDAY(a) - JULIANDAY(b)` → `(a::date - b::date)` (Postgres) ou `DATEDIFF(a, b)` (MySQL)
- `STRFTIME('%Y', date)` → `EXTRACT(YEAR FROM date)` (Postgres) ou `YEAR(date)` (MySQL)
- `DATE('2026-07-16', '-12 months')` → `'2026-07-16'::date - INTERVAL '12 months'` (Postgres)

## 6. Fichiers du projet

```
Projet RH DataLendo/
├── README.md                          # ce fichier
├── SQL - Analyse RH DataLendo.docx     # brief original de la mission
├── data/
│   ├── raw/                           # sources brutes (CSV fournis)
│   │   ├── employes.csv
│   │   ├── departements.csv
│   │   ├── performances.csv
│   │   └── turnover.csv
│   └── processed/                     # données transformées (livrables)
│       ├── rh_datalendo.db            # base SQLite
│       └── employes_enrichi.csv       # dataset enrichi
├── sql/
│   └── queries.sql                    # les 15 requêtes SQL commentées (livrable)
└── insights/
    └── INSIGHTS.md                    # synthèse + recommandations RH (livrable)
```
