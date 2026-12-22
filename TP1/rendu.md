# TP1 — Une image versionnée

Remplacez chaque TODO par ce que vous avez obtenu. Gardez les titres tels quels. Rien n'est à remettre : comparez ensuite avec la solution du README.

## Préparer son poste

La ligne affichée par `docker login` : TODO(TP1.1-a)

## Construire l'image en deux étages

| image | taille |
|---|---|
| suivi-lots:un-etage | TODO(TP1.2-e) |
| suivi-lots:deux-etages | TODO(TP1.2-f) |

Sortie de `docker run --rm suivi-lots:deux-etages id` : TODO(TP1.2-g)

## Taguer et publier sur Docker Hub

Nom complet de l'image publiée, avec son tag : TODO(TP1.3-a)

## Lancer avec Podman et le faire relancer

Commande pour envoyer un scan :

```
curl -X POST localhost:8080/scans -H 'Content-Type: application/json' -d '{"lot":"LOT-0412","lieu":"Le Havre"}'
```

Sortie de `sudo podman ps`, après le `kill 1` : TODO(TP1.4-a)

Les lignes de `sudo podman logs lots` qui montrent les deux démarrages : TODO(TP1.4-b)

## Mettre à jour vers une nouvelle version

Sortie de `curl localhost:8080/health` : TODO(TP1.5-a)

Sortie de `curl localhost:8080/scans` : TODO(TP1.5-b)

Les deux tags vus sur Docker Hub : TODO(TP1.5-c)

## Bonus

- TP1.B1 : TODO(TP1.B1)
- TP1.B2 : TODO(TP1.B2)
- TP1.B3 : TODO(TP1.B3)
