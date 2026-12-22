# TP4 — Le pipeline

Remplacez chaque TODO par ce que vous avez obtenu. Gardez les titres tels quels. Rien n'est à remettre : comparez ensuite avec la solution du README.

Pour tester l'action dans le codespace, sans pousser, il faut l'application du TP1 lancée par Podman sur le port 8080. Si elle ne tourne plus, relancez-la :

```
sudo podman run -d --name lots -p 8080:8080 docker.io/<votre-compte>/suivi-lots:1.1.0
sudo podman ps
```

Puis :

```
docker build -t test-fumee actions/test-fumee
docker run --rm --network host -e GITHUB_OUTPUT=/dev/stdout test-fumee http://localhost:8080/health
```

## Ranger le jeton dans un secret

Rien à noter.

## Construire et publier dans le workflow

Le tag de l'image publiée, vu sur Docker Hub : TODO(TP4.2-g)

## Déployer sur un cluster

La ligne du journal du job qui annonce la fin du déploiement : TODO(TP4.3-c)

## Écrire l'action de test de fumée

Sortie de la commande `docker run` ci-dessus : TODO(TP4.4-k)

## Obtenir une exécution verte

Lien de l'exécution verte : TODO(TP4.5-a)

## Vérifier que l'action détecte une panne

Lien de l'exécution rouge : TODO(TP4.6-a)

La ligne du journal qui donne la cause : TODO(TP4.6-b)

## Bonus

- TP4.B1 : TODO(TP4.B1)
- TP4.B2 : TODO(TP4.B2)
