# Kubernetes practice (local kind cluster)

Runs 3 nginx Pods behind a Service. Practice only, not production.

## Run it
    kind create cluster --name lab
    kubectl apply -f k8s/

## Problems I broke and fixed
- Bad image tag: The new Pod showed ImagePullBackOff because the tag nginx:doesnotexist wasn't found. The 3 old Pods kept running. I fixed it with kubectl rollout undo.
- Wrong Service selector: The Pods showed Running, but the connection was refused. The cause was the Service selecting app=wrong while the Pods were labelled app=web, so Endpoints was empty. I fixed it with kubectl set selector service web app=web.

## Self-healing
I deleted one Pod, and Kubernetes automatically created a new one, because the Deployment asks for 3 copies.

![Deleted Pod replaced](screenshots/k8s-self-healing.png)

## Bad image tag
![Bad rollout](screenshots/k8s-bad-rollout.png)
![Rolled back](screenshots/k8s-rollback.png)

## Wrong Service selector
![Empty Endpoints](screenshots/k8s-service-broken.png)
![Endpoints restored](screenshots/k8s-service-fixed.png)
