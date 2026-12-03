# Containerization

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-containerization

Pari was a backend engineer at an edtech startup in Hyderabad. The quiz API served 60,000 students every morning between 9 and 10 AM, when daily tests went live. It had always run on a managed Kubernetes service, packaged in a Dockerfile someone wrote on day one: `FROM node:20`, copy everything, `npm install`, `npm start`. The image was 1.4 GB and ran as root. Nobody had complained, so nobody looked.

Then the startup signed its biggest deal: a state education board that wanted the platform on its own OpenShift cluster. The first deploy failed in seconds with `EACCES: permission denied`, because the app wrote uploads into its own folder as root. When Pari forced it to run, two more problems showed up. Every scale out during the morning rush waited about three minutes while 12 nodes pulled the 1.4 GB image, and every rollout dropped around 200 in flight requests because pods took the full 30 seconds to stop and were then killed. The board's team sent back a one line review: the image is not ready for production.

![Map of this topic. A black header node reads Containerization and points to six parts. Image rules, what OpenShift expects. Base image choice, UBI, minimal and micro. Multi stage build for small, clean images. Random UID and signals, test it like OpenShift. Hardened deploy, Pari's quiz API. And interview questions, what they really ask.](../images/openshift-containerization/1796022941643-152736944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Containerization Means

> 💡 **In one line**
> 
> Containerization is packaging an application and only the runtime pieces it needs into an image that starts the same way everywhere, runs as an unprivileged user, keeps no state of its own, exposes health endpoints and shuts down cleanly when the platform asks it to.

Any app can be stuffed into an image. A *good* container image is a different thing. It is small so it pulls fast, it has no compilers or secrets inside, it does not care which user ID it gets, and it treats the platform's signals seriously. OpenShift is stricter than most Kubernetes setups about these rules, which is exactly why images built for OpenShift tend to work well everywhere else too.

> If it only works as root on your laptop, it is not containerised yet. It is just zipped.

---

## 2. What OpenShift Expects From an Image

| Rule | Why OpenShift cares | How to meet it |
|---|---|---|
| Runs as non root | The default restricted-v2 SCC blocks root | Set USER to a numeric ID in the image |
| Works with any UID | Pods get a random UID from the project range, with group 0 | Make writable paths owned by group 0 with group write |
| Listens above port 1024 | Unprivileged users cannot bind low ports | Use 8080 and let the Route handle 80 and 443 |
| Logs to stdout and stderr | Cluster logging reads container output | No log files inside the image |
| Keeps no state on its file system | Pods are replaced at any time | Use PVCs, databases or object storage |
| Handles SIGTERM | Rollouts and scale downs send it first | Run the app as PID 1 in exec form and close cleanly |
| Has a health endpoint | Probes decide traffic and restarts | Expose something like /healthz |

---

## 3. Choosing a Base Image

Red Hat Universal Base Images (UBI) are free to use and redistribute, receive regular security updates and are supported when run on OpenShift. They come in several sizes.

| Base image | What is inside | Good for |
|---|---|---|
| ubi9/ubi | Full userspace with dnf | Apps that install several OS packages |
| ubi9/ubi-minimal | Small userspace with microdnf | Most apps that need a package or two |
| ubi9/ubi-micro | No package manager at all | Static binaries such as Go apps |
| ubi9/nodejs-20, ubi9/python-312, ubi9/openjdk-17 | Language runtime plus build tools | Build stages and S2I builds |
| ubi9/nodejs-20-minimal, ubi9/openjdk-17-runtime | Runtime only, no compilers | Final runtime stages |

Docker Hub images like `node:20-alpine` also run on OpenShift if they follow the rules above. Many companies on OpenShift still prefer UBI because security scanning, support and patch timing line up with the rest of the platform.

---

## 4. A Multi Stage Containerfile

Pari rewrote the image with two stages. The first stage has npm and the full toolchain to build the app. The second stage starts fresh from a runtime only image and copies just the output.

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-20:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci
COPY --chown=1001:0 . .
RUN npm run build && npm prune --omit=dev

FROM registry.access.redhat.com/ubi9/nodejs-20-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build --chown=1001:0 /opt/app-root/src/package.json ./
COPY --from=build --chown=1001:0 /opt/app-root/src/node_modules ./node_modules
COPY --from=build --chown=1001:0 /opt/app-root/src/dist ./dist
ENV NODE_ENV=production PORT=8080
EXPOSE 8080
USER 1001
CMD ["node", "dist/server.js"]
```

*Containerfile for the quiz API. Dependencies are copied before the source so that layer is cached between builds.*

- **package files first:** `npm ci` only reruns when `package-lock.json` changes, so most builds reuse the cached layer.
- **npm prune --omit=dev:** removes test and build tools from `node_modules` before it is copied forward.
- **--chown=1001:0:** files belong to user 1001 and group 0, so a random UID in group 0 can still read them.
- **CMD in exec form:** `node` runs directly as PID 1 and receives signals. `npm start` would put npm in between.
- **Pin the tag:** `:1` follows the latest release of that stream. For strict repeatability, pin by digest in your pipeline.

A `.containerignore` file next to it keeps junk out of the build context.

```plaintext
node_modules
.git
.env
coverage
*.log
```

*.containerignore: local node_modules, Git history, secrets and test output never enter the image.*

![Multi stage build in two rows. Top row from left to right: build stage on ubi9/nodejs-20. npm ci and build, compiling to dist. npm prune, dropping dev packages, highlighted in yellow. An arrow leads down to the second row: runtime stage on ubi9/nodejs-20-minimal. Copy only the output, dist and node_modules, highlighted in yellow. Finally a black node, the final image at 248 MB running as user 1001.](../images/openshift-containerization/1796022942375-53622736.png)

*Only the runtime stage ships. The build tools stay behind.*

---

## 5. Build and Inspect

```bash
podman build -t quay.io/edu-demo/quiz-api:2.3.0 .
podman images quay.io/edu-demo/quiz-api
podman image inspect --format '{{.Config.User}} {{.Config.Cmd}}' quay.io/edu-demo/quiz-api:2.3.0
```

*Build with Podman, compare sizes and confirm the user and start command baked into the image.*

On Pari's laptop the output looked like this, with the old image kept for comparison; your sizes will differ.

```plaintext
REPOSITORY                TAG         IMAGE ID      CREATED         SIZE
quay.io/edu-demo/quiz-api  2.3.0       7c41e2b9d0a3  12 seconds ago  248 MB
quay.io/edu-demo/quiz-api  2.2.9-old   e09a5f3c11d8  3 weeks ago     1.41 GB
1001 [node dist/server.js]
```

The image dropped from 1.41 GB to 248 MB. Pulls on a fresh node went from about three minutes to under 20 seconds, which mattered most at 9 AM when the autoscaler added pods.

> **Note**
> 
> You do not need Podman on a laptop to build for OpenShift. A BuildConfig with the Docker strategy builds the same Containerfile inside the cluster, and `oc new-app` can use Source to Image (S2I) to build straight from a Git repo with no Containerfile at all.

---

## 6. Test It Like OpenShift Before OpenShift

The fastest way to catch permission bugs is to run the image locally with a random UID and group 0, exactly as OpenShift would.

```bash
podman run -d --rm --name quiz -p 8080:8080 --user 1000650000:0 quay.io/edu-demo/quiz-api:2.3.0
curl -s localhost:8080/healthz
time podman stop quiz
```

*Start with an arbitrary UID, hit the health endpoint, then time a stop.*

```plaintext
3f9a0c6e1b7d42a8e5c9f01d6b2a7e4c8d3f5a1b9e0c7d6a2f4b8e1c5d9a3f70
{"status":"ok"}
quiz

real    0m0.41s
user    0m0.02s
sys     0m0.01s
```

Two things are being tested. The health check proves the app starts without writing anywhere it should not. The stop time proves the app handles `SIGTERM`. Before the fix, the same stop took about 10 seconds, the Podman default timeout, because the signal was ignored and Podman had to kill the process.

Why ignored? A process running as PID 1 gets no default signal handlers from the kernel. Node does not exit on `SIGTERM` as PID 1 unless the code listens for it. Pari added a `process.on("SIGTERM", ...)` handler that calls `server.close()`, lets in flight requests finish and then exits.

![Pod shutdown flow from top to bottom. A black node, rollout or scale down, marks the pod Terminating. The pod is removed from the Service endpoints, so no new traffic arrives. SIGTERM is sent to PID 1, highlighted in yellow. A yellow question asks: does the app handle it? If yes, a black node says finish requests and exit 0, clean in a few seconds. If no, a white node says the signal is ignored and the pod waits out the 30 second grace period, then a grey node says SIGKILL, with open requests dropped.](../images/openshift-containerization/1796022943117-458975836.png)

*Handling SIGTERM is what turns a rollout from 200 dropped requests into zero.*

---

## 7. Deploying It Hardened

With a clean image, the Deployment can declare a tight security context. These settings match what the restricted-v2 SCC requires, so the pod is admitted without any special permission.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quiz-api
spec:
  replicas: 4
  selector:
    matchLabels:
      app: quiz-api
  template:
    metadata:
      labels:
        app: quiz-api
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: quiz-api
          image: quay.io/edu-demo/quiz-api:2.3.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
          securityContext:
            runAsNonRoot: true
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
          volumeMounts:
            - name: tmp
              mountPath: /tmp
      volumes:
        - name: tmp
          emptyDir:
            sizeLimit: 256Mi
```

*readOnlyRootFilesystem locks the image. The emptyDir gives the app one writable scratch folder.*

```bash
oc apply -f quiz-api.yaml
oc get pod -l app=quiz-api -o custom-columns=NAME:.metadata.name,SCC:.metadata.annotations.openshift\.io/scc,UID:.spec.containers[0].securityContext.runAsUser
```

```plaintext
NAME                        SCC             UID
quiz-api-6b8d9c7f4d-2xk9p   restricted-v2   1000650000
quiz-api-6b8d9c7f4d-8hwqz   restricted-v2   1000650000
quiz-api-6b8d9c7f4d-l5ntc   restricted-v2   1000650000
quiz-api-6b8d9c7f4d-wz7rd   restricted-v2   1000650000
```

The SCC annotation and the UID come from OpenShift itself, which proves the pods run under the default policy with an assigned user. Uploads moved out of the container to object storage, so nothing in the app needs to write except `/tmp`.

#### Pari's release checklist

1. Multi stage build on a UBI runtime image, with a `.containerignore`.
2. Numeric non root `USER`, files owned by group 0.
3. Exec form `CMD`, with a `SIGTERM` handler in the app.
4. Local run with `--user 1000650000:0` and a timed stop.
5. Image scanned in the pipeline before it is pushed.
6. Deployment with probes, limits and a restricted security context.

> 💡 **What changed**
> 
> The app code changed by about twenty lines: a signal handler and an upload path. The image changed completely. It became small, unprivileged, stateless and polite about shutting down, which is all a platform like OpenShift really asks for.

The board's team approved the release a week later. At the next morning rush, new pods were serving traffic within 25 seconds of the autoscaler asking for them, and the rollout that afternoon dropped zero requests.

---

## 8. Common Myths

**✅ Pros**

- Reality: a clean multi stage image is usually a fraction of the size and pulls far faster.
- Reality: OpenShift assigns a random UID, so the image must work with any user in group 0.
- Reality: PID 1 gets no default signal handling, so the app must handle SIGTERM itself.
- Reality: a minimal runtime image cuts the packages that scanners flag.

**❌ Cons**

- Myth: image size does not matter once it is in the registry.
- Myth: setting USER 1001 is enough for OpenShift.
- Myth: every process exits on SIGTERM by default, even in a container.
- Myth: a full OS base image is safer because it has more tools for debugging.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| CMD npm start | npm sits as PID 1, shutdown is slow or unclean | Run node directly in exec form |
| Shell form CMD | A shell becomes PID 1 and may not pass on signals | Use the JSON array form |
| COPY . . before installing packages | Every code change reinstalls all dependencies | Copy package files first, then the source |
| Writing into the app folder | EACCES under the random UID | Write to /tmp, a PVC or object storage |
| Shipping dev dependencies and compilers | Big image, more CVEs | Multi stage build and prune dev packages |
| Copying .env into the image | Secrets leak to anyone who pulls it | Add it to .containerignore and use Secrets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does an image run on Docker but fail on OpenShift? | Random UID with group 0, root only paths, low ports |
| How do you make an image work with any UID? | Group 0 ownership with group write, numeric USER, no root needs |
| Why use a multi stage build? | Build tools stay behind, smaller image, faster pulls, fewer CVEs |
| What happens when a pod is deleted? | Endpoints removed, SIGTERM, grace period, then SIGKILL |
| UBI or Alpine? | UBI is freely redistributable and supported on OpenShift; either works if it follows the rules |

#### A weak answer and a strong one

> I write a Dockerfile, build it and push it to the registry.

> I use a multi stage build: a UBI language image to build and a runtime only image to ship, with package files copied first for caching. The image runs as a numeric non root user with files owned by group 0, because OpenShift assigns a random UID. CMD is in exec form and the app handles SIGTERM. Before pushing, I run it locally with a random UID. That took our quiz API from 1.4 GB to 248 MB and stopped dropped requests on rollouts.

---

## 11. Try This Today

- **Pick an app:** any small Node, Python or Java app you have, or a hello world web server.
- **Write two stages:** build on a UBI language image, ship on its minimal or runtime variant, and add a `.containerignore`.
- **Test like OpenShift:** run it with `podman run --user 1000650000:0` and time `podman stop`.
- **Deploy for free:** push it to a free Quay.io or Docker Hub repo and deploy it in the free Developer Sandbox for Red Hat OpenShift with the security context from section 7.

---

## 12. Key Takeaways

- A good image is small, unprivileged, stateless and shuts down cleanly.
- OpenShift runs pods with a random UID in group 0, so writable paths need group 0 permissions.
- Multi stage builds on UBI runtime images keep build tools and dev packages out of production.
- Run the app as PID 1 in exec form and handle SIGTERM.
- Test locally with a random UID before the cluster tests it for you.
- Next up is **Stateful application migration**, which covers moving apps that keep real data, with PVCs, StatefulSets and careful cutovers.
