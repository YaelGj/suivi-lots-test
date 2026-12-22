# suivi-lots — Technologies SysOps (CESI)

Dépôt modèle du module Technologies SysOps (nom du dépôt : technologies-sys-ops). Cas fictif, exercice pédagogique : l'application « suivi des lots » de GrandArome enregistre chaque sac de café scanné à l'entrepôt.

Support : Yaël Grosjean — yael.grosjean@protonmail.com

## Démarrer

1. Cliquez sur « Use this template », créez votre dépôt public, puis ouvrez-le dans un codespace.
2. Le codespace installe Docker, Podman, kubectl et k3d. Attendez la fin de la création.
3. Un dossier par demi-journée : `TP1` à `TP4`. Les énoncés sont dans `TP.md`. À la racine : `cheatsheet.pdf` (la fiche de référence) et `support-cours.pdf` (le support du cours).
4. Dans chaque dossier, `rendu.md` sert à noter vos résultats : remplacez chaque `TODO(...)`. Rien n'est à remettre.
5. Pour comparer, la solution est plus bas dans ce fichier. Faites un commit à la fin de chaque étape.

Les `TODO(...)` des autres fichiers (Dockerfile, manifestes, workflow, action) sont à remplacer par votre code.

## L'IA comme un prof

Vous pouvez demander de l'aide à une IA, comme à un formateur. Collez d'abord ce texte :

> Tu es mon formateur en SysOps. Je suis débutant et je fais le TP indiqué ci-dessous. Ne me donne jamais la solution ni un fichier complet. Réponds par une question qui m'aide à trouver moi-même, ou par un indice d'une phrase. Si je colle un message d'erreur, explique ce qu'il veut dire et où chercher, sans corriger le fichier à ma place. Réponds en français, en 5 lignes au plus.

Les complétions automatiques de Copilot sont désactivées dans ce codespace : c'est vous qui écrivez.

## Erreurs fréquentes

Copiez le message exact avant de demander de l'aide.

| Message ou symptôme | Cause et correction |
|---|---|
| `"/" is not a shared mount, this could cause issues or missing mounts with rootless containers` au lancement de `podman` | Un avertissement sans effet pour ce TP : le conteneur démarre. |
| Le conteneur Podman reste arrêté après `kill 1` (statut Exited) | Vous avez lancé `podman` sans `sudo` : dans le codespace, seul `sudo podman` le relance. Refaites le lancement avec `sudo podman`. |
| `docker push` refusé (`denied` ou `insufficient_scope`) | Le nom de l'image ne commence pas par votre compte Docker Hub, ou vous n'êtes pas connecté : `docker tag`, puis `docker login`. |
| `port-forward` échoue sur le port 8080 (`address already in use`) | Le conteneur du TP1 occupe encore le port : `sudo podman rm -f lots`. |
| `ImagePullBackOff` au TP2, étape 6 | Normal : le tag 1.9.9 n'existe pas, c'est le but. Ailleurs, vérifiez le nom de l'image et son tag. |
| `curl localhost:8081/health` répond `404 page not found` | Traefik n'a pas de règle pour ce chemin, ou l'Ingress cite un mauvais Service ou un mauvais port. |
| `kubectl get pvc` affiche `Pending` | Normal tant qu'aucun Pod n'utilise le volume : il passe à `Bound` après l'apply du Deployment. |
| Un scan envoyé juste après l'apply du Deployment a disparu | Le scan est parti vers l'ancien Pod, en cours d'arrêt. Attendez `kubectl rollout status` avant d'envoyer les scans. |
| `kubectl apply -f TP3/k8s/` échoue | ingress.yaml ou pvc.yaml a encore un TODO : appliquez les fichiers un par un. |

## La solution

Elle est visible dès le début : essayez d'abord, puis comparez. Rien n'est à remettre.

### TP1 — Une image versionnée

Commandes :

