# Énoncés des TP — Technologies SysOps

Support : Yaël Grosjean — yael.grosjean@protonmail.com

Un TP par demi-journée. Les `<votre-compte>` sont votre compte Docker Hub. Les durées sont des repères.

## TP1 — Une image versionnée

J1 matin, 85 min + 10 min de débrief

Léo a lancé une image latest construite sur son poste. Vous construisez l'image de suivi-lots proprement, vous la publiez avec un numéro de version et vous la lancez avec Podman.

Fichiers du TP : TP1/app/, TP1/requirements.txt, TP1/Dockerfile, TP1/Dockerfile.un-etage, TP1/rendu.md

### TP1.1 Préparer son poste (15 min)

1. Ouvrez le codespace de votre dépôt.
2. Créez un compte Docker Hub gratuit si vous n'en avez pas, puis un jeton d'accès personnel dans les paramètres du compte.
3. Connectez-vous avec `docker login -u <votre-compte>` : le jeton remplace le mot de passe.

Indice : La slide « Publier sur Docker Hub en trois commandes » montre la connexion.

Vous devez voir : Login Succeeded

### TP1.2 Construire l'image en deux étages (25 min)

1. Prédisez : laquelle des deux images sera la plus légère ?
2. Complétez les TODO de TP1/Dockerfile : le nom du premier étage, la copie de l'environnement depuis cet étage, le propriétaire du dossier /data, l'utilisateur lots.
3. Construisez une image avec TP1/Dockerfile.un-etage (un seul étage, qui garde les outils de construction) : `docker build -t suivi-lots:un-etage -f TP1/Dockerfile.un-etage TP1`.
4. Construisez une image avec votre Dockerfile : `docker build -t suivi-lots:deux-etages TP1`.
5. Comparez les tailles avec `docker images`, puis lancez `docker run --rm suivi-lots:deux-etages id`.

Indice : L'image de base du second étage est déjà écrite : `AS` nomme un étage, `COPY --from` le cite.

Vous devez voir : deux lignes dans docker images, la vôtre plus petite. id affiche l'utilisateur lots, uid=1000(lots)

### TP1.3 Taguer et publier sur Docker Hub (15 min)

1. Donnez à l'image deux-etages le nom complet `<votre-compte>/suivi-lots:1.0.0` avec `docker tag`.
2. Publiez-la avec `docker push`.

Indice : La slide « Publier sur Docker Hub en trois commandes » donne le nom complet d'une image.

Vous devez voir : le tag 1.0.0 sur la page Docker Hub du dépôt suivi-lots

### TP1.4 Lancer avec Podman et le faire relancer (15 min)

1. Prédisez : faut-il reconstruire l'image pour Podman ? Le conteneur reste-t-il arrêté après `kill 1` ?
2. Lancez l'image publiée avec Podman, par son nom complet, sur le port 8080 : `podman run -d --name lots -p 8080:8080 docker.io/<votre-compte>/suivi-lots:1.0.0`. Vérifiez avec `podman ps` et `curl localhost:8080/health`.
3. Supprimez ce conteneur (`podman rm -f lots`), puis relancez-le avec `sudo podman`, avec `--restart unless-stopped` et un volume `-v lots-donnees:/data`. Dans le codespace, Podman sans sudo ne relance pas un conteneur arrêté : pour cette étape, tout passe par `sudo podman`.
4. Envoyez un scan avec la commande `curl` donnée dans TP1/rendu.md.
5. Arrêtez l'application de l'intérieur : `sudo podman exec lots sh -c "kill 1"`. Puis lancez `sudo podman ps` et `sudo podman logs lots`.

Indice : La slide « Exploiter un conteneur en quatre gestes » donne les options --restart et -v.

Vous devez voir : podman ps montre le conteneur Up depuis quelques secondes, et podman logs montre deux démarrages de l'application

### TP1.5 Mettre à jour vers une nouvelle version (15 min)

1. Prédisez : le scan de l'étape précédente est-il encore là après la mise à jour ?
2. Dans TP1/app/main.py, changez `VERSION = "1.0.0"` en `VERSION = "1.1.0"`.
3. Reconstruisez l'image, taguez-la `<votre-compte>/suivi-lots:1.1.0` et publiez-la.
4. Remplacez le conteneur en gardant le même volume `lots-donnees`.

Indice : La slide « On ne modifie pas un conteneur, on le remplace » donne l'ordre des commandes.

Vous devez voir : curl localhost:8080/health renvoie la version 1.1.0. curl localhost:8080/scans renvoie encore le scan de l'étape précédente. Les deux tags existent sur Docker Hub

### Pour finir

- Vérifiez : deux tags 1.0.0 et 1.1.0 sur Docker Hub, deux démarrages dans podman logs, le scan retrouvé après la mise à jour.
- Complétez TP1/rendu.md, puis faites un commit « TP1 ».

