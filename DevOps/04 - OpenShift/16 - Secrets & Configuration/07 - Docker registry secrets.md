# Docker registry secrets

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-docker-registry-secrets

Kartik worked on the platform team of a logistics startup in Gurugram. Its delivery partner app had about 6,000 riders online on a normal evening, and every order went through an orders API running on OpenShift. After a security review, the team moved all container images from public Docker Hub repositories to a private organisation on Quay.io. The move happened on a Thursday afternoon, and the release was planned for 7 PM.

At 7:04 PM the rollout started and stopped almost at once. Forty two pods across three projects sat in `ImagePullBackOff`. The old pods were still serving, but autoscaling could not add new ones, and the evening rush was building. The event log said one word that mattered: *unauthorized*. The registry was private now, and nobody had told OpenShift how to log in. It took 35 minutes of copying personal Quay passwords into secrets before the release went through. The next morning Kartik sat down to do it properly.

![Map of this topic. A black header node reads Docker registry secrets and points to six parts. What a pull secret is, with .dockerconfigjson inside. Creating one with oc, docker-registry type and robot accounts. Linking to accounts with oc secrets link. Builds and pushing, pushSecret and pullSecret. Global pull secret, Kartik's release night. And interview questions, what they really ask.](../images/openshift-docker-registry-secrets/1796024122016-123503772.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Docker Registry Secret Is

> 💡 **In one line**
> 
> A Docker registry secret is a Secret of type `kubernetes.io/dockerconfigjson` that stores login details for one or more container registries in the same format as a Docker or Podman auth file, so nodes can pull and builds can push private images without anyone typing a password.

The name says Docker, but nothing about it is tied to Docker. OpenShift nodes run CRI-O, and builds run with Buildah. Both read the same JSON structure: a map called `auths` with one entry per registry host. People also call these **pull secrets** or **image pull secrets**.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: quay-pull
  namespace: orders
type: kubernetes.io/dockerconfigjson
data:
  .dockerconfigjson: eyJhdXRocyI6eyJxdWF5LmlvIjp7InVzZXJuYW1lIjoi...
```

*One key named `.dockerconfigjson`, with the leading dot. The value is base64 encoded JSON, shortened here.*

You may also see the older type `kubernetes.io/dockercfg` with a key called `.dockercfg`. It holds the same information in the legacy format without the outer `auths` wrapper. OpenShift still generates some of these for service accounts, but anything you create yourself should use the dockerconfigjson type.

---

## 2. Creating One With oc

The first decision is *whose* credentials go in the secret. Kartik's night went wrong partly because personal passwords ended up in a cluster. Registries offer machine accounts for this: Quay has **robot accounts** (named like `acme+ocp_puller`), Docker Hub has access tokens, and cloud registries such as Amazon ECR, Azure Container Registry and Google Artifact Registry have their own token or service account options.

```bash
oc create secret docker-registry quay-pull \
  --docker-server=quay.io \
  --docker-username='acme+ocp_puller' \
  --docker-password="${QUAY_ROBOT_TOKEN}" \
  -n orders
```

*`--docker-server` must match the host in the image name exactly. The token comes from an environment variable, so it never lands in shell history.*

```plaintext
secret/quay-pull created
```

If you already logged in with `podman login quay.io`, you can turn that auth file into a secret instead. On Linux, Podman keeps it at `${XDG_RUNTIME_DIR}/containers/auth.json`.

```bash
oc create secret generic quay-pull \
  --from-file=.dockerconfigjson="${XDG_RUNTIME_DIR}/containers/auth.json" \
  --type=kubernetes.io/dockerconfigjson -n orders
```

To check what is actually inside a secret, decode it. Do this only on your own terminal, because the output contains the token.

```bash
oc get secret quay-pull -n orders \
  -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d | jq '.auths | keys'
```

```plaintext
[
  "quay.io"
]
```

*Listing only the registry keys is a safe way to confirm the host name without printing the password.*

> **Note**
> 
> A secret for quay.io does nothing for images from registry.redhat.io or docker.io. One secret can hold several registries in its auths map, or you can create one secret per registry.

---

## 3. How a Node Uses the Secret

A secret sitting in a project does nothing on its own. It has to reach the pod spec, and from there the node.

![Image pull flow from top to bottom. A pod is created by the Deployment. Admission adds pull secrets from the service account, highlighted in yellow. CRI-O on the node sends the credentials. The registry, quay.io with a robot account, checks them, highlighted in yellow. The black final node says the image is pulled and the container starts.](../images/openshift-docker-registry-secrets/1796024122731-254579095.png)

*If any step is missing, the pod ends up in ErrImagePull and then ImagePullBackOff.*

There are two ways to get the secret into the pod spec:

- **Directly in the pod template:** list it under `spec.template.spec.imagePullSecrets` in the Deployment. Clear and visible in Git.
- **Through the service account:** attach it to the service account the pod runs as. The service account admission plugin copies the account's pull secrets into each new pod that does not set its own `imagePullSecrets`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  replicas: 6
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      imagePullSecrets:
        - name: quay-pull
      containers:
        - name: orders-api
          image: quay.io/acme/orders-api:3.2.0
          ports:
            - containerPort: 8080
```

*The direct way. The secret must be in the same project as the pod.*

---

## 4. Linking Secrets to Service Accounts

Most teams prefer the service account route, so every Deployment in a project gets the secret without editing each one. `oc secrets link` does this.

```bash
oc secrets link default quay-pull --for=pull -n orders
oc get sa default -n orders -o jsonpath='{.imagePullSecrets[*].name}'
```

*`--for=pull` adds the secret to the account's imagePullSecrets. Without it, the default is `mount`, which is for secrets a build or pod mounts, not for pulls.*

```plaintext
default-dockercfg-x7k2p quay-pull
```

*Output from an OpenShift 4.18 project. The random suffix on the generated secret will differ.*

The `default-dockercfg-x7k2p` secret was created by OpenShift itself. When the integrated image registry is enabled, every service account gets one, so pods can pull images from the internal registry in their own project with no setup at all.

Pulling from the internal registry in *another* project is a permission question, not a secret question. Grant the role instead:

```bash
oc policy add-role-to-user system:image-puller \
  system:serviceaccount:orders:default -n shared-images
```

> 💡 **The trap most people hit once**
> 
> Linking a secret to a service account only affects pods created after the link. Pods already stuck in ImagePullBackOff keep their old spec forever. Run `oc rollout restart deployment/orders-api` so new pods are created and pick up the secret.

---

## 5. Builds: Pulling Base Images and Pushing Results

Builds have two separate credential needs. A Docker strategy build may pull a private base image named in the Dockerfile `FROM` line, and almost every build pushes its output somewhere. OpenShift keeps these apart on the BuildConfig.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: orders-api
  namespace: orders
spec:
  source:
    git:
      uri: https://github.com/acme/orders-api.git
      ref: main
  strategy:
    dockerStrategy:
      pullSecret:
        name: quay-pull
  output:
    to:
      kind: DockerImage
      name: quay.io/acme/orders-api:latest
    pushSecret:
      name: quay-push
```

*`pullSecret` is for the base image. `pushSecret` is for the output image, and it uses a robot account with write access.*

The same two fields can be set from the command line:

```bash
oc set build-secret --pull bc/orders-api quay-pull -n orders
oc set build-secret --push bc/orders-api quay-push -n orders
```

Keep pull and push credentials separate. A pull only robot account in every project is low risk. A push account can overwrite production images, so it belongs only where builds run.

---

## 6. The Cluster Wide Pull Secret

Every OpenShift cluster has one special pull secret: `pull-secret` in the `openshift-config` namespace. It was set at install time and holds the credentials for registry.redhat.io, quay.io and the other Red Hat registries the platform pulls from. Its contents are written to every node, so CRI-O can use them for any pod on the cluster.

Cluster admins can add a registry to it. This is the documented flow: export, add a login, write it back.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get secret/pull-secret -n openshift-config \
  --template='{{index .data ".dockerconfigjson" | base64decode}}' > pull-secret.json
oc registry login --registry="quay.io" \
  --auth-basic="acme+ocp_puller:${QUAY_ROBOT_TOKEN}" \
  --to=pull-secret.json
oc set data secret/pull-secret -n openshift-config \
  --from-file=.dockerconfigjson=pull-secret.json
rm -f pull-secret.json
```

*`oc registry login --to` merges a new entry into the existing file instead of replacing it. The Machine Config Operator then rolls the updated file out to every node.*

| Option | Scope | Good for | Watch out for |
|---|---|---|---|
| imagePullSecrets in the Deployment | One workload | Explicit, reviewed in Git | Easy to forget in new apps |
| Secret linked to a service account | Every new pod using that account | A whole project with one registry | Existing pods need a restart |
| Global pull-secret in openshift-config | Every node in the cluster | Shared base images, mirrors | Every project can now pull those images |
| pushSecret on a BuildConfig | One build | Pushing to an external registry | Needs a write capable account |

![Decision diagram. A black header asks who needs the credential. Three answers below it. Every node, highlighted in yellow: use the global pull-secret. Pods in one project: use a secret linked to the service account. A build pushing images: use pushSecret on the BuildConfig.](../images/openshift-docker-registry-secrets/1796024123384-23748081.png)

*Pick the narrowest place that solves the problem.*

---

## 7. Kartik's Release, Done Properly

The next release was a week later. Kartik had prepared the night before, and the rollout took four minutes with no stuck pods.

1. **Robot accounts:** created `acme+ocp_puller` with read access to the orders repositories, and `acme+ci_pusher` with write access.
2. **Secrets:** created `quay-pull` in the three app projects and `quay-push` only in the build project, using tokens from environment variables.
3. **Link:** ran `oc secrets link default quay-pull --for=pull` in each app project.
4. **Builds:** set `pushSecret` on the BuildConfig and removed the personal passwords from every project.
5. **Test:** ran `oc rollout restart deployment/orders-api` in staging and watched the pods reach Running.
6. **Ship:** released at 7 PM and kept an eye on `oc get events --field-selector reason=Failed`, which stayed empty.

This is what the old failure looked like in the events, for anyone who meets it next. It comes from `oc describe pod` on a pod in ImagePullBackOff; the pod and image names will be yours.

```plaintext
Warning  Failed     12s   kubelet  Failed to pull image "quay.io/acme/orders-api:3.2.0": initializing source docker://quay.io/acme/orders-api:3.2.0: reading manifest 3.2.0 in quay.io/acme/orders-api: unauthorized: access to the requested resource is not authorized
Warning  Failed     12s   kubelet  Error: ErrImagePull
Normal   BackOff    1s    kubelet  Back-off pulling image "quay.io/acme/orders-api:3.2.0"
```

---

## 8. Common Myths

**✅ Pros**

- Reality: CRI-O and Buildah read the same auth format; Docker is not involved.
- Reality: pods in a project pull from the internal registry with auto generated secrets.
- Reality: linking only changes new pods, so restart the rollout after linking.
- Reality: robot accounts and tokens can be scoped and rotated without touching people.

**❌ Cons**

- Myth: Docker registry secrets need Docker installed on the nodes.
- Myth: you must create a pull secret even for the internal OpenShift registry.
- Myth: once the secret is linked, stuck pods fix themselves.
- Myth: a personal registry password is fine as long as the secret is private.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Server name not matching the image host | Credentials are never sent, pull is unauthorized | Use the exact host, such as quay.io |
| Secret in a different project | Pod cannot see it, pull fails | Create the secret in the pod's own project |
| Linking without --for=pull | Secret is mountable but not used for pulls | oc secrets link SA SECRET --for=pull |
| Personal passwords in secrets | Access breaks when the person leaves | Use robot accounts or registry tokens |
| Adding every registry to the global pull secret | Every project can pull private images | Keep app credentials in project secrets |

---

## 10. Interview Questions on This Topic

ImagePullBackOff is one of the most asked troubleshooting scenarios in OpenShift and Kubernetes interviews.

| Question | What a strong answer includes |
|---|---|
| A pod is in ImagePullBackOff. What do you check? | oc describe pod events, image name and tag, registry auth, network, rate limits |
| How do pods get pull credentials? | imagePullSecrets in the spec or linked to the service account |
| What is the global pull secret? | pull-secret in openshift-config, written to every node by the MCO |
| How do builds push to an external registry? | pushSecret on the BuildConfig or oc set build-secret --push |
| Why use robot accounts? | Scoped, rotatable, not tied to a person |

#### A weak answer and a strong one

> I create a secret with my registry username and password and then the pod can pull the image.

> I check oc describe pod first. An unauthorized error means credentials. I create a kubernetes.io/dockerconfigjson secret with a pull only robot account, matching the registry host exactly, and link it with oc secrets link default --for=pull. Then I restart the rollout, because existing pods do not pick up the link. Builds get a separate pushSecret. On my last team this fixed 42 stuck pods after we moved images to a private Quay organisation.

The strong answer starts from evidence, uses a scoped account, knows the restart trap and separates pull from push.

---

## 11. Try This Today

Use a free Quay.io account and the free Red Hat Developer Sandbox, or OpenShift Local on your laptop.

- **Private image:** push any small image to a private Quay repository, then deploy it with `oc create deployment test --image=quay.io/YOU/test:1` and watch it fail with `oc get pods`.
- **Read the error:** run `oc describe pod` and find the unauthorized line in Events.
- **Fix it:** create a robot account in Quay, then `oc create secret docker-registry` and `oc secrets link default SECRET --for=pull`.
- **Restart:** run `oc rollout restart deployment/test` and confirm the new pod reaches Running.

---

## 12. Key Takeaways

- A Docker registry secret has type kubernetes.io/dockerconfigjson and one key, .dockerconfigjson, holding an auths map.
- Pods get it through imagePullSecrets or a service account linked with oc secrets link --for=pull.
- Linking affects only new pods, so restart the rollout afterwards.
- Builds use pullSecret for base images and pushSecret for the output image.
- The global pull-secret in openshift-config reaches every node, so keep app credentials in project secrets.
- Next up is **Configuration management**, which covers ConfigMaps, environment variables and how to run one image across dev, staging and production.
