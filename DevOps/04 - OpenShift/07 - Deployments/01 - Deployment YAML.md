# Deployment YAML

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-yaml

Tejas worked on the platform team of a health insurance company in Pune. The claims team wanted its new Spring Boot service, policy-api, on the company OpenShift cluster by Thursday, and Tejas was handed the job of writing the Deployment. It looked easy. Tejas copied a 30 line YAML file from a blog post, changed the image name and ran `oc apply`.

The first attempt was rejected outright with an error about the selector. The second attempt was accepted, but all 3 pods went into `CrashLoopBackOff` within a minute. The blog had been written for plain Kubernetes, where the container ran as root and listened on port 80. Two hours and 14 failed pods later, the release slipped to Friday. Tejas realised the problem was not OpenShift. It was not knowing what each line of a Deployment YAML actually does.

![Map of this topic. A black header node reads Deployment YAML and points to six parts. Four top level fields: apiVersion, kind, metadata and spec. OpenShift security: random UID and the restricted SCC. The pod template: labels, containers and probes. Apply and verify: dry run and rollout status. Selector rules: labels must match. Interview questions: what they really ask.](../images/openshift-deployment-yaml/1796026409933-926840007.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment YAML Actually Is

> 💡 **In one line**
> 
> A Deployment YAML is a declarative file that tells OpenShift which container image to run, how many copies to keep alive, and how each pod should look, and the Deployment controller then works nonstop to make the cluster match that file.

You do not tell OpenShift to start three containers. You describe the end state, three healthy replicas of policy-api 1.4.2, and the cluster keeps it that way. If a node dies and takes a pod with it, the controller notices the count dropped to 2 and creates a replacement. If you change the image tag in the file and apply it again, the controller rolls out the new version.

On OpenShift 4.x the recommended object is the standard Kubernetes `Deployment` from the `apps/v1` API group. The older OpenShift specific `DeploymentConfig` was deprecated in OpenShift 4.14, so every new workload you write should use a Deployment.

> A Deployment YAML is a promise about the future, not a command for right now.

---

## 2. The Anatomy: Four Top Level Fields

Every Kubernetes and OpenShift object has the same four top level fields. Once you can read these, every other manifest becomes easier.

| Field | What it holds | Value for a Deployment |
|---|---|---|
| apiVersion | API group and version of the object | apps/v1 |
| kind | Type of object | Deployment |
| metadata | Name, namespace, labels, annotations | name: policy-api, namespace: claims-prod |
| spec | Desired state you want | replicas, selector, template, strategy |
| status | Current state, written by the cluster | Never write this yourself |

Inside `spec` sit three fields that do the real work. `replicas` is how many pods you want. `selector` tells the Deployment which pods belong to it, by label. `template` is the blueprint for each pod: its labels and its containers. The Deployment does not manage pods directly. It creates a **ReplicaSet** for each version of the template, and the ReplicaSet keeps the right number of pods running.

![Ownership chain from top to bottom. A black Deployment node with replicas 3 and selector app equals policy-api points to a yellow ReplicaSet node, one per template version. The ReplicaSet points to three white pod nodes, Pod 1, Pod 2 and Pod 3, each carrying the label app equals policy-api.](../images/openshift-deployment-yaml/1796026410626-636662916.png)

*The Deployment owns ReplicaSets, and ReplicaSets own pods. Labels tie them together.*

> **Note**
> 
> The label in `spec.selector.matchLabels` must also appear in `spec.template.metadata.labels`. If they do not match, the API server rejects the Deployment before anything is created. This was Tejas's first error.

---

## 3. A Production Ready Deployment, Line by Line

Here is the file Tejas ended up with. It is longer than the blog version because every extra line prevents a real problem in production.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: policy-api
  namespace: claims-prod
  labels:
    app: policy-api
    app.kubernetes.io/part-of: claims
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: policy-api
  template:
    metadata:
      labels:
        app: policy-api
    spec:
      containers:
        - name: policy-api
          image: quay.io/acme-insure/policy-api:1.4.2
          ports:
            - containerPort: 8080
              protocol: TCP
          env:
            - name: SPRING_PROFILES_ACTIVE
              value: prod
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: policy-db
                  key: password
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 10
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop:
                - ALL
            seccompProfile:
              type: RuntimeDefault
```

*deployment.yaml for policy-api in the claims-prod project.*

- **metadata.labels:** labels on the Deployment itself, useful for `oc get deploy -l app.kubernetes.io/part-of=claims` and for the Topology view in the web console.
- **replicas: 3:** three pods, so one can die or be rescheduled without an outage.
- **revisionHistoryLimit: 5:** keeps 5 old ReplicaSets for rollback instead of the default 10, which keeps the project tidy.
- **selector.matchLabels:** the Deployment adopts pods with `app: policy-api`. This field cannot be changed after creation.
- **image:** always a fixed tag like `1.4.2` or a digest, never `latest`, so you know exactly what runs.
- **containerPort: 8080:** informational, but Services and the console use it. Ports above 1024 matter on OpenShift, as the next section explains.
- **env and secretKeyRef:** plain settings inline, passwords pulled from a Secret named `policy-db` so they never sit in Git.
- **resources:** requests reserve 250 millicores and 512 MiB so the scheduler places the pod sensibly. The 1 GiB memory limit stops a leak from hurting neighbours.
- **readinessProbe:** traffic is sent only after `/actuator/health/readiness` returns 200.
- **livenessProbe:** restarts the container if it hangs. The 30 second delay gives Spring Boot time to start.
- **securityContext:** matches what the OpenShift `restricted-v2` SCC expects, so the pod is admitted without warnings.

---

## 4. The OpenShift Twist: Random UIDs and the Restricted SCC

This is where the blog YAML broke. By default OpenShift admits normal pods under the `restricted-v2` Security Context Constraint. It runs every container with a random, high user ID taken from the project's range, something like 1000680000, and never as root. It also drops Linux capabilities and blocks privilege escalation.

The blog used the stock `nginx` image, which expects root to write to `/var/cache/nginx` and to bind port 80. Under a random UID, the logs looked like this:

```bash
oc logs deploy/policy-web
```

*Read logs from one pod of the Deployment.*

```plaintext
/docker-entrypoint.sh: Configuration complete; ready for start up
2026/11/24 10:42:17 [emerg] 1#1: mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

Two fixes work together. Use images built to run as any non root user, such as Red Hat UBI images or `nginxinc/nginx-unprivileged`, which listen on 8080. Then declare the security settings in the YAML so the pod security admission check is happy. If you leave them out, OpenShift 4.11 and later print a warning like this on apply, because the project is labelled for the restricted pod security profile:

```plaintext
Warning: would violate PodSecurity "restricted:v1.24": allowPrivilegeEscalation != false (container "policy-api" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "policy-api" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "policy-api" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "policy-api" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")
deployment.apps/policy-api created
```

> 💡 **Do not hardcode a UID**
> 
> On OpenShift, leave `runAsUser` out of the YAML. The SCC assigns a UID from the project range. If you hardcode 1000 or 0, the restricted SCC rejects the pod. Write images that work as any user and let the platform choose.

---

## 5. From YAML to Running Pods

When you apply the file, several parts of the cluster act in order. Knowing the order tells you where to look when something fails.

![Flow in two rows. Top row from left to right: oc apply minus f sends the YAML, then the API server runs schema and selector checks, then admission applies the SCC and pod security checks, shown in yellow. Bottom row: the Deployment controller creates a ReplicaSet, then the scheduler and kubelet place and start pods, shown in yellow, then a black final node, rolled out with 3 of 3 pods ready.](../images/openshift-deployment-yaml/1796026411251-397505064.png)

*Errors in the top row show up on apply. Errors in the bottom row show up in pod status and events.*

#### Generate a starting file instead of copying a blog

```bash
oc create deployment policy-api --image=quay.io/acme-insure/policy-api:1.4.2 --port=8080 --replicas=3 --dry-run=client -o yaml > deployment.yaml
oc explain deployment.spec.template.spec.containers.readinessProbe
```

*`--dry-run=client -o yaml` prints a valid skeleton. `oc explain` documents any field straight from the cluster.*

#### Let the server check it before anything changes

```bash
oc apply -f deployment.yaml --dry-run=server
oc diff -f deployment.yaml
oc apply -f deployment.yaml
oc rollout status deployment/policy-api --timeout=120s
```

*A server dry run runs the real validation and admission. `oc diff` shows what will change on a live object.*

On an OpenShift 4.16 cluster the output looks like this; your pod names will differ.

```plaintext
deployment.apps/policy-api created (server dry run)
deployment.apps/policy-api created
Waiting for deployment "policy-api" rollout to finish: 0 of 3 updated replicas are available...
Waiting for deployment "policy-api" rollout to finish: 1 of 3 updated replicas are available...
Waiting for deployment "policy-api" rollout to finish: 2 of 3 updated replicas are available...
deployment "policy-api" successfully rolled out
```

```bash
oc get deployment,replicaset,pods -l app=policy-api
```

```plaintext
NAME                         READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/policy-api   3/3     3            3           74s

NAME                                    DESIRED   CURRENT   READY   AGE
replicaset.apps/policy-api-6c9d8f7b54   3         3         3       74s

NAME                              READY   STATUS    RESTARTS   AGE
pod/policy-api-6c9d8f7b54-4hk2m   1/1     Running   0          74s
pod/policy-api-6c9d8f7b54-9xqtr   1/1     Running   0          74s
pod/policy-api-6c9d8f7b54-tw7pn   1/1     Running   0          74s
```

Notice the naming. The ReplicaSet name is the Deployment name plus a hash of the pod template. Each pod adds its own random suffix. Change anything in the template and a new hash, and a new ReplicaSet, appears.

---

## 6. Deployment vs DeploymentConfig

Older OpenShift projects and tutorials still show `DeploymentConfig`. You need to recognise it, but not write new ones.

|  | Deployment (apps/v1) | DeploymentConfig (apps.openshift.io/v1) |
|---|---|---|
| Status in OpenShift 4.14 and later | Recommended | Deprecated, kept for existing apps |
| Controller | Kubernetes controller manager | A deployer pod per rollout |
| Portability | Works on any Kubernetes cluster | OpenShift only |
| Image stream triggers | Through the image.openshift.io/triggers annotation | Built in triggers field |
| Lifecycle hooks | Not built in; use init containers or Jobs | Pre, mid and post hooks |
| Rollout behaviour if paused or failed | Keeps trying, reports Progressing condition | Rolls back automatically on failure |

If you want a Deployment to redeploy when an image stream tag changes, add the trigger annotation. The image field then holds the image stream tag name, and OpenShift fills in the real pullspec.

```yaml
metadata:
  name: policy-api
  annotations:
    image.openshift.io/triggers: '[{"from":{"kind":"ImageStreamTag","name":"policy-api:prod"},"fieldPath":"spec.template.spec.containers[?(@.name==\"policy-api\")].image"}]'
```

*The annotation tells OpenShift which container image to update when the policy-api:prod tag moves.*

---

## 7. Tejas's Fix, Step by Step

Here is the same release done properly the following week for a second service. It went live in under 20 minutes.

1. **Generate:** `oc create deployment ... --dry-run=client -o yaml` to get a skeleton with matching selector and template labels.
2. **Pick the right image:** a UBI based build that runs as any user and listens on 8080.
3. **Add the essentials:** resources, readiness and liveness probes, the Secret reference and the securityContext block.
4. **Validate:** `oc apply --dry-run=server` shows no PodSecurity warning.
5. **Apply and watch:** `oc rollout status` reaches 3 of 3 available.
6. **Commit:** the YAML goes into the team's Git repository, so the next change is a reviewed pull request.

The two hours of crash loops came down to two missing ideas: labels must match, and OpenShift will not run your container as root. With both in the file from the start, the claims team got its release with zero restarts.

---

## 8. Common Myths

**✅ Pros**

- Reality: every field has a reason, and `oc explain` documents each one on your own cluster.
- Reality: a plain Deployment YAML is portable, but OpenShift enforces stricter security defaults.
- Reality: the selector is fixed after creation; changing it means deleting and recreating the Deployment.
- Reality: Deployment is the recommended object; DeploymentConfig is deprecated.

**❌ Cons**

- Myth: Deployment YAML is boilerplate you copy and never read.
- Myth: any Kubernetes YAML from the internet runs unchanged on OpenShift.
- Myth: you can edit the selector later like any other field.
- Myth: OpenShift needs DeploymentConfig for real workloads.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Selector and template labels differ | API server rejects the Deployment | Copy the same label into both places |
| Using the latest tag | Nobody knows which build is running | Pin a version tag or an image digest |
| Hardcoding runAsUser: 0 or 1000 | restricted-v2 SCC refuses the pod | Leave runAsUser out and run as any UID |
| Root images on port 80 | Permission denied and CrashLoopBackOff | Use non root images listening on 8080 |
| No readiness probe | Traffic hits pods that are still starting | Add a readiness probe on a health endpoint |
| Passwords in env values | Secrets leak into Git and the console | Use secretKeyRef to a Secret |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the main parts of a Deployment YAML? | apiVersion, kind, metadata, spec with replicas, selector and template |
| How does a Deployment relate to pods? | Deployment owns ReplicaSets, each ReplicaSet owns pods, linked by labels |
| Why might a Kubernetes YAML fail on OpenShift? | Random UID under restricted-v2 SCC, root images, low ports |
| Deployment or DeploymentConfig? | Deployment; DeploymentConfig deprecated in 4.14, triggers via annotation |
| How do you validate before applying? | oc apply --dry-run=server, oc diff, oc explain |

#### A weak answer and a strong one

> A Deployment YAML has the image and replicas, and you run oc apply to start the pods.

> It has apiVersion apps/v1, kind Deployment, metadata and a spec with replicas, a selector and a pod template whose labels must match the selector. The Deployment creates a ReplicaSet per template version. On OpenShift I also set allowPrivilegeEscalation false, drop all capabilities and runAsNonRoot, and I never hardcode a UID because restricted-v2 assigns one. I check every change with a server dry run and oc diff before applying.

The strong answer explains the ownership chain, names the OpenShift specific security behaviour and shows a safe working habit.

---

## 11. Try This Today

Practise on the free Developer Sandbox for Red Hat OpenShift, or on OpenShift Local on your laptop. It takes about 30 minutes.

- **Generate:** `oc create deployment hello --image=quay.io/openshift/origin-hello-openshift --port=8080 --replicas=2 --dry-run=client -o yaml > hello.yaml`.
- **Break it on purpose:** change the template label so it no longer matches the selector and run `oc apply -f hello.yaml --dry-run=server`. Read the error.
- **Fix and harden:** restore the label, add a securityContext block and resource requests, then apply.
- **Watch:** run `oc rollout status deployment/hello` and `oc get rs,pods -l app=hello`, and match each pod name to its ReplicaSet.

---

## 12. Key Takeaways

- A Deployment YAML declares the desired state, and the controller keeps the cluster matching it.
- spec holds replicas, a selector and a pod template; the selector labels must appear in the template.
- Deployments own ReplicaSets and ReplicaSets own pods, one ReplicaSet per template version.
- OpenShift runs containers with a random non root UID, so use non root images, ports above 1024 and a restricted friendly securityContext.
- Use Deployment, not the deprecated DeploymentConfig, and validate with a server dry run and oc diff.
- Next up is **Deployment strategies**, which explains how OpenShift replaces old pods with new ones and how to choose between rolling, recreate, blue green and canary releases.