### Bonus TP1

Pour ceux qui ont fini. Les réponses vont dans la section « Bonus » de rendu.md.

- TP1.B1 La couche la plus lourde (prolonge TP1.2) : Avec `docker history`, trouvez la couche la plus lourde de chaque image et expliquez l'écart.
- TP1.B2 Le tag et le digest (prolonge TP1.3) : Lancez l'image par son digest plutôt que par son tag. Retaguez 1.0.0 sur l'image 1.1.0 et constatez ce que désigne chacun.
- TP1.B3 Root dans le conteneur (prolonge TP1.4) : Avec `podman unshare cat /proc/self/uid_map`, trouvez à quel utilisateur de l'hôte correspond root dans le conteneur.

## TP2 — L'application sur un cluster

J1 après-midi, 110 min + 10 min de débrief

Karim veut que l'application se relance seule. Vous déployez votre image suivi-lots:1.1.0 sur un cluster Kubernetes, dans le Namespace logistique.

Fichiers du TP : TP2/k8s/namespace.yaml, TP2/k8s/deployment.yaml, TP2/k8s/service.yaml, TP2/rendu.md

### TP2.1 Créer le cluster (15 min)

1. Créez un cluster : `k3d cluster create lots`.
2. Regardez les nœuds : `kubectl get nodes`.

Indice : Un cluster k3d tourne dans des conteneurs Docker : `docker ps` les montre.

Vous devez voir : un nœud au statut Ready

### TP2.2 Créer le Namespace (10 min)

1. Complétez le TODO de TP2/k8s/namespace.yaml : le nom du Namespace est logistique.
2. Appliquez-le avec `kubectl apply -f TP2/k8s/namespace.yaml`, puis lancez `kubectl get namespaces`.

Indice : La slide « Le Namespace range les objets d'un projet » montre un manifeste.

Vous devez voir : logistique dans la liste des Namespaces

### TP2.3 Écrire le Deployment (30 min)

1. Complétez les TODO de TP2/k8s/deployment.yaml : 2 répliques, votre image `<votre-compte>/suivi-lots:1.1.0`, le label du Pod, le port 8080, les deux sondes sur /health. Pas d'image publiée ? Prenez l'image de secours donnée dans TP2/rendu.md.
2. Appliquez-le avec `kubectl apply -f TP2/k8s/deployment.yaml`.
3. Suivez les Pods : `kubectl get pods -n logistique`.

Indice : Le label du modèle de Pod égale le selector : relisez la slide « Le Deployment maintient le nombre de Pods ».

Vous devez voir : 2 Pods Running, tous deux prêts (1/1)

### TP2.4 Exposer par un Service (20 min)

1. Complétez les TODO de TP2/k8s/service.yaml, puis appliquez-le.
2. Dans un terminal : `kubectl port-forward service/suivi-lots 8080:8080 -n logistique`. Le port 8080 est déjà pris ? Supprimez le conteneur du TP1 : `sudo podman rm -f lots`.
3. Dans un second terminal : `curl localhost:8080/health`.

Indice : La slide « Trois ports à ne pas confondre » dit lequel écrire où.

Vous devez voir : la réponse de l'application, avec la version 1.1.0

### TP2.5 Supprimer un Pod (10 min)

1. Prédisez : combien de Pods verrez-vous après la suppression de l'un des deux ?
2. Supprimez un des deux Pods : `kubectl delete pod <nom du Pod> -n logistique`.
3. Regardez les Pods avec `kubectl get pods -n logistique`, puis lisez le journal du nouveau Pod avec `kubectl logs <nom du nouveau Pod> -n logistique`.

Indice : La slide « Lire ce qui se passe dans le cluster » donne la commande des journaux.

Vous devez voir : 2 Pods, dont un tout jeune (colonne AGE) ; dans son journal, le démarrage de l'application

### TP2.6 Mettre à jour puis revenir en arrière (25 min)

1. Prédisez : les anciens Pods s'arrêtent-ils ?
2. Dans TP2/k8s/deployment.yaml, passez l'image à `1.9.9`, un tag qui n'existe pas, puis appliquez.
3. Observez avec `kubectl get pods -n logistique`. Trouvez la cause de l'erreur avec `kubectl describe pod <le Pod en erreur> -n logistique` et `kubectl get events -n logistique`.
4. Revenez en arrière : `kubectl rollout undo deployment/suivi-lots -n logistique`, puis `kubectl rollout history deployment/suivi-lots -n logistique`.
5. Remettez `1.1.0` dans deployment.yaml, pour que le fichier dise ce qui tourne.

Indice : Les slides « La mise à jour remplace les Pods un par un » et « Revenir en arrière en une commande » montrent les commandes.

