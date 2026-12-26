# Architecture du pipeline

```mermaid
flowchart TD
    A[Push ou pull request] --> B[Validation des configurations]
    B --> C[Construction de l’image Nginx]
    C --> D[Tests HTTP avec Docker Compose]
    D -->|Échec| X[Arrêt de la livraison]
    D -->|Succès| E[Analyse Trivy]
    E --> R[Rapports conservés un jour]
    E -->|Seuil dépassé| X
    E -->|Contrôles réussis| F{Push sur main ou tag de version valide ?}
    F -->|Non| G[Fin de la CI]
    F -->|Oui| H[Transfert de l’image analysée]
    H --> I[Publication sur GHCR]
    I --> J[Déploiement temporaire par SHA]
    J --> K[Tests HTTP et nettoyage]
    I -.-> L[Test local par version et rollback]
```

## De la construction au déploiement

Le premier job construit une image et vérifie que Nginx répond sur le port 8080. Le script contrôle le contenu de la page, la version affichée et les réponses de `/health` et de `/absent`. Docker Compose arrête le service même si un test échoue.

Trivy analyse le dépôt, le Dockerfile et l’image exportée avec `docker save`. Le job de publication charge cette archive avec `docker load`. Il ne reconstruit pas l’image. Le dernier job récupère l’image depuis GHCR avec le tag du commit et répète les tests sur un autre runner.

## Permissions du jeton GitHub

| Job | Permissions explicites | Usage |
| --- | --- | --- |
| Construction et tests | `contents: read` | Lire le dépôt |
| Publication GHCR | `packages: write` | Publier l’archive validée sous forme d’image |
| Déploiement temporaire | `contents: read`, `packages: read` | Lire les scripts et télécharger l’image |

La publication exige un push sur le dépôt d’origine, sur `main` ou sur un tag commençant par `v` et correspondant au fichier `VERSION`. Une branche de test peut donc réussir la CI sans publier d’image.

## Critères de sécurité

Un secret détecté, une erreur de configuration de gravité élevée ou critique, ou une vulnérabilité critique bloque la livraison. Pour les vulnérabilités de gravité élevée, le pipeline bloque celles qui disposent d’un correctif. Ce choix permet de traiter les mises à jour disponibles tout en gardant les autres résultats dans le rapport pour examen.

Le rapport sur les secrets conserve uniquement le nombre de détections. Les rapports JSON sur les configurations et les vulnérabilités restent disponibles pendant un jour. Un bilan sans anomalie bloquante ne garantit pas l’absence de vulnérabilités.
