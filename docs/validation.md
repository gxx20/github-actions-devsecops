# Validation du pipeline

| Scénario | Résultat observé |
| --- | --- |
| [Premier scan](https://github.com/gxx20/github-actions-devsecops/actions/runs/51985321995) | Trois CVE de gravité élevée sur chacun des paquets `busybox`, `busybox-binsh` et `ssl_client`. Publication et déploiement ignorés. |
| [Mise à jour des paquets](https://github.com/gxx20/github-actions-devsecops/actions/runs/51985596825) | Aucun secret détecté, aucune configuration à corriger au seuil retenu et aucune vulnérabilité bloquante. Les trois jobs ont réussi. |
| [Erreur volontaire](https://github.com/gxx20/github-actions-devsecops/actions/runs/51987189085) | Le test attendait 503 sur `/health`. Le serveur a répondu 200. Le script a quitté avec le code 1. |
| [Correction sur la branche de test](https://github.com/gxx20/github-actions-devsecops/actions/runs/51987421210) | Le test attend de nouveau 200. La CI a réussi. La branche ne pouvait pas publier, même après correction. |
| [Fusion sur main](https://github.com/gxx20/github-actions-devsecops/actions/runs/51987698575) | Les trois jobs ont réussi pour le commit `4cd2430`. |
| [v1.0.0](https://github.com/gxx20/github-actions-devsecops/actions/runs/51987703690) et [v1.1.0](https://github.com/gxx20/github-actions-devsecops/actions/runs/51987703991) | Les deux tags ont été publiés. Les tests temporaires ont confirmé les versions attendues. |
| Retour arrière local | Docker Compose a remplacé la version 1.1.0 par la 1.0.0. Le conteneur était sain, la page indiquait 1.0.0 et le contrôle de disponibilité renvoyait HTTP 200 avec le corps `ok`. |

## Empreintes relevées à la publication

| Tag GHCR | Digest SHA256 |
| --- | --- |
| `v1.0.0` | `e21babe1eb836356fcf3645c72a57321842daccf828e42ba5ccc17e382999e8a` |
| `v1.1.0` | `2f6cda840d660255dede2459b553bc1d117ee8841022d60700ead0564928af9e` |

Les exécutions sur `main` et sur le tag `v1.1.0` ont écrit sur le même tag de commit. Le contrôle temporaire confirme la version de la page, sans garantir que le digest testé est celui du job qui vient de publier.

## Captures

<details>
<summary>1. Page de disponibilité en version 1.0.0</summary>

![Page de disponibilité en version 1.0.0](../screenshots/01-application-web.png)

</details>

<details>
<summary>2. Conteneur local et contrôle HTTP</summary>

![Conteneur local et contrôle HTTP](../screenshots/02-conteneur-docker.png)

</details>

<details>
<summary>3. Arrêt de la livraison après le premier scan</summary>

![Arrêt de la livraison après le premier scan](../screenshots/03-blocage-trivy.png)

</details>

<details>
<summary>4. Première livraison réussie après mise à jour de BusyBox</summary>

![Première livraison réussie après mise à jour de BusyBox](../screenshots/04-pipeline-ci-valide.png)

</details>

<details>
<summary>5. Codes HTTP et version attendus</summary>

![Codes HTTP et version attendus](../screenshots/05-tests-http.png)

</details>

<details>
<summary>6. Analyse du dépôt, du Dockerfile et de l’image</summary>

![Analyse du dépôt, du Dockerfile et de l’image](../screenshots/06-analyse-trivy.png)

</details>

<details>
<summary>7. Bilan de sécurité et artefacts</summary>

![Bilan de sécurité et artefacts](../screenshots/07-rapport-securite.png)

</details>

<details>
<summary>8. Publication des couches et empreinte de l’image</summary>

![Publication des couches et empreinte de l’image](../screenshots/08-publication-ghcr.png)

</details>

<details>
<summary>9. Image publique dans GitHub Container Registry</summary>

![Image publique dans GitHub Container Registry](../screenshots/09-image-docker-publiee.png)

</details>

<details>
<summary>10. Échec volontaire du test HTTP</summary>

![Échec volontaire du test HTTP](../screenshots/10-echec-controle.png)

</details>

<details>
<summary>11. CI réussie sur la branche de test, livraison ignorée</summary>

![CI réussie sur la branche de test, livraison ignorée](../screenshots/11-correction-pipeline.png)

</details>

<details>
<summary>12. Temps de réponse affiché en version 1.1.0</summary>

![Temps de réponse affiché en version 1.1.0](../screenshots/12-deploiement-valide.png)

</details>

<details>
<summary>13. Retour de la version 1.1.0 à la version 1.0.0</summary>

![Retour de la version 1.1.0 à la version 1.0.0](../screenshots/13-rollback.png)

</details>