Vous devez voir : un Pod en ImagePullBackOff et les deux anciens toujours Running. Dans les événements, le tag 1.9.9 introuvable. Après undo, rollout history affiche deux lignes

### Pour finir

- Vérifiez : 2 Pods Running, et rollout history avec deux lignes.
- Complétez TP2/rendu.md, puis faites un commit « TP2 ».

### Bonus TP2

Pour ceux qui ont fini. Les réponses vont dans la section « Bonus » de rendu.md.

- TP2.B1 Limiter la mémoire (prolonge TP2.3) : Limitez chaque conteneur à 128 Mo de mémoire avec `resources.limits`, et retrouvez la limite dans `kubectl describe`.
- TP2.B2 Qui gagne, kubectl ou le fichier ? (prolonge TP2.5) : Passez à 4 répliques avec `kubectl scale`, puis remettez 2 dans le manifeste et appliquez. Qui a gagné ?
- TP2.B3 Dire pourquoi une révision existe (prolonge TP2.6) : Ajoutez l'annotation `kubernetes.io/change-cause` pour que l'historique dise pourquoi chaque révision existe.

## TP3 — Ingress et volume

J2 matin, 93 min + 10 min de débrief

Les scanners de Karim doivent joindre l'application par une adresse stable, et les scans doivent survivre à un redémarrage.

Fichiers du TP : TP3/k8s/namespace.yaml, TP3/k8s/deployment.yaml, TP3/k8s/service.yaml, TP3/k8s/ingress.yaml, TP3/k8s/pvc.yaml, TP3/rendu.md

### TP3.1 Recréer le cluster avec un port d'entrée (10 min)

1. Supprimez d'abord le cluster du TP2 : `k3d cluster delete lots`.
2. Créez le nouveau cluster avec la commande de TP3/rendu.md : elle ouvre le port 8081 du codespace vers Traefik.
3. Appliquez le Namespace, le Deployment et le Service fournis, fichier par fichier. Le Deployment fourni utilise l'image de secours en 1.1.0 indiquée dans TP3/rendu.md.

Indice : Un `apply` sur tout le dossier échouerait : ingress.yaml et pvc.yaml ont encore des TODO.

Vous devez voir : 1 Pod Running

### TP3.2 Exposer par un Ingress (25 min)

1. Complétez les TODO de TP3/k8s/ingress.yaml : les chemins /health et /scans, le nom du Service et son port.
2. Appliquez-le, puis lancez `curl localhost:8081/health`.

Indice : Le port est celui du Service, pas celui du conteneur : relisez la slide « Un manifeste Ingress ».

Vous devez voir : curl localhost:8081/health répond, sans port-forward

### TP3.3 Constater la perte des scans (15 min)

1. Envoyez 3 scans avec la commande de TP3/rendu.md, en changeant le numéro de lot à chaque fois.
2. Prédisez : combien de scans restera-t-il après la suppression du Pod ?
3. Supprimez le Pod : `kubectl delete pod -n logistique -l app=suivi-lots`. Attendez le nouveau Pod, puis lancez `curl localhost:8081/scans`.

Indice : La slide « Sans volume, les données meurent avec le Pod » explique pourquoi.

Vous devez voir : curl localhost:8081/scans renvoie une liste vide : []

### TP3.4 Réclamer un volume (28 min)

1. Complétez les TODO de TP3/k8s/pvc.yaml : la classe de stockage, le mode d'accès, la taille. Appliquez-le, puis lancez `kubectl get pvc -n logistique`.
2. Dans TP3/k8s/deployment.yaml, ajoutez `volumes` et `volumeMounts` pour monter le volume sur /data, puis appliquez-le.
3. Attendez la fin du déploiement : `kubectl rollout status deployment/suivi-lots -n logistique`. Relancez `kubectl get pvc -n logistique`.

Indice : Les slides « Le PVC, puis le volume monté dans le Deployment » et « Une seule réplique pour une base SQLite » montrent les blocs.

Vous devez voir : Pending avant l'apply du Deployment (c'est normal), puis Bound

### TP3.5 Vérifier que les scans survivent (15 min)

1. Envoyez 3 scans, puis supprimez le Pod.
2. Prédisez à nouveau : combien de scans restera-t-il ?
3. Attendez le nouveau Pod, puis lancez `curl localhost:8081/scans`.

Indice : La slide « Le PVC demande, la StorageClass crée le PV » dit où vivent les données.

Vous devez voir : les 3 scans sont toujours là

### Pour finir

- Vérifiez : 3 scans toujours présents après la suppression du Pod, avec le volume.
- Complétez TP3/rendu.md, puis faites un commit « TP3 ».

### Bonus TP3

Pour ceux qui ont fini. Les réponses vont dans la section « Bonus » de rendu.md.

