# Image security

*OpenShift › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-security

Aryan was a DevOps engineer at a stock broking firm in Mumbai. The trading platform ran on OpenShift, about 140 container images across 60 services, and a stock exchange cyber security audit was due in five weeks. The auditors asked a simple question: "Show us that every image in production is free of known critical vulnerabilities, and that only approved images can run." Aryan ran a scanner over everything in production that evening.

The results were not pretty. Twenty three images had critical vulnerabilities, including an order router image built in 2021 that still carried a Log4j version from before the Log4Shell fix. Nine images came straight from Docker Hub with tags like `latest`, so nobody knew which version was actually running. Two images ran as root and only worked because someone had granted the `anyuid` SCC. Worst of all, one image had a cloud access key in a layer from an old build step, deleted in a later layer but still readable by anyone who pulled the image. Aryan had five weeks to turn this into an answer the auditors would accept.

![Map of this topic. A black header node reads Image security. It points to six parts in two rows. Where risk hides, in layers, tags and registries. Allowed registries and pinned digests. Safer builds, a UBI base and non root user. Pipeline gates, scan, sign and check. Scanning with Trivy, Quay and RHACS. And Aryan's fix, 140 images and 23 critical.](../images/openshift-image-security/1796024929344-424581790.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Security Means

> 💡 **In one line**
> 
> Image security is making sure every container image you run comes from a source you trust, contains no known serious vulnerabilities or secrets, runs with the least privilege it needs, and is exactly the image you tested.

A container image is a stack of read only layers: a base operating system, a language runtime, libraries and your code. Whatever is in those layers runs inside your cluster with access to your network and your data. On OpenShift you secure images at four points.

- **Build:** start from a small, maintained base and do not run as root.
- **Scan:** find known vulnerabilities (CVEs) and secrets before the image ships.
- **Store:** keep images in a registry you control and refer to them by digest.
- **Admit:** let the cluster accept only images from approved registries that pass policy.

---

## 2. Where the Risk Hides

![Where risk hides in an image, top to bottom. A yellow node, registry and tag, who pushes and whether the tag can move. Then a white node, base image layer, OS packages with CVEs. Then a white node, runtime and libraries such as the JDK, jars and npm packages. Then a white node, your app layer, code and leftover files. At the bottom a black node, runtime settings, the user and capabilities.](../images/openshift-image-security/1796024930356-779214960.png)

*Every layer of an image, and the way it is stored and run, can carry risk.*

| Risk | Example from Aryan's scan | Control |
|---|---|---|
| Vulnerable OS packages | Old openssl in a 2021 base image | Rebuild often on a maintained base like UBI |
| Vulnerable libraries | log4j-core 2.14.1 inside app.jar | Scan libraries, not just the OS |
| Secrets in layers | Cloud key added, then deleted, still in history | Never copy secrets in; use build secrets or runtime Secrets |
| Running as root | Two images needed anyuid | Non root user, group 0 permissions |
| Mutable tags | latest pulled a different build after a restart | Deploy by sha256 digest |
| Untrusted registry | Nine images straight from Docker Hub | Allow only approved registries |

The secret row surprises many people. Deleting a file in a later layer only hides it. The earlier layer still holds the bytes, and `podman history` or simply extracting the layer brings them back. The only fix is to rotate the key and rebuild without it.

---

## 3. Building a Safer Image

OpenShift runs pods under the `restricted-v2` SCC by default. It assigns each pod a random high user ID from the project's range, with group 0. An image that assumes root or a fixed user often breaks. Build for that from day one.

```dockerfile
FROM registry.access.redhat.com/ubi9/ubi-minimal:9.5

RUN microdnf install -y --nodocs java-21-openjdk-headless \
    && microdnf clean all

WORKDIR /app
COPY target/order-router.jar /app/app.jar

RUN chgrp -R 0 /app && chmod -R g=u /app

USER 1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

*Red Hat's Universal Base Image minimal variant is free to use and redistribute. `chgrp` and `chmod g=u` let any random user in group 0 read and write what the app needs.*

- **Small base:** ubi-minimal has far fewer packages than a full OS image, so fewer CVEs to fix.
- **Clean up in the same layer:** `microdnf clean all` in the same RUN keeps package caches out of the image.
- **Group 0 permissions:** the random UID is not in /etc/passwd, but it is in group 0, so group permissions are what count.
- **Numeric USER:** `USER 1001` makes the image non root even on plain Kubernetes.

Check the Dockerfile with `hadolint Dockerfile` before building. It flags things like a missing tag, `latest` base images and missing cleanup.

---

## 4. Scanning for Vulnerabilities

A scanner compares the packages and libraries in an image against vulnerability databases. Three tools are common around OpenShift.

| Tool | Where it runs | Good for |
|---|---|---|
| Trivy | Laptop or any CI job, free and open source | Quick scans of images, file systems and IaC |
| Clair in Red Hat Quay | Inside the registry, scans on push | Continuous results for stored images |
| Red Hat Advanced Cluster Security (RHACS) | Central plus sensors in clusters | Scanning, policy, and blocking at deploy time |

```bash
trivy image --severity CRITICAL,HIGH quay.example.in/trading/order-router:2.3.0
```

*Scan one image and show only high and critical findings. The first run downloads the vulnerability database.*

This is a shortened version of what Aryan saw for the old order router. The OS section is cut down; the Java section is the part that mattered.

```plaintext
quay.example.in/trading/order-router:2.3.0 (redhat 9.2)

Total: 14 (HIGH: 12, CRITICAL: 2)

Java (jar)

Total: 2 (HIGH: 0, CRITICAL: 2)

Library                                       Vulnerability   Severity  Status  Installed  Fixed Version
org.apache.logging.log4j:log4j-core (app.jar) CVE-2021-44228  CRITICAL  fixed   2.14.1     2.15.0, 2.12.2
org.springframework:spring-beans (app.jar)    CVE-2022-22965  CRITICAL  fixed   5.3.15     5.3.18, 5.2.20
```

Two flags make Trivy usable as a gate: `--exit-code 1` fails the job when findings exist, and `--ignore-unfixed` skips CVEs with no fix yet, so the build does not block on something nobody can act on. Track unfixed ones separately instead of forgetting them.

If your registry is Quay, the Container Security Operator brings Quay's scan results into the OpenShift console. `oc get imagemanifestvuln -A` lists vulnerable images that are actually running, which is a much shorter list than everything in the registry.

---

## 5. Allowed Registries and Pinned Digests

The cluster wide `image.config.openshift.io/cluster` object controls which registries nodes may pull from and which ones image streams may import from.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  allowedRegistriesForImport:
    - domainName: quay.example.in
      insecure: false
    - domainName: registry.redhat.io
      insecure: false
  registrySources:
    allowedRegistries:
      - quay.example.in
      - registry.redhat.io
      - registry.access.redhat.com
      - quay.io
      - image-registry.openshift-image-registry.svc:5000
```

*Once `allowedRegistries` is set, every other registry is blocked, so the Red Hat registries and the internal registry must be listed or platform pods will fail to pull.*

The Machine Config Operator rolls this change out to every node, which can take a while on a large cluster. Apply it in a quiet window and watch `oc get mcp` until all pools show `UPDATED`.

The second half is pinning. A tag like `2.4.0` or `latest` is a movable label; anyone with push rights can point it at different content. A digest is the hash of the image manifest and cannot change.

```bash
skopeo inspect docker://quay.example.in/trading/order-router:2.4.0 | jq -r '.Digest'
```

```plaintext
sha256:4f1c9e0a7b3d52e8c6a1f09d3b7e25c48a6f1d0e9b2c7a5f3e8d1b4c6a9f0e27
```

> **Note**
> 
> Deploying by digest means a rollback is exact and an audit can prove which bytes ran. Keep the tag in your release notes for humans and the digest in the Deployment for machines.

---

## 6. Running Safely Under restricted-v2

A good image still needs a safe pod spec. The fields below match what `restricted-v2` expects, so the pod is admitted without any extra SCC.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-router
  namespace: trading-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-router
  template:
    metadata:
      labels:
        app: order-router
    spec:
      containers:
        - name: order-router
          image: quay.example.in/trading/order-router@sha256:4f1c9e0a7b3d52e8c6a1f09d3b7e25c48a6f1d0e9b2c7a5f3e8d1b4c6a9f0e27
          ports:
            - containerPort: 8080
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop:
                - ALL
            seccompProfile:
              type: RuntimeDefault
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*Pinned digest, no root, no privilege escalation, every Linux capability dropped, the default seccomp profile, and a read only root file system with a writable /tmp.*

If an image assumes root, the failure usually shows up in the logs, not as a clear error. On the cluster, an nginx image built for Docker Hub crashed with this:

```plaintext
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

The tempting fix is `oc adm policy add-scc-to-user anyuid`. The right fix is an image that works as a random user, such as Red Hat's UBI based nginx image, or the group 0 pattern from section 3.

---

## 7. Putting the Gates in the Pipeline

Checks that depend on someone remembering them do not survive a busy release week. Aryan put them in the pipeline as one script that runs after every build.

```bash
#!/usr/bin/env bash
set -euo pipefail

image="quay.example.in/trading/order-router:${GIT_SHA}"

trivy image --exit-code 1 --severity CRITICAL,HIGH --ignore-unfixed "$image"

digest=$(skopeo inspect "docker://${image}" | jq -r '.Digest')
echo "Scan passed for ${image}@${digest}"

cosign sign --yes --key env://COSIGN_PRIVATE_KEY "quay.example.in/trading/order-router@${digest}"

roxctl image check --endpoint "${ROX_CENTRAL}:443" \
  --image "quay.example.in/trading/order-router@${digest}"
```

*Runs in CI with GIT_SHA, COSIGN_PRIVATE_KEY, ROX_CENTRAL and a ROX_API_TOKEN set as pipeline secrets. Any failing step stops the release.*

![The image pipeline in two rows. First row, left to right: a white node, build on a UBI base as non root. A yellow node, scan, fail on critical. A white node, sign the digest with cosign in CI. Second row: a white node, push to Quay, an allowed registry. A yellow node, admission policy check. A black node, the pod runs under restricted-v2.](../images/openshift-image-security/1796024931240-32672600.png)

*Every image passes the same gates, and the cluster checks again at deploy time.*

`roxctl image check` evaluates the image against RHACS policies and exits non zero if a policy set to fail builds is violated. In the cluster, RHACS can also enforce the same policies at deploy time, and OpenShift can verify cosign signatures with a `ClusterImagePolicy`. Signing has its own lesson in this course.

---

## 8. Aryan's Fix, Step by Step

1. **Rotate first:** the cloud key found in an old layer was revoked within the hour, and the image was rebuilt without it.
2. **Fix the criticals:** the 23 images were rebuilt on ubi-minimal with updated libraries. The order router moved to current Log4j and Spring versions.
3. **Mirror Docker Hub images:** the nine public images were pulled once, scanned, pushed to Quay and referenced from there.
4. **Lock registries:** `allowedRegistries` listed only Quay, the Red Hat registries and the internal registry.
5. **Remove anyuid:** both root images were rebuilt with the group 0 pattern and the SCC grants were deleted.
6. **Pin and gate:** every Deployment switched to digests, and the gate script ran on every build.

> 💡 **What changed**
> 
> When the auditors returned, Aryan did not show them a spreadsheet. The RHACS dashboard showed zero critical fixable vulnerabilities in running images, the image config showed four allowed registries, and a test deployment of an image from Docker Hub failed to pull while the auditors watched. The audit closed with no image findings, and the weekly rebuild kept new CVEs from piling up again.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a clean scan today goes stale; new CVEs appear in old images, so rebuild and rescan on a schedule.
- Reality: files deleted in a later layer are still in the image; rotate any secret that was ever copied in.
- Reality: an official image from a public registry can still be vulnerable and its tag can still move.
- Reality: OpenShift's random UID is a feature; images that respect it need no extra SCC.

**❌ Cons**

- Myth: once an image passes a scan, it stays safe.
- Myth: deleting a secret in the next Dockerfile step removes it.
- Myth: official images on Docker Hub are safe by default.
- Myth: images that need root should just get anyuid.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying with latest | A restart pulls a different build | Deploy by digest |
| Scanning only OS packages | Library CVEs like Log4Shell slip through | Use a scanner that reads jars and lock files |
| Blocking on every unfixed CVE | Teams bypass the gate | Gate on fixable criticals, track the rest |
| Forgetting Red Hat registries in allowedRegistries | Platform pods fail to pull | List them and the internal registry |
| Granting anyuid to fix permissions | Containers run as root | Group 0 permissions and a numeric USER |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you secure container images? | Minimal base, non root, scan, private registry, digests, admission policy |
| Tag or digest in production? | Digest, because tags can move; tags for humans |
| Why do images break on OpenShift? | Random UID under restricted-v2, fix with group 0 permissions |
| How do you block untrusted registries? | image.config.openshift.io allowedRegistries, plus admission policy |
| A critical CVE is announced. What now? | Find running images with it, rebuild, redeploy by digest, verify |

#### A weak answer and a strong one

> We scan images with a tool in the pipeline and use official images, so they are secure.

> I treat it as four checkpoints. Build on a small maintained base like UBI minimal, as a non root user with group 0 permissions so restricted-v2 works. Scan OS packages and libraries in CI and fail on fixable criticals. Push only to our Quay, sign the digest and deploy by digest. In the cluster, allowedRegistries blocks other sources and RHACS checks policy at deploy time. On my last audit that setup took us from 23 images with critical CVEs to zero in five weeks.

The strong answer covers the whole life of an image, names real OpenShift controls and backs it with a result.

---

## 11. Try This Today

Everything here is free on a laptop with Podman or Docker.

- **Scan:** install Trivy and run `trivy image --severity CRITICAL,HIGH` on an old public image and on `registry.access.redhat.com/ubi9/ubi-minimal`. Compare the counts.
- **Hide a secret:** build an image that copies a file with a fake key and deletes it in the next step. Run `trivy image --scanners secret` on it, then export it with `podman save`, unpack the layers and find the file yourself.
- **Random UID:** run your image with `podman run --user 1000680000:0` and see whether it still starts.
- **Digest:** run `skopeo inspect` on a tag you use and write down its digest.

---

## 12. Key Takeaways

- Image security covers four points: build, scan, store and admit.
- Scan both OS packages and application libraries, and gate on fixable critical findings.
- Secrets copied into any layer stay in the image; rotate them and rebuild.
- Build for OpenShift's random UID with group 0 permissions instead of granting anyuid.
- Allow only approved registries and deploy by digest so you know exactly what runs.
- Next up is **Security best practices**, which pulls together RBAC, SCCs, secrets, network policies and images into one checklist for running OpenShift safely.
