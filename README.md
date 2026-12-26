# Pipeline CI/CD sécurisé pour Nginx

[![CI et livraison](https://github.com/gxx20/github-actions-devsecops/actions/workflows/pipeline.yml/badge.svg?branch=main)](https://github.com/gxx20/github-actions-devsecops/actions/workflows/pipeline.yml)
[Images sur GHCR](https://github.com/users/gxx20/packages/container/package/github-actions-devsecops) · [Architecture et permissions](docs/architecture.md) · [Tests et captures](docs/validation.md)

Ce laboratoire suit une image Nginx depuis la construction jusqu’à son exécution sur un environnement de test temporaire. L’objectif est de vérifier qu’une erreur HTTP ou une alerte de sécurité bloquante empêche la livraison.

Le premier scan a relevé neuf occurrences de trois vulnérabilités de gravité élevée dans les paquets BusyBox. Après leur mise à jour, les mêmes contrôles ont autorisé la publication. Le retour de la version 1.1.0 à la version 1.0.0 a ensuite été vérifié en local avec Docker Compose.

![Exécution réussie des trois jobs GitHub Actions](screenshots/04-pipeline-ci-valide.png)

## Fonctionnement

```mermaid
flowchart TD
    A[Push ou pull request] --> B[Validation et construction Docker]
    B --> C[Tests HTTP avec Bash]
    C -->|Réussite| D[Analyse Trivy]
    C -->|Échec| E[Livraison bloquée]
    D -->|Alerte bloquante| E
    D -->|Contrôles réussis| F{Push autorisé ?}
    F -->|Non| G[Fin de la CI]
    F -->|Oui| H[Publication sur GHCR]
    H --> I[Déploiement temporaire et tests]
    I --> J[Nettoyage]
```

Le [workflow GitHub Actions](.github/workflows/pipeline.yml) exécute les tests sur Ubuntu. Le [script HTTP](scripts/test-http.sh) vérifie que `/health` renvoie `ok`, que la page d’accueil affiche la version attendue et que `/absent` renvoie une erreur 404.

[Trivy](scripts/scan.sh) recherche les secrets, les erreurs de configuration du Dockerfile et les vulnérabilités de l’image. La livraison s’arrête en présence d’un secret, d’une erreur de configuration élevée ou critique, d’une vulnérabilité critique ou d’une vulnérabilité élevée avec correctif disponible. Les rapports restent disponibles pendant un jour.

Seul le job de publication possède le droit `packages: write`. Il charge l’archive analysée et publie l’image avec le tag `sha-<commit>` sur `main`. Un push de tag conforme à `v<VERSION>` ajoute aussi le numéro de version. Le [script de déploiement](scripts/deploy.sh) récupère l’image par son tag de commit et relance les tests sur un autre runner.

## Essai local

Prérequis pour les commandes ci-dessous : Git, PowerShell, Docker avec les conteneurs Linux et Docker Compose v2 ou ultérieur. Le port local 8080 doit être libre. Les tests automatisés utilisent Bash, curl et grep.

```powershell
git clone https://github.com/gxx20/github-actions-devsecops.git
cd github-actions-devsecops
$env:IMAGE = "ghcr.io/gxx20/github-actions-devsecops:v1.1.0"
docker compose pull
docker compose up -d --wait
docker compose ps
curl.exe -i http://127.0.0.1:8080/health
```

Ouvrir [la page du service](http://127.0.0.1:8080). La version 1.1.0 indique le délai mesuré par le navigateur lors de chaque contrôle.

Pour construire l’image à partir des sources, exécuter les commandes suivantes à la racine du dépôt.

```powershell
$env:IMAGE = "devsecops-web:local"
docker build -t $env:IMAGE .
docker compose up -d --wait
```

## Retour à la version précédente

```powershell
$env:IMAGE = "ghcr.io/gxx20/github-actions-devsecops:v1.0.0"
docker compose pull
docker compose up -d --wait
docker compose ps
curl.exe -i http://127.0.0.1:8080/health
curl.exe -s http://127.0.0.1:8080/ | Select-String -SimpleMatch "<dd>1.0.0</dd>"
```

Le conteneur doit être sain et la page doit afficher 1.0.0. Le contrôle HTTP seul ne distingue pas les deux versions. Pour arrêter le laboratoire, exécuter `docker compose down`, puis `Remove-Item Env:IMAGE`.

## Limites

Le déploiement GitHub Actions est temporaire. Le retour arrière local recrée un seul conteneur et peut interrompre brièvement le service. Deux constructions du même commit ont produit des empreintes différentes. Pour reproduire exactement une image, utiliser son empreinte SHA256 plutôt que le seul tag de commit.

## Références

[GitHub Actions](https://docs.github.com/fr/actions) · [Registre de conteneurs GitHub](https://docs.github.com/fr/packages/working-with-a-github-packages-registry/working-with-the-container-registry) · [Docker Compose](https://docs.docker.com/compose/) · [Trivy](https://trivy.dev/docs/latest/) · [Nginx](https://nginx.org/en/docs/)
