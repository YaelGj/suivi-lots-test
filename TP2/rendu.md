# TP2 — L'application sur un cluster

Remplacez chaque TODO par ce que vous avez obtenu. Gardez les titres tels quels. Rien n'est à remettre : comparez ensuite avec la solution du README.

Image de secours, pour qui n'a pas terminé le TP1 : `yaeltechexperts/suivi-lots:1.1.0` (à écrire à la place de votre image dans le Deployment).

## Créer le cluster

Sortie de `kubectl get nodes` : TODO(TP2.1-a)

## Créer le Namespace

Rien à noter : le résultat est dans `TP2/k8s/namespace.yaml`.

## Écrire le Deployment

Rien à noter : le résultat est dans `TP2/k8s/deployment.yaml`.

## Exposer par un Service

Sortie de `kubectl get all -n logistique` : TODO(TP2.4-d)

## Supprimer un Pod

Sortie de `kubectl get pods -n logistique` après la suppression : TODO(TP2.5-a)

Les premières lignes de `kubectl logs` du nouveau Pod : TODO(TP2.5-b)

## Mettre à jour puis revenir en arrière

La cause de l'ImagePullBackOff, recopiée des événements : TODO(TP2.6-a)

Sortie de `kubectl rollout history deployment/suivi-lots -n logistique` : TODO(TP2.6-b)

## Bonus

- TP2.B1 : TODO(TP2.B1)
- TP2.B2 : TODO(TP2.B2)
- TP2.B3 : TODO(TP2.B3)
