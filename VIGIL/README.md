# VIGIL

**Explainable Intrusion Detection System** — système expert à base de règles.

VIGIL analyse des observations de sécurité simulées ou saisies au clavier, déduit des alertes et restitue la preuve logique qui justifie chaque conclusion. Il s'agit d'un prototype local d'aide à la décision, fondé sur l'IA symbolique, sans apprentissage automatique.

## Fonctionnalités

- 25 règles de production réparties entre authentification, réseau, contrôle des accès, intégrité et comportement.
- Chaînage arrière récursif avec vérification des sous-buts et garde contre les cycles.
- Preuve structurée : faits élémentaires, règles intermédiaires et conclusion finale.
- Questionnaire avec mémorisation des réponses positives et négatives pendant la consultation.
- Tableau de bord Bootstrap : statistiques, événements, alertes, investigation et explications.
- Tests automatisés avec PlUnit.

## Architecture

```text
Journal simulé / Questionnaire
             │
     Observations du cas
             │             Base de 25 règles
             └─────────► Moteur Prolog ◄──┘
                              │
                     Alertes + preuves
                              │
                    Export web/data.js
                              │
                   Interface Bootstrap
```

| Fichier | Responsabilité |
|---|---|
| `prolog/main.pl` | Menu principal |
| `prolog/regles.pl` | Base de connaissances |
| `prolog/moteur.pl` | Inférence récursive et preuve |
| `prolog/interaction.pl` | Questions et réponses |
| `prolog/explication.pl` | Explication textuelle |
| `prolog/export.pl` | Export des résultats et des arbres de preuve |
| `data/journal_simule.pl` | Journal de démonstration |
| `tests/test_vigil.pl` | Tests PlUnit |
| `web/` | Interface HTML, CSS, Bootstrap et JavaScript |

Le moteur Prolog est la seule source des décisions de détection. JavaScript visualise les résultats ; il ne redéduit aucune alerte.

## Démarrage

Prérequis : SWI-Prolog, un navigateur moderne, Bootstrap 5.3.6 fourni localement dans `web/bootstrap.min.css`. Aucun serveur HTTP, Python ou accès Internet n'est nécessaire pour l'exécution.

Depuis le dossier racine `VIGIL` dans PowerShell :

```powershell
swipl -s prolog/main.pl -g vigil -t halt
```

- `1` : analyser le journal de démonstration.
- `2` : répondre au questionnaire (`o` ou `n`).
- `0` : quitter.

Pour générer directement le journal de démonstration puis ouvrir l'interface :

```powershell
swipl -s prolog/main.pl -g exporter_demo -t halt
Start-Process .\web\index.html
```

Après chaque analyse, actualiser le navigateur. Chaque export remplace `web/data.js`. Le fichier livré contient un jeu de démonstration préchargé, reconstitué à partir du journal et des règles V2 pour permettre une consultation immédiate. Exécuter `exporter_demo` pour le régénérer avec le véritable moteur Prolog avant la démonstration.

## Raisonnement et explicabilité

Une règle est représentée par `regle(ID, Conclusion, Gravite, Conditions)`. Les conditions élémentaires sont des propositions ; certaines conditions peuvent aussi être des conclusions à prouver. Le moteur recherche une règle qui établit le but, puis vérifie récursivement ses conditions. Une conclusion intermédiaire n'est pas acceptée comme simple observation.

Exemple : R25 requiert les conclusions de R01 et R09, elles-mêmes justifiées par quatre observations. Il existe donc deux niveaux de déduction. L'identifiant d'une règle, sa gravité et les preuves de ses conditions sont conservés dans un arbre. La gravité est une catégorie de priorité, pas une probabilité ni un facteur de certitude.

```powershell
swipl -s prolog/main.pl
```

Puis, dans SWI-Prolog :

```prolog
?- comment([echecs_repetes, connexion_inhabituelle,
            transfert_inhabituel, destination_non_autorisee], r25).
```

Sortie attendue (présentation simplifiée) :

```text
Regle r25 : intrusion probable (critical)
    Regle r01 : authentification suspecte (medium)
        [OK] echecs repetes
        [OK] connexion inhabituelle
    Regle r09 : transfert suspect (high)
        [OK] transfert inhabituel
        [OK] destination non autorisee
```

Le prédicat `solve(diagnostic(Conclusion, Observations), Preuve)` fournit la preuve sous forme de terme Prolog. Il est spécialisé pour les règles de VIGIL et n'est pas un méta-interpréteur Prolog général. Le prédicat `comment/2` affiche cette preuve.

Le questionnaire demande chaque observation élémentaire une seule fois (hors réponse invalide), avant l'inférence. Les réponses sont conservées pendant la consultation ; seules les observations confirmées sont utilisées comme faits positifs. Le moteur ne dispose pas de logique probabiliste.

## Tests et démonstration

```powershell
swipl -s tests/test_vigil.pl -g run_tests -t halt
```

La suite contient 36 définitions de tests, dont des tests paramétrés pour toutes les règles et leurs conditions manquantes. Les 10 nouveaux tests couvrent notamment la structure de R25, la garde anti-cycle, le refus de conclusions non prouvées et l'export JSON récursif.

| Cas simulé | Adresse IP | Alertes attendues |
|---|---|---|
| Activité normale | 10.0.0.1 | 0 |
| Maintenance simulée | 10.0.0.2 | 0 |
| Activité suspecte | 10.0.0.5 | 3 (R01, R09, R25) |
| Incident critique | 10.0.0.8 | 1 (R17) |

Résultat attendu du dashboard : 10 événements, 4 adresses IP, 4 alertes dont 2 critiques.

La version antérieure a obtenu 26 tests et 123 sous-tests réussis en 0,437 s. La suite étendue doit être exécutée à nouveau avant de déclarer la version récursive validée. Les tests portent sur des observations simulées, pas sur un taux de détection en production.

## Limites

- Pas de surveillance réseau réelle ni de collecte automatique de trafic.
- Les règles sont des heuristiques pédagogiques ; une alerte n'établit pas à elle seule une intrusion.
- Une absence d'alerte signifie uniquement qu'aucune règle n'a été prouvée à partir des observations disponibles.
- Regroupement par adresse IP dans le journal de démonstration, sans fenêtres temporelles configurables.
- Pas de persistance historique des analyses ni de facteur de certitude quantifié.

Perspectives : enrichissement et validation métier des règles, import de journaux structurés, fenêtres temporelles, conservation des analyses et prise en compte explicite de l'incertitude.

## Transparence sur l'utilisation de l'IA

Dans le cadre du développement de VIGIL, des outils d'intelligence artificielle générative ont été utilisés comme ressources complémentaires pour accompagner la démarche de développement, améliorer la qualité du code, approfondir certaines notions techniques et structurer la documentation.

Cette assistance s'inscrit dans une démarche d'apprentissage, de compréhension et d'amélioration progressive du projet.