- TP3.B1 Une route de plus (prolonge TP3.2) : Ajoutez une règle à l'Ingress qui envoie /version vers le même Service.
- TP3.B2 Où sont les données (prolonge TP3.4) : Trouvez où `local-path` range les données sur le nœud avec `kubectl describe pv`.
- TP3.B3 Supprimer le Deployment, puis le PVC (prolonge TP3.5) : Supprimez le Deployment et recréez-le : les scans sont-ils là ? Et après `kubectl delete pvc` ?

## TP4 — Le pipeline

J2 après-midi, 120 min + 10 min de débrief

Thomas interdit tout déploiement depuis un poste. Chaque push sur main doit construire l'image, la publier, la déployer et vérifier qu'elle répond.

Fichiers du TP : TP4/deploiement.yml, TP4/k8s/, actions/test-fumee/, TP4/rendu.md

### TP4.1 Ranger le jeton dans un secret (10 min)

1. Dans votre dépôt GitHub, créez deux secrets d'Actions : `DOCKERHUB_USERNAME` (votre compte Docker Hub) et `DOCKERHUB_TOKEN` (un jeton d'accès personnel, créé sur Docker Hub pour ce dépôt).

Indice : La slide « Le jeton de Docker Hub va dans un secret » donne le chemin du menu.

Vous devez voir : les deux noms dans la liste des secrets, sans leur valeur

### TP4.2 Construire et publier dans le workflow (30 min)

1. Déplacez le squelette : `mkdir -p .github/workflows`, puis `git mv TP4/deploiement.yml .github/workflows/deploiement.yml`.
2. Complétez les TODO du job `image` : la connexion avec les deux secrets, la construction depuis le dossier TP1 (`context` et `file`), le tag `${{ github.sha }}`, la publication.
3. Faites un commit et poussez.

Indice : La slide « Construire et publier dans le workflow » montre ces lignes.

Vous devez voir : le job image vert et un tag de 40 caractères sur Docker Hub (le job deploiement échoue encore : c'est normal)

### TP4.3 Déployer sur un cluster (25 min)

1. Dans le job `deploiement`, la création du cluster k3d et l'`apply` des manifestes de TP4/k8s/ sont fournis. Ce cluster disparaît à la fin du job : chaque exécution déploie sur un cluster neuf, ce qui prend quelques minutes.
2. Complétez l'étape « Déployer l'image du commit » : `kubectl set image` avec le tag du commit, puis `kubectl rollout status`.
3. Faites un commit et poussez.

Indice : La slide « Déployer l'image du commit sur le cluster » montre les deux commandes.

Vous devez voir : successfully rolled out dans le journal du job

### TP4.4 Écrire l'action de test de fumée (30 min)

1. Prédisez : que devient le pipeline si /health ne répond pas ?
2. Complétez les TODO de actions/test-fumee/action.yml (entrée `url`, sortie `statut`, `runs`), de son Dockerfile et de entrypoint.sh.
3. Testez l'action dans le codespace, sans pousser, contre l'application du TP1 lancée par Podman : les commandes `docker build` puis `docker run` sont données dans TP4/rendu.md.
4. Dans le workflow, complétez l'étape « Test de fumée » qui appelle l'action après le déploiement. L'URL à tester est donnée dans le squelette.

Indice : Les slides « Une action Docker personnalisée » et « Le Dockerfile et le script de l'action » montrent les trois fichiers.

Vous devez voir : le code 200 affiché par le script, dans le codespace puis dans le journal du job

### TP4.5 Obtenir une exécution verte (10 min)

1. Faites un commit, poussez, puis ouvrez l'onglet Actions de votre dépôt.

Indice : Une exécution prend quelques minutes : le cluster est créé à chaque fois.

Vous devez voir : les deux jobs verts

### TP4.6 Vérifier que l'action détecte une panne (15 min)

1. Prédisez : de quelle couleur sera le pipeline ?
2. Dans le workflow, remplacez /health par /absent dans l'URL de l'action, puis poussez.
3. Remettez /health et poussez à nouveau.

Indice : Le script de l'action sort en erreur quand la réponse n'est pas un succès.

Vous devez voir : le job deploiement rouge, en échec à l'étape de l'action. Puis les deux jobs de nouveau verts

### Pour finir

- Vérifiez : les deux jobs verts avec /health, le job deploiement rouge avec /absent.
- Complétez TP4/rendu.md, puis faites un commit « TP4 ».

### Bonus TP4

Pour ceux qui ont fini. Les réponses vont dans la section « Bonus » de rendu.md.

- TP4.B1 Un tag de version lisible (prolonge TP4.2) : Ajoutez un second tag de version lisible (`1.2.0`) quand le commit porte un tag Git.
- TP4.B2 Un message d'erreur clair (prolonge TP4.6) : Faites échouer l'action avec un message clair quand le statut n'est pas 200.