```
docker login -u <votre-compte>
docker build -t suivi-lots:un-etage -f TP1/Dockerfile.un-etage TP1
docker build -t suivi-lots:deux-etages TP1
docker images
docker run --rm suivi-lots:deux-etages id
docker tag suivi-lots:deux-etages <votre-compte>/suivi-lots:1.0.0
docker push <votre-compte>/suivi-lots:1.0.0
podman run -d --name lots -p 8080:8080 docker.io/<votre-compte>/suivi-lots:1.0.0
podman ps
podman rm -f lots
sudo podman run -d --name lots -p 8080:8080 --restart unless-stopped -v lots-donnees:/data docker.io/<votre-compte>/suivi-lots:1.0.0
curl -X POST localhost:8080/scans -H 'Content-Type: application/json' -d '{"lot":"LOT-0412","lieu":"Le Havre"}'
sudo podman exec lots sh -c "kill 1"
sudo podman ps
sudo podman logs lots
# VERSION = "1.1.0" dans TP1/app/main.py, puis :
docker build -t <votre-compte>/suivi-lots:1.1.0 TP1
docker push <votre-compte>/suivi-lots:1.1.0
sudo podman rm -f lots
sudo podman run -d --name lots -p 8080:8080 --restart unless-stopped -v lots-donnees:/data docker.io/<votre-compte>/suivi-lots:1.1.0
```

`TP1/Dockerfile`

```dockerfile
# Étage 1 : installe les dépendances avec tous les outils de construction.
FROM python:3.12 AS construction
WORKDIR /app
COPY requirements.txt .
RUN python -m venv /venv && /venv/bin/pip install -r requirements.txt

# Étage 2 : image légère, sans les outils de construction.
FROM python:3.12-slim
COPY --from=construction /venv /venv
COPY app/ /app/app/
WORKDIR /app
# /data reçoit la base des scans : il doit appartenir à lots.
RUN useradd --create-home lots && mkdir /data && chown lots /data
USER lots
EXPOSE 8080
CMD ["/venv/bin/uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
```

Valeurs attendues dans `rendu.md` :

| id | valeur attendue |
|---|---|
| TP1.1-a | `Login Succeeded` |
| TP1.2-e | environ 1,68 Go (affichage de `docker images` : `1.68GB`) |
| TP1.2-f | environ 219 Mo (affichage de `docker images` : `219MB`) ; l'image à deux étages est la plus légère |
| TP1.2-g | `uid=1000(lots)` en début de ligne ; le reste de la ligne (`gid=1000(lots) groups=1000(lots)`) est supposé |
| TP1.3-a | `<compte>/suivi-lots:1.0.0` |
| TP1.4-a | une ligne pour le conteneur `lots` (image `docker.io/<compte>/suivi-lots:1.0.0`, port `0.0.0.0:8080->8080/tcp`), statut `Up` depuis quelques secondes ; les colonnes exactes sont supposées |
| TP1.4-b | deux lignes `Démarrage de suivi-lots 1.0.0, base /data/scans.db`, une par démarrage ; d'autres lignes de journal peuvent s'intercaler (supposé) |
| TP1.5-a | `{"status":"ok","version":"1.1.0"}` |
| TP1.5-b | `[{"lot":"LOT-0412","lieu":"Le Havre"}]` si l'élève a envoyé la commande du rendu.md ; sinon le scan qu'il a envoyé |
| TP1.5-c | les deux tags `1.0.0` et `1.1.0` du dépôt `<compte>/suivi-lots` |
| TP1.B1 | la couche la plus lourde de l'image à un étage est celle qui installe les dépendances avec les outils de construction ; dans l'image à deux étages, c'est la copie de l'environnement `/venv` (supposé : couches non relevées) |
| TP1.B2 | un digest a la forme `sha256:` suivi de 64 caractères hexadécimaux ; après le nouveau tag, `1.0.0` désigne l'image 1.1.0, alors que le digest désigne toujours la même image |
| TP1.B3 | root du conteneur correspond à l'utilisateur de l'hôte qui lance Podman : une ligne `0   <uid de l'hôte>   1` (supposé : uid 1000 dans le codespace) |

### TP2 — L'application sur un cluster

Commandes :

