# TP3 — Ingress et volume

Remplacez chaque TODO par ce que vous avez obtenu. Gardez les titres tels quels. Rien n'est à remettre : comparez ensuite avec la solution du README.

Image de secours, pour qui n'a pas terminé le TP1 : `yaeltechexperts/suivi-lots:1.1.0` (à écrire à la place de votre image dans le Deployment).

Commande qui crée le cluster, avec le port d'entrée 8081 :

```
k3d cluster create lots -p "8081:80@loadbalancer"
```

Commande pour envoyer un scan (changez le numéro de lot à chaque fois) :

```
curl -X POST localhost:8081/scans -H 'Content-Type: application/json' -d '{"lot":"LOT-0412","lieu":"Le Havre"}'
```

## Recréer le cluster avec un port d'entrée

Rien à noter.

## Exposer par un Ingress

Réponse de `curl localhost:8081/health` : TODO(TP3.2-e)

## Constater la perte des scans

Réponse de `curl localhost:8081/scans` après la suppression du Pod : TODO(TP3.3-a)

## Réclamer un volume

Sortie de `kubectl get pvc -n logistique`, une fois le Deployment appliqué : TODO(TP3.4-f)

## Vérifier que les scans survivent

Réponse de `curl localhost:8081/scans` avant la suppression du Pod : TODO(TP3.5-a)

Réponse de `curl localhost:8081/scans` après la suppression du Pod : TODO(TP3.5-b)

## Bonus

- TP3.B1 : TODO(TP3.B1)
- TP3.B2 : TODO(TP3.B2)
- TP3.B3 : TODO(TP3.B3)
