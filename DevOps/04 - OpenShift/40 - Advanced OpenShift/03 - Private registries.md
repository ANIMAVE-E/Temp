# Private registries

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-private-registries

Saanvi was a platform engineer at an online grocery company in Pune. For three years the company had kept its app images in private repositories on Docker Hub. The security team wanted them moved to a self hosted Harbor registry inside the data centre, with scanning and audit logs, before the big Diwali sale. Saanvi pushed all 23 app images to `harbor.kartly.internal`, changed the image fields in the GitOps repository and merged on a Thursday evening.

Within ten minutes, 23 Deployments across 6 namespaces were stuck in `ImagePullBackOff`. Old pods kept serving for a while, but the checkout service had been scaling up for evening traffic and its new pods could not start. Checkout was degraded for 50 minutes until Saanvi reverted the commit. The business team put the lost orders at around ₹6 lakh. Two different errors were hiding in the pod events, and while digging, Saanvi also found a test image from a developer's personal Docker Hub account running in production.

![Map of this topic. A black header node, Private registries, points to six parts in two rows of three. What it is, your images and your rules. Trust and credentials, the CA and pull secrets. Registry side setup, projects and robot accounts. Allowed registries, block everything else. Why pulls fail, x509 and unauthorized errors. Interview questions, what they really ask.](../images/openshift-private-registries/1796028766481-988833563.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Private Registry Is

> 💡 **In one line**
> 
> A private registry is a container registry that only your organisation can pull from and push to, usually inside your own network, where you control who sees which images, which images are scanned and which ones your OpenShift clusters are allowed to run.

OpenShift has its own internal registry, but that one lives inside a single cluster. Companies with several clusters, CI systems and teams want one registry that all of them share.

| Option | Where it runs | Good for |
|---|---|---|
| Harbor | Your VMs or Kubernetes, open source, CNCF graduated | Projects, robot accounts, Trivy scanning, replication |
| Red Hat Quay | On OpenShift with the Quay Operator, or quay.io as a service | Organisations, robot accounts, Clair scanning, geo replication |
| Nexus or Artifactory | Your VMs | Teams that also host Maven, npm and PyPI there |
| Amazon ECR, Azure Container Registry, Google Artifact Registry | Managed by the cloud provider | Clusters on that cloud, such as ROSA or ARO |
| OpenShift internal registry | Inside one cluster | Build outputs used by that same cluster |

---

## 2. Setting Up the Registry Side

Good OpenShift config starts with a tidy registry. In Harbor, Saanvi created one **project** per team, such as `checkout` and `catalog`, each marked private. Then came **robot accounts**: non human logins with exactly the access a machine needs. A cluster that only runs images gets pull access and nothing else.

```json
{
  "name": "ocp-pull",
  "description": "Read only pulls for the prod OpenShift cluster",
  "level": "project",
  "duration": 90,
  "permissions": [
    {
      "kind": "project",
      "namespace": "checkout",
      "access": [
        { "resource": "repository", "action": "pull" }
      ]
    }
  ]
}
```

*robot-pull.json for Harbor's v2.0 API. duration is in days; the token expires after 90 days.*

```bash
curl -s -u "admin:$HARBOR_ADMIN_PASSWORD" -H 'Content-Type: application/json' -d @robot-pull.json https://harbor.kartly.internal/api/v2.0/robots
```

*Creates the robot account. Save the secret straight into your vault; Harbor shows it only once.*

```plaintext
{"id":14,"name":"robot$checkout+ocp-pull","secret":"Xh7mQ2pV9sLk4TzR8wNc1bYe6uJf3GdA","creation_time":"2026-11-25T10:42:18.311Z","expires_at":1803379338}
```

Harbor names project robots `robot$project+name`. Two more project settings are worth turning on: **tag immutability** rules so that `1.8.2` can never be overwritten, and **prevent vulnerable images from running**, which blocks pulls of images whose scan found issues at or above a severity you pick.

---

## 3. Why the First Pull Fails

Every pull from a private registry passes the same checkpoints. Saanvi's cut over failed at two of them.

![Steps of a pull from a private registry in two rows. First row: the pod is scheduled with an image on Harbor. Then the TLS handshake, which needs the registry CA, highlighted in yellow. Then login, which needs a pull secret, also yellow. Second row: Harbor checks access, the robot account can pull from the project. Layers download and are verified by digest. Finally the container starts and the pod is Running, shown in black.](../images/openshift-private-registries/1796028767174-537147406.png)

*A pull needs trust first, then credentials, then permission. Missing any one gives ImagePullBackOff.*

```bash
oc describe pod -n checkout -l app=checkout-api | grep Failed
```

*The events tell you which checkpoint failed. On the OpenShift 4.20 cluster the output looked like this.*

```plaintext
  Warning  Failed  2m (x4 over 3m)  kubelet  Failed to pull image "harbor.kartly.internal/checkout/checkout-api:1.8.2": pinging container registry harbor.kartly.internal: Get "https://harbor.kartly.internal/v2/": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

Harbor's certificate came from the company's internal CA, which the nodes did not trust. In the namespaces where Saanvi had tested with a manual CA fix, a second error showed up:

```plaintext
  Warning  Failed  41s (x3 over 88s)  kubelet  Failed to pull image "harbor.kartly.internal/catalog/catalog-web:3.4.0": reading manifest 3.4.0 in harbor.kartly.internal/catalog/catalog-web: unauthorized: unauthorized to access repository: catalog/catalog-web, action: pull: unauthorized to access repository: catalog/catalog-web, action: pull
```

The first is a trust problem, the second a credentials problem. Neither is fixed by restarting pods.

---

## 4. Trusting the Registry CA Cluster Wide

Never copy a CA onto nodes by hand. Put it in a ConfigMap in `openshift-config` and reference it from the cluster image config. The key is the registry host name; if the registry uses a port, write it as `host..port`, for example `harbor.kartly.internal..8443`.

```bash
oc create configmap registry-cas -n openshift-config \
  --from-file=harbor.kartly.internal=/tmp/harbor-ca.crt
oc patch image.config.openshift.io/cluster --type=merge \
  -p '{"spec":{"additionalTrustedCA":{"name":"registry-cas"}}}'
```

*The CA is then trusted for pod pulls, image stream imports and builds.*

```plaintext
configmap/registry-cas created
image.config.openshift.io/cluster patched
```

---

## 5. Pull Credentials: Per Namespace or Global

Each team's namespace gets its own robot account, so one leaked token exposes one project, not the whole registry.

```bash
oc create secret docker-registry harbor-pull -n checkout \
  --docker-server=harbor.kartly.internal \
  --docker-username='robot$checkout+ocp-pull' \
  --docker-password="$HARBOR_ROBOT_TOKEN"
oc secrets link default harbor-pull --for=pull -n checkout
oc get sa default -n checkout -o jsonpath='{.imagePullSecrets[*].name}'
```

*Single quotes keep the $ in the robot name literal. Linking to the default service account means every pod in the namespace uses the secret without changing its YAML.*

```plaintext
secret/harbor-pull created
default-dockercfg-7k2lp harbor-pull
```

Some images, such as a shared monitoring agent, are pulled in many namespaces. For those, add a read only robot to the cluster's **global pull secret**. The Machine Config Operator copies it to `/var/lib/kubelet/config.json` on every node.

```bash
oc get secret/pull-secret -n openshift-config \
  --template='{{index .data ".dockerconfigjson" | base64decode}}' > pull-secret.json
oc registry login --registry=harbor.kartly.internal \
  --auth-basic="robot\$platform+cluster-read:$HARBOR_ROBOT_TOKEN" --to=pull-secret.json
oc set data secret/pull-secret -n openshift-config --from-file=.dockerconfigjson=pull-secret.json
rm -f pull-secret.json
```

*Download, add one registry, upload, then delete the local copy because it holds every registry credential.*

|  | Namespace pull secret | Global pull secret |
|---|---|---|
| Scope | Pods in one namespace | Every pod on every node |
| Who can change it | Namespace admins | Cluster admins only |
| Blast radius if leaked | One Harbor project | Everything the robot can read |
| Best for | Team app images | Platform images used everywhere |

---

## 6. Allowing Only Approved Registries

The personal Docker Hub image was a policy gap. The cluster image config can list the only registries nodes may pull from. Everything else is rejected on the node before any download starts.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  additionalTrustedCA:
    name: registry-cas
  allowedRegistriesForImport:
    - domainName: harbor.kartly.internal
      insecure: false
    - domainName: registry.redhat.io
      insecure: false
  registrySources:
    allowedRegistries:
      - harbor.kartly.internal
      - quay.io
      - registry.redhat.io
      - registry.access.redhat.com
      - image-registry.openshift-image-registry.svc:5000
```

*When allowedRegistries is set, every registry not listed is blocked, including quay.io and the internal registry. Leave them out and cluster operators break on their next pull.*

![How the allowed registries policy works, top to bottom. A pod asks for an image from any registry host. CRI-O reads policy.json, which is written from the cluster image config. If the host is not in the list, shown in grey, the pull is rejected by policy. If the host is allowed, highlighted in yellow, the normal TLS and login checks run, and the image is pulled and the pod runs, shown in black.](../images/openshift-private-registries/1796028767953-209453851.png)

*The allow list is enforced on every node, so it applies to every namespace and every user.*

`allowedRegistriesForImport` is a separate list. It limits which registries normal users can import into image streams. After the Machine Config Operator rolled the change out, the old test pod failed on its next restart:

```plaintext
  Warning  Failed  12s  kubelet  Failed to pull image "docker.io/rkdev99/cart-debug:latest": Source image rejected: Running image docker://docker.io/rkdev99/cart-debug:latest is rejected by policy.
```

> **Note**
> 
> If you also use mirror registries, add the mirror hosts to allowedRegistries too, or redirected pulls can be blocked.

---

## 7. Image Streams and Builds With a Private Registry

Image streams can track a Harbor image. With `--reference-policy=local`, pods pull through the internal registry, which uses the namespace pull secret for you.

```bash
oc import-image checkout-api:1.8.2 --from=harbor.kartly.internal/checkout/checkout-api:1.8.2 --confirm --reference-policy=local -n checkout
oc get istag checkout-api:1.8.2 -n checkout
```

```plaintext
NAME                 IMAGE REFERENCE                                                                                                     UPDATED
checkout-api:1.8.2   harbor.kartly.internal/checkout/checkout-api@sha256:9c2e41d7b05a8f3e6c1d4b7a9e2f0c5d8b3a6e1f4c7d0a9b2e5f8c1d4a7b0e3f   15 seconds ago
```

Builds can push straight to Harbor too. Give the BuildConfig a push secret for a robot with push access in that project:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: checkout-api
  namespace: checkout
spec:
  source:
    git:
      uri: https://git.kartly.internal/shop/checkout-api.git
      ref: main
  strategy:
    dockerStrategy:
      dockerfilePath: Dockerfile
  output:
    to:
      kind: DockerImage
      name: harbor.kartly.internal/checkout/checkout-api:1.8.3
    pushSecret:
      name: harbor-push
```

*Output kind DockerImage pushes to an external registry instead of an image stream.*

---

## 8. Saanvi's Cut Over, Done Properly

1. **Registry first:** private Harbor projects per team, tag immutability, pull only robots for clusters and push robots for builds.
2. **Trust:** the internal CA added through `registry-cas` and the cluster image config.
3. **Credentials:** one pull secret per namespace linked to the default service account, one read only robot in the global pull secret.
4. **Test:** a small canary pod in each namespace pulled its new Harbor image before the real switch.
5. **Policy:** allowedRegistries with Harbor, the Red Hat registries and the internal registry.
6. **Switch:** merge the GitOps change and watch rollouts with `oc get pods -A | grep -c ImagePullBackOff`.

The second cut over took 20 minutes on a Tuesday afternoon with zero failed pulls. The ImagePullBackOff count stayed at 0 through the whole Diwali sale, and nothing outside the approved list could run any more.

> 💡 **What changed**
> 
> Saanvi stopped thinking of a registry switch as editing image names. A private registry needs three things on the cluster side, trust, credentials and policy, and one thing on the registry side, robots with the least access. With all four in place before the switch, the switch itself was boring.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: private images need both a trusted CA and credentials; either one alone still fails.
- Reality: allowedRegistries blocks every unlisted host, including the Red Hat registries the cluster needs.
- Reality: robot accounts with pull only access are safer than any human login.
- Reality: linking a secret to the default service account covers every pod in the namespace.

**❌ Cons**

- Myth: a pull secret alone is enough for any private registry.
- Myth: allowedRegistries only affects the registries you add to it.
- Myth: using an admin login for pulls is fine inside the company network.
- Myth: every Deployment must list imagePullSecrets by hand.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding the registry to insecureRegistries to skip x509 | Traffic is not verified and one cluster setting hides the real fix | Add the CA through additionalTrustedCA |
| Robot name in double quotes | The shell expands $checkout and the login silently changes | Use single quotes around robot$ names |
| Using a short lived ECR token as a pull secret | Pulls fail after 12 hours | Use a refresh job or the cloud's native integration |
| Setting allowedRegistries without quay.io and registry.redhat.io | Cluster operators and upgrades fail to pull | List the Red Hat registries and the internal registry |
| Mutable tags like latest in production | Different nodes run different images under one tag | Use version tags with immutability, or digests |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A pod shows x509 unknown authority from your registry. Fix? | ConfigMap in openshift-config, additionalTrustedCA in image.config, no insecure flag |
| Namespace pull secret versus global pull secret? | Scope, who manages it, blast radius, oc secrets link versus openshift-config/pull-secret |
| How do you stop pods running images from Docker Hub? | registrySources allowedRegistries, enforced by CRI-O policy, include Red Hat registries |
| What is a robot account and why use one? | Non human login with least privilege, per project, expiry, easy to rotate |
| How does an image stream use a private registry? | oc import-image, namespace secrets, reference policy local for pullthrough |

#### A weak answer and a strong one

> I create a docker-registry secret and add it to the Deployment, then the pods can pull.

> I check the pod events first. x509 means trust, so I add the registry CA to a ConfigMap in openshift-config and reference it as additionalTrustedCA. Unauthorized means credentials, so I create a pull only robot account per Harbor project, store it as a docker-registry secret and link it to the default service account. Shared platform images go in the global pull secret. Then I lock the cluster to allowedRegistries, keeping quay.io, registry.redhat.io and the internal registry on the list. That is how we moved 23 services to Harbor with zero failed pulls.

The strong answer separates the two failure types, applies least privilege and closes the policy gap, all with real object names.

---

## 11. Try This Today

Practise the whole flow for free with a Developer Sandbox for Red Hat OpenShift and a free Docker Hub account, which includes one private repository.

- **Make a private repository:** push any small image to your private repository on Docker Hub.
- **Watch it fail:** in your sandbox project run `oc run demo --image=docker.io/YOUR_USER/demo:1.0` and read the unauthorized event.
- **Create a token:** in Docker Hub account settings create a personal access token with read only scope.
- **Fix it:** run `oc create secret docker-registry hub-pull --docker-server=docker.io --docker-username=YOUR_USER --docker-password=YOUR_TOKEN`, then `oc secrets link default hub-pull --for=pull`, delete the pod and run it again until it reaches Running.

---

## 12. Key Takeaways

- A private registry gives you control over who pulls, who pushes and what is scanned, shared across clusters.
- x509 errors mean trust: add the CA through additionalTrustedCA. Unauthorized means credentials: add a pull secret.
- Use pull only robot accounts per project, linked per namespace; keep the global pull secret for shared platform images.
- allowedRegistries blocks every unlisted host on every node, so always keep the Red Hat registries and the internal registry in it.
- Image streams and BuildConfigs work with private registries through namespace secrets and push secrets.
- Next up is **Mirror registries**, which copies public images into a registry inside your network so clusters stop pulling the same layers over the internet.