```
k3d cluster create lots
kubectl get nodes
kubectl apply -f TP2/k8s/namespace.yaml
kubectl apply -f TP2/k8s/deployment.yaml -f TP2/k8s/service.yaml
kubectl get all -n logistique
kubectl port-forward service/suivi-lots 8080:8080 -n logistique
kubectl delete pod <nom du Pod> -n logistique
kubectl logs <nom du nouveau Pod> -n logistique
# image 1.9.9 dans deployment.yaml, puis :
kubectl apply -f TP2/k8s/deployment.yaml
kubectl describe pod <le Pod en erreur> -n logistique
kubectl get events -n logistique
kubectl rollout undo deployment/suivi-lots -n logistique
kubectl rollout history deployment/suivi-lots -n logistique
```

`TP2/k8s/namespace.yaml`

```yaml
# Un espace à part pour les objets du département Logistique.
apiVersion: v1
kind: Namespace
metadata:
  name: logistique
```

`TP2/k8s/deployment.yaml`

```yaml
# Kubernetes garde toujours 2 copies de suivi-lots en service.
apiVersion: apps/v1
kind: Deployment
metadata:
  name: suivi-lots
  namespace: logistique
spec:
  replicas: 2
  selector:
    matchLabels:
      app: suivi-lots
  template:
    metadata:
      labels:
        app: suivi-lots              # le même label que le selector
    spec:
      containers:
        - name: suivi-lots
          image: yaeltechexperts/suivi-lots:1.1.0
          ports:
            - containerPort: 8080
          livenessProbe:             # sinon Kubernetes redémarre le conteneur
            httpGet:
              path: /health
              port: 8080
          readinessProbe:            # sinon le Service ne lui envoie rien
            httpGet:
              path: /health
              port: 8080
```

`TP2/k8s/service.yaml`

```yaml
# Une adresse stable devant les Pods qui portent le label app: suivi-lots.
apiVersion: v1
kind: Service
metadata:
  name: suivi-lots
  namespace: logistique
spec:
  selector:
    app: suivi-lots
  ports:
    - port: 8080
      targetPort: 8080
```

Valeurs attendues dans `rendu.md` :

| id | valeur attendue |
|---|---|
| TP2.1-a | une ligne : nœud `k3d-lots-server-0`, statut `Ready`, version `v1.35.5+k3s1` (k3s v1.35.5 avec k3d v5.9.0) ; ROLES supposé `control-plane` |
| TP2.4-d | `pod/suivi-lots-<hash>-<5 caractères>` en double, `1/1   Running   0`, un `service/suivi-lots` de type `ClusterIP` avec `8080/TCP`, un `deployment.apps/suivi-lots` à `2/2`, un `replicaset.apps/suivi-lots-<hash>` à `2   2   2` ; les adresses IP et les âges varient |
| TP2.5-a | 2 Pods `1/1   Running`, dont un avec un AGE de quelques secondes et un nom différent de celui supprimé (une ligne `Terminating` peut rester un instant, supposé) |
| TP2.5-b | `Démarrage de suivi-lots 1.1.0, base /data/scans.db` ; d'autres lignes de journal peuvent suivre (supposé) |
| TP2.6-a | la ligne `Failed to pull image "<compte>/suivi-lots:1.9.9": rpc error: code = NotFound desc = failed to pull and unpack image "docker.io/<compte>/suivi-lots:1.9.9": failed to resolve reference "docker.io/<compte>/suivi-lots:1.9.9": docker.io/<compte>/suivi-lots:1.9.9: not found` (forme relevée sur un runner le 22/12/2026 avec `nginx:1.99.99`, voir les notes) |
| TP2.6-b | un en-tête `REVISION   CHANGE-CAUSE` puis deux lignes, les révisions `2` et `3`, avec `<none>` dans CHANGE-CAUSE |
| TP2.B1 | `kubectl describe pod` montre `Limits:` puis `memory:  128Mi` (supposé : mise en page non relevée) |
| TP2.B2 | le manifeste gagne : `kubectl apply` remet 2 répliques (supposé : non essayé) |
| TP2.B3 | la colonne CHANGE-CAUSE de `rollout history` affiche le texte de l'annotation au lieu de `<none>` (supposé : non essayé) |

