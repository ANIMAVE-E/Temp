# Pull secrets

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pull-secrets

Dhruv was the only DevOps engineer at an insurance tech company in Chennai. The claims platform ran on OpenShift across 14 projects, and every application image lived in a private Quay organisation. On a Monday, the security team rotated the Quay robot account token as part of a quarterly policy. Nothing broke. Every pod kept running, because the images were already cached on the nodes.

On Wednesday night Dhruv started a minor cluster upgrade. Nodes were drained one by one, pods moved to other nodes, and some of those nodes had never pulled the claims images before. By 11:40 PM, 62 pods were stuck in `ImagePullBackOff` with the word *unauthorized* in their events. The old token was still sitting in 14 secrets across 14 projects. The claims API ran at a third of its capacity for 50 minutes while Dhruv copied the new token into each project by hand. The next morning Dhruv wrote down how pull secrets actually work, so it would never happen that way again.

![Map of this topic. A black header node reads Pull secrets and points to six parts. What a pull secret is, credentials for registries. Inside the secret, .dockerconfigjson and auths. Getting it to pods, using oc secrets link and the service account. Global pull secret, in openshift-config for every node. Debugging and rotation, Dhruv's upgrade night. And interview questions, what they really ask.](../images/openshift-pull-secrets/1796026169544-751619304.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pull Secret Is

> 💡 **In one line**
> 
> A pull secret is a Kubernetes Secret of type `kubernetes.io/dockerconfigjson` that holds the username and token for one or more container registries, so the node can log in and pull private images when a pod starts.

Public images on Quay.io or Docker Hub need no login. Private images do, and the node pulling the image has no idea who you are. A pull secret is how you hand it a login. OpenShift uses pull secrets at two levels: inside each project for application pods, and once for the whole cluster in a secret called `pull-secret` in the `openshift-config` namespace.

A pull secret is only about *pulling*. Pushing images from builds uses the same secret format, but it is attached to the BuildConfig, not to pods.

---

## 2. What Is Inside the Secret

The secret has exactly one key, `.dockerconfigjson`, with a leading dot. Its value is the same JSON format that `podman login` and `docker login` write to disk.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: quay-pull
  namespace: claims
type: kubernetes.io/dockerconfigjson
data:
  .dockerconfigjson: eyJhdXRocyI6eyJxdWF5LmlvIjp7ImF1dGgiOiJZV050WlN0dlkzQmZjSFZz...
```

*The value is base64 encoded, shortened here. Base64 is encoding, not encryption.*

Decode it and you see an `auths` map with one entry per registry host. The `auth` field is itself base64 of `username:password`.

```bash
oc get secret quay-pull -n claims -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d
```

*The backslash before the dot tells jsonpath that the dot is part of the key name.*

```plaintext
{"auths":{"quay.io":{"auth":"YWNtZStvY3BfcHVsbGVyOlE3WEsyTTlQTFY0UlQ4V04=","email":""}}}
```

> **Note**
> 
> Anyone who can read secrets in a project can read this token. Give pull secrets read only robot accounts, never a personal login, and limit who can run `oc get secret` in production projects.

---

## 3. Creating a Pull Secret

Quay calls its machine logins **robot accounts**, named like `acme+ocp_puller`. Docker Hub has access tokens, and cloud registries have their own token or service account options. Dhruv created a read only robot account just for the cluster.

```bash
oc create secret docker-registry quay-pull \
  --docker-server=quay.io \
  --docker-username='acme+ocp_puller' \
  --docker-password="${QUAY_ROBOT_TOKEN}" \
  -n claims
```

*`--docker-server` must match the registry host in the image name. The token comes from an environment variable so it never lands in shell history.*

```plaintext
secret/quay-pull created
```

If you already logged in with Podman, you can reuse its auth file instead. This is handy when one secret should cover several registries.

```bash
podman login quay.io --authfile ./auth.json
oc create secret generic quay-pull \
  --from-file=.dockerconfigjson=./auth.json \
  --type=kubernetes.io/dockerconfigjson \
  -n claims
rm -f ./auth.json
```

*Log in once, turn the auth file into a secret, then delete the local copy.*

---

## 4. Getting the Secret to the Pods

Creating the secret does nothing on its own. A pod has to reference it, and there are two ways. The usual one is to link the secret to the **service account** the pods run as. Every pod using that service account then gets the secret added automatically when it is created.

```bash
oc secrets link default quay-pull --for=pull -n claims
oc get serviceaccount default -n claims -o yaml
```

*`--for=pull` adds it to the service account's imagePullSecrets list.*

```plaintext
apiVersion: v1
imagePullSecrets:
- name: default-dockercfg-7x2kq
- name: quay-pull
kind: ServiceAccount
metadata:
  name: default
  namespace: claims
```

The `default-dockercfg` secret is created by OpenShift itself so pods can pull from the internal registry. Leave it alone. The second way is to name the secret directly in the pod template, which suits a single workload with its own registry:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      imagePullSecrets:
        - name: quay-pull
      containers:
        - name: api
          image: quay.io/acme/claims-api:3.8.2
          ports:
            - containerPort: 8080
```

*Pod level imagePullSecrets, in the same namespace as the pod.*

![Flow of a private image pull from top to bottom. A pod is created by a Deployment. Service account admission copies its imagePullSecrets into the pod, highlighted in yellow. The kubelet on the node finds a matching registry entry. CRI-O sends the credentials to quay.io over HTTPS, highlighted in yellow. The image is pulled and the container starts, shown in black.](../images/openshift-pull-secrets/1796026170311-59979725.png)

*Secrets linked to the service account are copied into the pod when it is created.*

One detail surprises people: if the pod spec lists its own `imagePullSecrets`, the service account list is not added on top, so name every secret that pod needs.

Two rules catch everyone once. The secret must be in the **same namespace** as the pod. And linking only affects **new** pods, because the list is copied at creation time. After linking, run `oc rollout restart deployment/claims-api -n claims` so fresh pods pick it up.

---

## 5. The Global Pull Secret

Every cluster has one secret that every node uses: `pull-secret` in `openshift-config`. It came from your Red Hat account at install time and holds credentials for `registry.redhat.io`, `quay.io` and Red Hat's other registries, which the cluster needs for its own operators and upgrades. The Machine Config Operator copies it to `/var/lib/kubelet/config.json` on every node.

You can add your own registry to it. This was the real fix for Dhruv: one credential for the company Quay organisation, used by every node, so 14 projects no longer carried 14 copies.

```bash
oc get secret/pull-secret -n openshift-config \
  --template='{{index .data ".dockerconfigjson" | base64decode}}' > pull-secret.json
oc registry login --registry=quay.io/acme \
  --auth-basic="acme+ocp_puller:${QUAY_ROBOT_TOKEN}" \
  --to=pull-secret.json
oc set data secret/pull-secret -n openshift-config \
  --from-file=.dockerconfigjson=pull-secret.json
rm -f pull-secret.json
```

*Extract, add one entry, write it back. Never replace the file with only your entry, or the Red Hat credentials disappear.*

Using `quay.io/acme` as the key scopes the credential to that organisation, so the Red Hat entry for `quay.io` keeps working for everything else. Watch `oc get mcp` until both pools show UPDATED as True.

![Decision diagram. A black header asks who needs the credential, with three answers. Every node, use the global pull-secret, highlighted in yellow. Pods in one project, use a secret linked to the service account. One workload only, use imagePullSecrets in the pod.](../images/openshift-pull-secrets/1796026171092-190582752.png)

*Pick the narrowest scope that still covers everyone who needs the image.*

| Scope | Where it lives | Good for | Watch out for |
|---|---|---|---|
| Global | openshift-config/pull-secret | Company registry used by every team | Any project can pull those images |
| Project | Secret linked to a service account | One team's private repositories | Must exist in every project that needs it |
| Workload | imagePullSecrets in the pod spec | A single app with a special registry | Easy to forget in a new Deployment |

---

## 6. Reading a Pull Failure

When a pull fails, `oc describe pod` shows the exact registry answer. This is from Dhruv's upgrade night; your names will differ.

```plaintext
Events:
  Type     Reason     Age   From               Message
  ----     ------     ----  ----               -------
  Normal   Scheduled  2m    default-scheduler  Successfully assigned claims/claims-api-6c8d9b7f4-p8rtn to worker-04
  Normal   Pulling    2m    kubelet            Pulling image "quay.io/acme/claims-api:3.8.2"
  Warning  Failed     2m    kubelet            Failed to pull image "quay.io/acme/claims-api:3.8.2": reading manifest 3.8.2 in quay.io/acme/claims-api: unauthorized: access to the requested resource is not authorized
  Warning  Failed     2m    kubelet            Error: ErrImagePull
  Normal   BackOff    30s   kubelet            Back-off pulling image "quay.io/acme/claims-api:3.8.2"
```

| Message contains | Usual cause | First check |
|---|---|---|
| unauthorized | Wrong, expired or missing credentials | Decode the secret and test the token |
| manifest unknown | Tag does not exist in that repository | Check the tag with skopeo or the registry UI |
| x509: certificate signed by unknown authority | Private CA not trusted by nodes | additionalTrustedCA in image.config |
| no such host | Typo in the registry hostname or DNS issue | Compare the image name with the secret server |

To test the token outside the cluster, use the same secret file with `skopeo`, which inspects an image without downloading it:

```bash
oc get secret quay-pull -n claims -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d > /tmp/auth.json
skopeo inspect --authfile /tmp/auth.json docker://quay.io/acme/claims-api:3.8.2 --format '{{.Digest}}'
rm -f /tmp/auth.json
```

```plaintext
sha256:9c1e7a4b2d8f60e35a1b7c94d2e8f0a3b6c5d17e4f92a08b3c6d1e5f7a9b2c48
```

---

## 7. Dhruv's Rotation, Done Properly

Three months later security rotated the token again. This time Dhruv followed a written plan, and nothing failed.

1. **Create the new token first:** a second robot account, `acme+ocp_puller_q2`, while the old one still works.
2. **Update one place:** add the new login to the global pull secret with `oc registry login` and `oc set data`.
3. **Wait for the rollout:** `oc get mcp` until every node has the new file.
4. **Prove it:** delete one claims pod on a node that has never pulled the image and watch it start.
5. **Retire the old token:** only then delete the old robot account in Quay.
6. **Clean up:** remove the 14 old project secrets, so nothing stale is left to confuse the next person.

> 💡 **What changed**
> 
> The token still rotated every quarter. What changed was the order: new credential in place and proven before the old one disappears, and one global secret instead of 14 copies that had to be found and fixed under pressure.

---

## 8. Common Myths

**✅ Pros**

- Reality: base64 is only encoding; anyone who can read the secret can read the token.
- Reality: running pods keep working after a token change, which is why the failure shows up days later.
- Reality: linking a secret affects only pods created after the link.
- Reality: editing the global pull secret is supported, as long as you keep the existing entries.

**❌ Cons**

- Myth: a pull secret is encrypted, so it is safe to share widely.
- Myth: if nothing broke after rotation, the rotation was fine.
- Myth: oc secrets link fixes pods that are already failing.
- Myth: the global pull secret must never be touched after install.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a personal registry password | Access breaks when that person leaves | Use a read only robot account or token |
| Secret in a different namespace | Pod cannot see it, pull is unauthorized | Create it in the pod's own project |
| Overwriting the global pull secret | Red Hat credentials vanish, upgrades fail | Extract, add one entry, write back |
| Server name not matching the image host | Kubelet finds no matching entry | Use the exact host from the image name |
| Deleting the old token before rollout | New pods fail on nodes without the cache | Add the new credential, verify, then retire |

---

## 10. Interview Questions on This Topic

Expect this in OpenShift admin and platform interviews, often as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| What is a pull secret? | dockerconfigjson Secret, auths map per registry, used by the node |
| How does a pod get it? | Linked to the service account with --for=pull, or imagePullSecrets in the pod spec |
| What is the global pull secret? | openshift-config/pull-secret, copied to every node by the MCO, holds Red Hat creds |
| Pods show unauthorized after a token rotation. Why only now? | Cached images hid it until pods landed on new nodes |
| How do you rotate safely? | New credential first, roll out, verify, then retire the old one |

#### A weak answer and a strong one

> A pull secret has the registry password. You create it and the pod can pull the image.

> It is a dockerconfigjson Secret with an auths entry per registry host. Pods get it through their service account with oc secrets link --for=pull or through imagePullSecrets, and it must be in the same namespace. For a registry every team uses, I add it to the global pull secret in openshift-config without removing the Red Hat entries. We once had 62 pods fail after a token rotation because old tokens sat in 14 projects, so now we rotate by adding the new token first and verifying on a fresh node.

The strong answer covers the format, both ways to attach it, the namespace rule, the global secret and a real rotation lesson.

---

## 11. Try This Today

You need a free Quay.io account and either the free Developer Sandbox or OpenShift Local.

- **Push:** push any small image to a private Quay.io repository and create a read only robot account for it.
- **Fail first:** deploy that image in your project without a secret and read the *unauthorized* event.
- **Fix:** create the secret with `oc create secret docker-registry`, link it with `--for=pull`, and run `oc rollout restart`.
- **Inspect:** decode the secret with the jsonpath command above and find the auth entry.

---

## 12. Key Takeaways

- A pull secret is a dockerconfigjson Secret with one auths entry per registry host.
- Pods get it through their service account with oc secrets link --for=pull, or through imagePullSecrets in the pod spec.
- The secret must be in the pod's namespace, and linking only affects new pods.
- The global pull secret in openshift-config reaches every node; add to it, never replace it.
- Rotate by adding the new credential first, proving it on a fresh node, then retiring the old one.
- Next up is **ImagePullPolicy**, which decides when a node pulls an image again and when it trusts the copy it already has.
