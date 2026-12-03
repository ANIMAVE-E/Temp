# Kubernetes Workflow

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-workflow

Charvi was the only DevOps engineer at an edtech startup in Pune that ran mock tests for about 60,000 students. The web app lived on six EC2 instances. Every release was a bash script that opened an SSH session to each server, pulled a new Docker image, stopped the old container and started the new one. On a good day a release took 50 minutes. On a bad day it took longer, because nobody could tell which of the six servers had the new version.

The bad day came on a Sunday morning when results were being published. The script failed halfway, so two servers ran the new code and four ran the old code. The new code expected a database column that did not exist yet, and about 18,000 students saw an error page for 35 minutes while Charvi rolled back by hand, one server at a time. On Monday the CTO approved a move to Amazon EKS. Charvi soon learned that a cluster alone fixes nothing. What fixes it is a clear, repeatable Kubernetes workflow, and that is what this topic teaches.

![Map of this topic. A black header node reads Kubernetes Workflow and points to six parts. Build and push, where code becomes an image, in yellow. Roll out and back, change, watch and undo, in yellow. Write the manifest, desired state in YAML. Charvi's release day, from 50 minutes to 6. Apply and verify, what happens inside. And interview questions, what they really ask, in grey.](../images/kubernetes-kubernetes-workflow/1796028136743-301057555.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Kubernetes Workflow Is

> 💡 **In one line**
> 
> The Kubernetes workflow is the loop every team repeats: package the app as a container image, describe the desired state in a YAML manifest, send it to the cluster with kubectl apply, verify that the cluster made it real, and change the manifest again for the next release.

In the old world, you told each server what to do, step by step. In Kubernetes, you tell the cluster what you want, and controllers inside the cluster keep working until reality matches. This is called the **declarative** model, and the whole workflow is built around it.

The loop has five steps, and the rest of this lesson walks through each one with the real commands:

1. **Build and push** a container image to a registry.
2. **Write a manifest** that describes Deployments, Services and settings.
3. **Apply** the manifest with `kubectl apply`.
4. **Verify** with `kubectl get`, `rollout status`, `describe` and `logs`.
5. **Change and repeat**, with a rollback ready if something breaks.

---

## 2. Step One: Build and Push an Image

A Pod can only run a container image. It never runs source code directly. So the workflow starts with a Dockerfile, the same one you would write for plain Docker. Here is the one Charvi wrote for the Node.js web app.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER node
EXPOSE 3000
CMD ["node", "server.js"]
```

*A small Node.js image: dependencies first so Docker can cache them, then the code, and the app runs as the non root `node` user.*

```bash
docker build -t ghcr.io/learnkart/web:1.4.2 .
docker push ghcr.io/learnkart/web:1.4.2
```

*Build the image with a real version tag, then push it to a registry the cluster can reach.*

Two details matter here. First, the tag is a version number, `1.4.2`, never `latest`. A fixed tag tells you exactly what is running and makes rollbacks meaningful. Second, the registry must be reachable from the cluster nodes. On EKS that usually means Amazon ECR with node IAM permissions, or a private registry plus an `imagePullSecret`. If the nodes cannot pull the image, nothing else in the workflow works.

---

## 3. Step Two: Describe the Desired State

Next you write a manifest. It does not start anything. It describes what should exist: three copies of the web app, how to check that each copy is healthy, how much CPU and memory each one needs, and a stable network name in front of them.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: ghcr.io/learnkart/web:1.4.2
          ports:
            - containerPort: 3000
          readinessProbe:
            httpGet:
              path: /healthz
              port: 3000
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
---
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 3000
```

*web.yaml: a Deployment with three replicas and a Service that sends port 80 traffic to port 3000 on matching Pods.*

- **replicas: 3:** the cluster keeps three Pods running. If one dies, a new one replaces it.
- **selector and labels:** the Deployment and the Service both find Pods through the label `app: web`.
- **strategy:** `maxSurge: 1` allows one extra Pod during an update, and `maxUnavailable: 0` means capacity never drops below three.
- **readinessProbe:** a Pod gets traffic only after `/healthz` answers. This is what makes safe rollouts possible.
- **resources:** requests help the scheduler place the Pod, and the memory limit stops one Pod from eating the whole node.

This file goes into Git next to the application code. From now on, the file is the truth about what should run, and every change goes through it.

|  | Imperative style | Declarative style |
|---|---|---|
| What you type | kubectl run, kubectl scale, kubectl edit | kubectl apply -f web.yaml |
| Where the truth lives | Only in the live cluster | In a YAML file in Git |
| Repeatable on a new cluster | No, you must remember every command | Yes, apply the same files |
| Review before change | Hard | Pull request plus kubectl diff |
| Good for | Quick experiments and debugging | Every real environment |

---

## 4. Step Three: Apply, and What Happens Inside

Before applying for real, it is worth checking what will change. `kubectl diff` compares your file with the live objects, and a server side dry run asks the API server to validate it without saving anything.

```bash
kubectl diff -f web.yaml
kubectl apply -f web.yaml --dry-run=server
kubectl apply -f web.yaml
```

*Preview, validate on the server, then apply for real.*

On a fresh namespace the final apply prints one line per object. Run it again with no changes and Kubernetes reports them as unchanged, because apply works for both create and update.

```plaintext
deployment.apps/web created
service/web created
```

That one command sets off a chain of components, each doing one small job.

![How kubectl apply becomes running containers, in two rows. First row: kubectl apply sends web.yaml. The API server, in yellow, checks authentication and the schema. etcd stores the state. Second row: controllers, in yellow, create the ReplicaSet and Pods. The scheduler picks a node. The kubelet, in black, starts the containers.](../images/kubernetes-kubernetes-workflow/1796028137490-471048965.png)

*kubectl only talks to the API server. Every other component watches the API server and does its part.*

- **API server:** authenticates you, checks RBAC permissions, validates the YAML and saves the object.
- **etcd:** the key value store where the desired state is kept.
- **Controllers:** the Deployment controller creates a ReplicaSet, and the ReplicaSet controller creates three Pod objects.
- **Scheduler:** assigns each new Pod to a node that has enough CPU and memory for its requests.
- **kubelet:** the agent on that node pulls the image through the container runtime and starts the container.

> **Note**
> 
> None of these components call each other in a fixed script. Each one watches the API server for objects it cares about and reacts. That is why Kubernetes can heal itself: if a node dies, the controllers notice missing Pods and the loop runs again.

---

## 5. Step Four: Verify That It Worked

A successful apply only means the API server accepted your file. It does not mean the app is running. Verification is its own step. These outputs are from a three node kind cluster on a laptop; your Pod names and ages will differ.

```bash
kubectl rollout status deployment/web
kubectl get deployment web
kubectl get pods -l app=web -o wide
```

```plaintext
Waiting for deployment "web" rollout to finish: 2 of 3 updated replicas are available...
deployment "web" successfully rolled out

NAME   READY   UP-TO-DATE   AVAILABLE   AGE
web    3/3     3            3           48s

NAME                   READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
web-6d9f7c8b5d-2xkqp   1/1     Running   0          48s   10.244.1.4   lab-worker     <none>           <none>
web-6d9f7c8b5d-8hv7m   1/1     Running   0          48s   10.244.2.3   lab-worker2    <none>           <none>
web-6d9f7c8b5d-tq5zn   1/1     Running   0          48s   10.244.1.5   lab-worker     <none>           <none>
```

When something is wrong, two more commands answer most questions. `kubectl describe` shows the events: scheduling, image pulls, probe failures. `kubectl logs` shows what the app itself printed.

```bash
kubectl describe pod web-6d9f7c8b5d-2xkqp
kubectl logs deployment/web --tail=20
kubectl get events --sort-by=.lastTimestamp | tail -5
```

| Command | Question it answers |
|---|---|
| kubectl rollout status deployment/web | Did the release finish, or is it stuck? |
| kubectl get pods -l app=web | Are all Pods Running and Ready? |
| kubectl describe pod NAME | Why is this Pod Pending, crashing or not ready? |
| kubectl logs deployment/web | What did the application print? |
| kubectl get events | What has the cluster done recently? |

---

## 6. Step Five: Change, Roll Out and Roll Back

A new release is the same loop again. Build and push `web:1.4.3`, change the image line in `web.yaml`, commit, and apply. Kubernetes sees that the Pod template changed and starts a rolling update.

![Rolling update flow from top to bottom. A black node says new image tag applied, web 1.4.3 in the manifest. A new ReplicaSet is created while the old one still serves traffic. One new Pod starts, because maxSurge is 1 and maxUnavailable is 0. A yellow readiness probe check asks whether the new Pod is ready. If yes, one old Pod stops and the process repeats until all Pods are new. If no, in grey, the rollout stalls, old Pods keep serving, and you undo.](../images/kubernetes-kubernetes-workflow/1796028138484-424611490.png)

*A readiness probe plus maxUnavailable 0 means a bad image never takes capacity away from users.*

Every change to the Pod template creates a new revision. You can see the history and jump back with one command.

```bash
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl rollout undo deployment/web --to-revision=2
```

```plaintext
deployment.apps/web
REVISION  CHANGE-CAUSE
2         release 1.4.2
3         release 1.4.3

deployment.apps/web rolled back
```

*The CHANGE-CAUSE column is filled from the `kubernetes.io/change-cause` annotation. Without it you see .*

A Deployment keeps the last 10 old ReplicaSets by default, set by `revisionHistoryLimit`. A rollback is itself a rolling update, so users do not see a gap. One catch: after `rollout undo`, the cluster no longer matches the YAML in Git. Revert the commit too, or the next apply brings the bad version back.

> 💡 **Why this beats SSH scripts**
> 
> With SSH scripts, the script is the process, and if it dies halfway the servers are left in a mixed state. In Kubernetes, the desired state is stored in the cluster and controllers keep driving towards it. A half finished rollout simply pauses with healthy old Pods still serving.

---

## 7. Charvi's Release Day, Replayed Properly

Three weeks later, results day came again. This time Charvi's GitHub Actions job ran a short release script on a Linux runner with access to the EKS cluster.

```bash
#!/usr/bin/env bash
set -euo pipefail

VERSION="$1"
IMAGE="ghcr.io/learnkart/web:${VERSION}"

docker build -t "$IMAGE" .
docker push "$IMAGE"

sed -i "s|image: ghcr.io/learnkart/web:.*|image: ${IMAGE}|" k8s/web.yaml
kubectl apply -f k8s/web.yaml
kubectl annotate deployment/web kubernetes.io/change-cause="release ${VERSION}" --overwrite

if ! kubectl rollout status deployment/web --timeout=180s; then
  echo "Rollout of ${VERSION} failed, rolling back"
  kubectl rollout undo deployment/web
  kubectl rollout status deployment/web --timeout=180s
  exit 1
fi

echo "Release ${VERSION} is live"
```

*release.sh: build, push, update the manifest, apply, and roll back automatically if the rollout does not finish in 3 minutes.*

1. A developer merges a pull request, and the pipeline calls `release.sh 1.4.3`.
2. The image is built and pushed, and the manifest gets the new tag.
3. `kubectl apply` starts a rolling update with one extra Pod at a time.
4. The new Pods fail their readiness probe because a migration had not run.
5. `rollout status` times out, the script runs `rollout undo`, and the old Pods never stopped serving.
6. Charvi runs the migration and reruns the same release. It completes in 6 minutes.

No student saw an error page. The same bug that caused 35 minutes of downtime the year before now caused zero, because the workflow itself refused to send traffic to unhealthy Pods.

---

## 8. Common Myths

**✅ Pros**

- Reality: kubectl apply only stores desired state; controllers do the actual work afterwards.
- Reality: a successful apply can still end in CrashLoopBackOff, so always verify.
- Reality: a rollback is a rolling update too, so it causes no downtime when probes are set.
- Reality: imperative commands are fine for experiments, but real environments live in YAML in Git.

**❌ Cons**

- Myth: kubectl apply starts the containers itself.
- Myth: if apply prints created, the release worked.
- Myth: rolling back in Kubernetes means downtime.
- Myth: experienced engineers fix production with kubectl edit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag | You cannot tell which code runs, and undo may pull the same broken image | Tag every image with a version or Git SHA |
| No readiness probe | Traffic reaches Pods before the app is ready, so users see errors | Add a readinessProbe on a real health endpoint |
| Editing live objects with kubectl edit | The next apply from Git silently undoes the fix | Change the YAML, commit, then apply |
| Stopping at apply | A crashing release goes unnoticed for hours | Run kubectl rollout status in every pipeline |
| Forgetting the registry pull access | Pods sit in ImagePullBackOff | Give nodes pull rights or add an imagePullSecret |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Walk me through deploying an app to Kubernetes. | Image with a version tag, manifest in Git, kubectl apply, rollout status, describe and logs |
| What happens after kubectl apply? | API server validates and stores in etcd, controllers create ReplicaSet and Pods, scheduler, kubelet |
| Declarative vs imperative? | Desired state in files versus step by step commands; drift and repeatability |
| How do you roll back a bad release? | rollout undo, revision history, then fix Git so the next apply stays correct |
| How do you deploy with zero downtime? | Readiness probes, maxUnavailable 0, maxSurge, enough replicas |

#### A weak answer and a strong one

> I write a YAML file and run kubectl apply, and Kubernetes deploys it.

> I build an image tagged with the Git SHA and push it to ECR. The Deployment manifest lives in Git, so a pull request changes the tag and the pipeline runs kubectl apply. The API server stores the desired state in etcd, the Deployment controller creates a new ReplicaSet, and the rolling update replaces Pods only after readiness probes pass. The pipeline waits on kubectl rollout status and runs rollout undo if it times out. That pattern once turned a bad release into zero downtime for us.

The strong answer covers the whole loop and the inside of the cluster, and shows a safety net the candidate has used.

---

## 11. Try This Today

Run the full workflow on your own laptop in about 30 minutes, for free.

- **Create a cluster:** install Docker and kind, then run `kind create cluster --name lab`.
- **Deploy:** save the web.yaml from this lesson, change the image to `nginx:1.27`, the container port and targetPort to 80, and the probe path to `/`. Then run `kubectl apply -f web.yaml` and `kubectl rollout status deployment/web`.
- **Release:** change the image to `nginx:1.28`, apply again and watch with `kubectl get pods -w`.
- **Break it:** set the image to `nginx:does-not-exist`, apply, and see the rollout stall with ImagePullBackOff while old Pods keep running.
- **Recover:** run `kubectl rollout undo deployment/web` and check `kubectl rollout history deployment/web`.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- The Kubernetes workflow is a loop: build and push an image, write a manifest, apply, verify, change and repeat.
- Manifests describe desired state, and controllers inside the cluster keep working until reality matches.
- kubectl apply only talks to the API server; etcd, controllers, the scheduler and the kubelet do the rest.
- Always verify with rollout status, get, describe and logs, because a successful apply is not a successful release.
- Version tags, readiness probes and rollout undo turn bad releases into non events.
- Next up is **Kubernetes vs Docker**, which clears up how the two tools relate and why the question is less of a contest than it sounds.