### TP3 — Ingress et volume

Commandes :

```
k3d cluster delete lots
k3d cluster create lots -p "8081:80@loadbalancer"
kubectl apply -f TP3/k8s/namespace.yaml
kubectl apply -f TP3/k8s/deployment.yaml -f TP3/k8s/service.yaml
kubectl apply -f TP3/k8s/ingress.yaml
curl localhost:8081/health
curl -X POST localhost:8081/scans -H 'Content-Type: application/json' -d '{"lot":"LOT-0412","lieu":"Le Havre"}'
kubectl delete pod -n logistique -l app=suivi-lots
curl localhost:8081/scans
kubectl apply -f TP3/k8s/pvc.yaml
kubectl apply -f TP3/k8s/deployment.yaml
kubectl rollout status deployment/suivi-lots -n logistique
kubectl get pvc -n logistique
```

`TP3/k8s/deployment.yaml`

```yaml
# Une seule copie : SQLite n'accepte pas deux Pods qui écrivent dans le même fichier.
apiVersion: apps/v1
kind: Deployment
metadata:
  name: suivi-lots
  namespace: logistique
spec:
  replicas: 1
  selector:
    matchLabels:
      app: suivi-lots
  template:
    metadata:
      labels:
        app: suivi-lots
    spec:
      volumes:
        - name: donnees                # nom du volume dans le Pod
          persistentVolumeClaim:
            claimName: suivi-lots-donnees
      containers:
        - name: suivi-lots
          image: yaeltechexperts/suivi-lots:1.1.0
          ports:
            - containerPort: 8080
          volumeMounts:
            - name: donnees            # même nom que dans volumes
              mountPath: /data
          livenessProbe:
            httpGet:
              path: /health
              port: 8080
          readinessProbe:
            httpGet:
              path: /health
              port: 8080
```

`TP3/k8s/ingress.yaml`

```yaml
# Traefik envoie /health et /scans au Service suivi-lots.
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: suivi-lots
  namespace: logistique
spec:
  rules:
    - http:
        paths:
          - path: /health
            pathType: Prefix
            backend:
              service:
                name: suivi-lots       # nom du Service
                port:
                  number: 8080         # champ port du Service
          - path: /scans
            pathType: Prefix
            backend:
              service:
                name: suivi-lots
                port:
                  number: 8080
```

`TP3/k8s/pvc.yaml`

```yaml
# Une demande de 1 Gi ; local-path crée le volume quand un Pod le monte.
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: suivi-lots-donnees
  namespace: logistique
spec:
  storageClassName: local-path
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
```

Valeurs attendues dans `rendu.md` :

| id | valeur attendue |
|---|---|
| TP3.2-e | `{"status":"ok","version":"1.1.0"}` |
| TP3.3-a | `[]` |
| TP3.4-f | une ligne `suivi-lots-donnees`, statut `Bound`, volume `pvc-<identifiant>`, capacité `1Gi`, mode `RWO`, classe `local-path` ; avant l'apply du Deployment le statut est `Pending` (normal) ; les colonnes supplémentaires et l'âge varient |
| TP3.5-a | la liste des 3 scans envoyés, par exemple `[{"lot":"LOT-0412","lieu":"Le Havre"}, …]` |
| TP3.5-b | la même liste de 3 scans |
| TP3.B1 | `curl localhost:8081/version` répond `{"version":"1.1.0"}` |
| TP3.B2 | un dossier sous `/var/lib/rancher/k3s/storage/` sur le nœud (nom du dossier supposé : `pvc-<identifiant>_logistique_suivi-lots-donnees`) |
| TP3.B3 | après suppression et recréation du Deployment, les scans sont là ; après `kubectl delete pvc`, ils sont perdus (le volume est supprimé) |

### TP4 — Le pipeline

Commandes :

```
sudo podman run -d --name lots -p 8080:8080 docker.io/<votre-compte>/suivi-lots:1.1.0
sudo podman ps
git mv TP4/deploiement.yml .github/workflows/deploiement.yml
docker build -t test-fumee actions/test-fumee
docker run --rm --network host -e GITHUB_OUTPUT=/dev/stdout test-fumee http://localhost:8080/health
```

`TP4/deploiement.yml, déplacé vers .github/workflows/deploiement.yml`

```yaml
# TP4 : chaque push sur main construit l'image, la publie, la déploie et vérifie qu'elle répond.
name: deploiement
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  image:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: docker/login-action@v4
        with:
          username: ${{ secrets.DOCKERHUB_USERNAME }}
          password: ${{ secrets.DOCKERHUB_TOKEN }}
      - uses: docker/build-push-action@v7
        with:
          context: TP1
          file: TP1/Dockerfile
          push: true
          tags: ${{ secrets.DOCKERHUB_USERNAME }}/suivi-lots:${{ github.sha }}

  deploiement:
    needs: image
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      # Fourni : un cluster k3d neuf dans le runner, qui disparaît à la fin du job.
      - name: Créer le cluster
        run: |
          curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.9.0 bash
          k3d cluster create lots -p "8081:80@loadbalancer" --wait
          until curl -s -o /dev/null localhost:8081; do sleep 3; done   # Traefik répond
      # Fourni : les manifestes corrigés des TP2 et TP3.
      - name: Appliquer les manifestes
        run: |
          kubectl apply -f TP4/k8s/namespace.yaml
          kubectl apply -f TP4/k8s/
      - name: Déployer l'image du commit
        run: |
          kubectl set image deployment/suivi-lots suivi-lots=${{ secrets.DOCKERHUB_USERNAME }}/suivi-lots:${{ github.sha }} -n logistique
          kubectl rollout status deployment/suivi-lots -n logistique --timeout=180s
      - name: Test de fumée
        uses: ./actions/test-fumee
        with:
          url: http://172.17.0.1:8081/health   # adresse du runner vue depuis le conteneur de l'action
```

`actions/test-fumee/action.yml`

```yaml
name: test-fumee
description: Vérifie que l'application répond
inputs:
  url:
    description: adresse à tester
    required: true
outputs:
  statut:
    description: code HTTP reçu
runs:
  using: docker
  image: Dockerfile
  args:
    - ${{ inputs.url }}
```

`actions/test-fumee/Dockerfile`

```dockerfile
FROM alpine:3.25
RUN apk add --no-cache curl
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
```

`actions/test-fumee/entrypoint.sh`

```bash
#!/bin/sh
# Appelle l'URL reçue ; curl --fail échoue si la réponse n'est pas un succès (404, 500…).
statut=$(curl --silent --output /dev/null --write-out '%{http_code}' --fail "$1")
resultat=$?
echo "Code HTTP reçu : $statut"
echo "statut=$statut" >> "$GITHUB_OUTPUT"
exit $resultat
```

Valeurs attendues dans `rendu.md` :

| id | valeur attendue |
|---|---|
| TP4.2-g | un tag de 40 caractères hexadécimaux, le SHA du commit (`github.sha`), dans le dépôt `<compte>/suivi-lots` |
| TP4.3-c | `deployment "suivi-lots" successfully rolled out` |
| TP4.4-k | deux lignes : `Code HTTP reçu : 200` puis `statut=200` |
| TP4.5-a | `https://github.com/<compte>/<dépôt>/actions/runs/<numéro>`, exécution avec les deux jobs verts |
| TP4.6-a | `https://github.com/<compte>/<dépôt>/actions/runs/<numéro>`, exécution avec le job `deploiement` rouge |
| TP4.6-b | `Code HTTP reçu : 404` (dernière ligne de l'étape de l'action) |
| TP4.B1 | un second tag `1.2.0` sur Docker Hub, à côté du tag du commit |
| TP4.B2 | un message de l'élève, par exemple une ligne qui dit que le statut reçu n'est pas 200 ; l'étape reste rouge |

