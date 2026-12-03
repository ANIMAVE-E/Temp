# Node.js on OpenShift

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-node-js-on-openshift

Ishaan was a backend engineer at an online test prep company in Pune. Their Express API served mock exams, and on Sunday mornings about 40,000 students logged in at the same time for the weekly full length test. For three years the API had run with PM2 on two virtual machines. Then the company moved everything to an OpenShift cluster run by a small platform team, and Ishaan was asked to move the API over in one sprint.

The first deploy crashed straight away. The pod went into CrashLoopBackOff with `EACCES: permission denied` because the old Dockerfile wrote log files into a folder owned by a fixed user. After a quick fix it ran, but the next Sunday every rollout dropped requests. About 3% of answer submissions failed with 503 errors for roughly 20 seconds each time a new version went out, and 1,100 students raised tickets saying their answers were lost. Nothing was wrong with the code. The app simply did not follow the rules OpenShift expects a Node.js container to follow.

![Map of this topic. In the centre is Node.js on OpenShift. Around it are six parts: two ways to build, S2I or your own Dockerfile. UBI Node.js images, port 8080 and user 1001. Random user IDs, the restricted-v2 rule. Probes and shutdown, so no requests are dropped. Memory and scaling, heap size, replicas and the HPA. And interview questions, what they really ask.](../images/openshift-node-js-on-openshift/1796022588874-829454979.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Node.js on OpenShift Means

> 💡 **In one line**
> 
> Running Node.js on OpenShift means packaging your app into a container image, usually built on Red Hat's UBI Node.js image, and running it as pods that listen on port 8080, run as a random non root user, report health through probes and shut down cleanly when OpenShift asks them to.

OpenShift is Kubernetes with extra pieces on top: a built in image registry, BuildConfigs, ImageStreams, Routes and stricter security defaults. A Node.js app does not need to know much about any of this. It needs to behave like a well mannered container: read its config from environment variables, write logs to stdout, listen on the port it is given and exit quickly on SIGTERM.

Red Hat publishes Node.js images based on the **Universal Base Image** (UBI), for example `registry.access.redhat.com/ubi9/nodejs-22` and a smaller `ubi9/nodejs-22-minimal`. They are free to use and redistribute, they run as user 1001 by default, they expose port 8080 and they keep the app in `/opt/app-root/src`.

---

## 2. Two Ways to Build: S2I or Your Own Dockerfile

OpenShift can build the image for you from source code, or you can bring your own Dockerfile. Both end with an image in a registry and a Deployment that runs it.

|  | Source to Image (S2I) | Your own Dockerfile |
|---|---|---|
| What you provide | A Git repo with package.json | A Git repo with a Dockerfile |
| Who decides the build steps | The builder image scripts | You, line by line |
| Default start command | npm run start (change with NPM_RUN) | Whatever CMD you write |
| Multi stage builds, small images | Not by default | Yes, full control |
| Works outside OpenShift | Needs the s2i tool | Any docker or podman build |
| Best for | Quick starts, standard Express apps | Production apps with a build step |

With S2I, OpenShift clones the repo, runs the builder image's *assemble* script to install dependencies, pushes the result to an ImageStream and the Deployment rolls out the new image.

![S2I build flow in two rows. First row: the Git repo with package.json and code, then the BuildConfig using the nodejs:22-ubi9 builder, then the assemble step that runs npm install, highlighted in yellow. Second row: the ImageStream tag exam-api:latest, then the rollout started by an image trigger, then the pods that run npm start on port 8080, shown in black.](../images/openshift-node-js-on-openshift/1796022589693-926702555.png)

*S2I turns a Git repo into running pods without a Dockerfile.*

---

## 3. Building With S2I

The `openshift` namespace ships an ImageStream called `nodejs` with tags for each supported version. The `~` in the command means "build this source with that builder".

```bash
oc new-project exam-prep
oc new-app nodejs:22-ubi9~https://github.com/example/exam-api.git --name=exam-api
oc logs -f buildconfig/exam-api
```

*Create a project, then build the repo with the Node.js 22 builder and follow the build log.*

On an OpenShift 4.18 cluster the `oc new-app` output looks like this, trimmed; your image IDs will differ.

```plaintext
--> Found image 4c1d2e8 (2 weeks old) in image stream "openshift/nodejs" under tag "22-ubi9" for "nodejs:22-ubi9"

    * A source build using source code from https://github.com/example/exam-api.git will be created
      * The resulting image will be pushed to image stream tag "exam-api:latest"

--> Creating resources ...
    imagestream.image.openshift.io "exam-api" created
    buildconfig.build.openshift.io "exam-api" created
    deployment.apps "exam-api" created
    service "exam-api" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/exam-api' to track its progress.
```

The builder image reads a few environment variables. The useful ones are `NPM_RUN` to pick a different script from package.json, `NODE_ENV` (production by default) and `NPM_MIRROR` to point npm at an internal registry such as Nexus or Artifactory.

```bash
oc set env buildconfig/exam-api NPM_MIRROR=https://nexus.internal.example.com/repository/npm/
oc set env deployment/exam-api NPM_RUN=start:prod
oc start-build exam-api --follow
oc create route edge exam-api --service=exam-api --insecure-policy=Redirect
```

*Use an internal npm mirror, run a custom start script, rebuild and expose the app over HTTPS.*

---

## 4. A Production Dockerfile on UBI

Ishaan's API was written in TypeScript, so it needed a build step and the dev dependencies only during the build. A multi stage Dockerfile keeps the final image small and free of compilers and test tools.

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-22:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci
COPY --chown=1001:0 . .
RUN npm run build && npm prune --omit=dev

FROM registry.access.redhat.com/ubi9/nodejs-22-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build --chown=1001:0 /opt/app-root/src/package.json ./
COPY --from=build --chown=1001:0 /opt/app-root/src/node_modules ./node_modules
COPY --from=build --chown=1001:0 /opt/app-root/src/dist ./dist
ENV NODE_ENV=production PORT=8080
EXPOSE 8080
USER 1001
CMD ["node", "dist/server.js"]
```

*Build with the full image, run on the minimal one. Files belong to group 0 so a random user can read them.*

- **npm ci:** installs exactly what package-lock.json says, so every build gets the same versions.
- **npm prune --omit=dev:** removes TypeScript, Jest and other dev tools before copying node_modules forward.
- **--chown=1001:0:** owner 1001, group root. Group 0 matters on OpenShift, as the next section explains.
- **CMD with node directly:** makes node the main process, so your code receives SIGTERM itself with no npm process in between.

```bash
hadolint Dockerfile
podman build -t exam-api:1.4.2 .
podman run --rm -p 8080:8080 --user 1000680000:0 exam-api:1.4.2
```

*Lint, build and test locally with a random looking UID, the same way OpenShift will run it.*

---

## 5. The Random User ID Rule

By default OpenShift runs pods under the `restricted-v2` Security Context Constraint. It ignores the USER in your image and picks a UID from a range assigned to the project, something like 1000680000. The group is always 0. This is why Ishaan's first image crashed: it was built from a Docker Hub image, ran as a fixed `node` user, and wrote logs into a folder only that user owned.

```bash
oc logs deployment/exam-api
oc exec deployment/exam-api -- id
```

*Read the crash, then check which user the container really runs as.*

```plaintext
Error: EACCES: permission denied, open '/home/node/app/logs/app.log'
    at Object.openSync (node:fs:573:18)

uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

The fix has two parts. First, stop writing log files at all. Log to stdout and let the cluster's logging stack collect it. Second, if the app truly needs a writable folder, mount an `emptyDir` volume there or make the folder group writable for group 0 at build time with `chgrp -R 0 dir && chmod -R g=u dir`.

> **Note**
> 
> Never ask the platform team for the anyuid SCC just to get past a permission error. It weakens security for the whole namespace, and the real fix is almost always a two line change in the Dockerfile or the app.

---

## 6. Deployment, Probes and Resources

Here is the Deployment Ishaan ended up with. It runs three replicas, never takes a pod away before a new one is ready, and gives the router time to stop sending traffic before node shuts down.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
  labels:
    app: exam-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: exam-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: exam-api
          image: image-registry.openshift-image-registry.svc:5000/exam-prep/exam-api:1.4.2
          ports:
            - name: http
              containerPort: 8080
              protocol: TCP
          env:
            - name: NODE_OPTIONS
              value: --max-old-space-size=384
            - name: MONGO_URL
              valueFrom:
                secretKeyRef:
                  name: exam-api-secrets
                  key: MONGO_URL
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /ready
              port: http
            periodSeconds: 5
            failureThreshold: 2
          livenessProbe:
            httpGet:
              path: /healthz
              port: http
            initialDelaySeconds: 10
            periodSeconds: 10
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sleep", "5"]
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*deployment.yaml: rolling update with zero unavailable pods, two probes, a heap limit and a preStop pause.*

| Setting | Why a Node.js app needs it |
|---|---|
| readinessProbe on /ready | No traffic reaches a pod until Express is listening and the DB is connected |
| livenessProbe on /healthz | Restarts a pod whose event loop is stuck for 30 seconds |
| --max-old-space-size=384 | Keeps the V8 heap below the 512Mi limit, leaving room for buffers and native memory |
| memory limit, no CPU limit | Avoids OOM surprises and CPU throttling of the single threaded event loop |
| maxUnavailable: 0 | Old pods stay until new ones pass readiness |
| preStop sleep 5 | Gives the router and Service time to drop the pod before SIGTERM |

If the heap is left to grow past the limit, the kernel kills the container. `oc describe pod` then shows `Last State: Terminated, Reason: OOMKilled, Exit Code: 137`, which is the clue to tune the heap or raise the limit.

---

## 7. Graceful Shutdown in the App

Probes and preStop only work if the app cooperates. When SIGTERM arrives, the app should fail its readiness check, stop accepting new connections, let current requests finish and exit.

```javascript
const express = require("express");

const app = express();
let ready = true;

app.get("/healthz", (req, res) => res.send("ok"));
app.get("/ready", (req, res) => (ready ? res.send("ready") : res.status(503).send("draining")));

const port = Number(process.env.PORT) || 8080;
const server = app.listen(port, "0.0.0.0", () => console.log(`exam-api listening on ${port}`));

process.on("SIGTERM", () => {
  ready = false;
  console.log("SIGTERM received, draining connections");
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(1), 20000).unref();
});
```

*server.js: health endpoints and a SIGTERM handler with a 20 second safety timer.*

On Node.js 19 and later, `server.close()` also closes idle keep alive connections, so the process exits as soon as active requests are done. The 20 second timer is a safety net that still fits inside the 30 second grace period.

![Pod shutdown flow in two rows. First row: the old pod is marked Terminating, then the pod is removed from the Service endpoints and the router, then the preStop hook sleeps 5 seconds, highlighted in yellow. Second row: SIGTERM reaches node and the ready endpoint returns 503, highlighted in yellow, then server.close lets current requests finish, then the process exits 0 within the 30 second grace period, shown in black.](../images/openshift-node-js-on-openshift/1796022590426-695060674.png)

*The order of events when OpenShift replaces a Node.js pod during a rollout.*

> 💡 **Why the 503s happened**
> 
> Ishaan's old app had no SIGTERM handler and no preStop pause. Node died the moment SIGTERM arrived, while the router was still sending it new requests for a few seconds. The code was fine. The shutdown was not.

---

## 8. Ishaan's Rollout, Replayed Properly

1. **Rebuild the image** on `ubi9/nodejs-22-minimal` with files owned by group 0 and node as the main process.
2. **Log to stdout only**, so the random UID never needs a writable log folder.
3. **Add /healthz and /ready** plus the SIGTERM handler, and test locally with `podman stop`, which sends SIGTERM.
4. **Apply the Deployment** with probes, `maxUnavailable: 0`, the preStop sleep and a 384 MB heap.
5. **Scale on CPU** for Sunday traffic: `oc autoscale deployment/exam-api --min=3 --max=10 --cpu-percent=70`.
6. **Prove it under load**: run a k6 test at 2,000 requests per second and trigger `oc rollout restart deployment/exam-api` in the middle.

```bash
oc apply -f deployment.yaml
oc rollout restart deployment/exam-api
oc rollout status deployment/exam-api
oc get hpa exam-api
```

*Apply, restart during load and watch the rollout and the autoscaler.*

Example output from the cluster during the load test; your pod counts will differ.

```plaintext
deployment.apps/exam-api configured
deployment.apps/exam-api restarted
Waiting for deployment "exam-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "exam-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "exam-api" rollout to finish: 1 old replicas are pending termination...
deployment "exam-api" successfully rolled out
NAME       REFERENCE             TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
exam-api   Deployment/exam-api   cpu: 58%/70%   3         10        5          6m
```

The k6 report showed zero failed requests across the restart. The next Sunday, Ishaan shipped a fix at 11 AM in the middle of the mock test with 40,000 students online, and not a single ticket came in.

Ishaan also dropped PM2 cluster mode. On OpenShift you run one node process per pod and scale with replicas, so probes and the HPA see each process directly.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: one node process per pod, scaled with replicas, is simpler and easier to monitor than PM2 cluster mode.
- Reality: UBI Node.js images are free to pull and redistribute, even outside OpenShift.
- Reality: OpenShift ignores the USER line under restricted-v2 and picks a random UID, so plan for it.
- Reality: a few lines of SIGTERM handling remove most rollout errors.

**❌ Cons**

- Myth: you need PM2 inside the container to use all CPU cores.
- Myth: Red Hat images need a paid subscription to use.
- Myth: setting USER 1001 in the Dockerfile fixes every permission error.
- Myth: rolling updates are zero downtime without any work in the app.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Listening on port 3000 or on localhost | Service and Route get connection refused | Listen on 0.0.0.0 and the PORT env, default 8080 |
| Writing log files inside the container | EACCES under a random UID, and logs vanish with the pod | Log to stdout as JSON lines |
| CMD npm start with no SIGTERM handler | Requests drop on every rollout | Run node directly and drain on SIGTERM |
| No heap setting with a tight memory limit | Pods get OOMKilled under load | Set NODE_OPTIONS=--max-old-space-size to about 75% of the limit |
| Same endpoint for liveness and readiness that checks the DB | A DB blip restarts every pod at once | Liveness checks the process, readiness checks dependencies |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you deploy a Node.js app on OpenShift? | S2I with nodejs builder or a UBI based Dockerfile, Deployment, Service, Route |
| Why does my image work in Docker but fail on OpenShift? | restricted-v2 SCC, random UID, group 0 permissions, port 8080 |
| How do you get zero downtime rollouts? | Readiness probe, maxUnavailable 0, preStop pause, SIGTERM handler |
| How do you size memory for Node.js? | Memory limit, --max-old-space-size below it, watch for OOMKilled exit 137 |
| PM2 cluster mode or replicas? | One process per pod, scale with replicas and HPA |

#### A weak answer and a strong one

> I would write a Dockerfile with npm start, push it and run oc new-app. OpenShift handles the rest.

> I build on ubi9/nodejs-22 with files owned by group 0, because restricted-v2 runs the pod as a random UID. Node runs as the main process on port 8080 and logs to stdout. The Deployment has separate liveness and readiness probes, maxUnavailable 0, a short preStop sleep and a heap limit under the memory limit. In my last migration that took our rollout errors from about 3% to zero.

The strong answer names the exact OpenShift rule that breaks most Node.js images and ties every setting to a result.

---

## 11. Try This Today

You can do all of this for free on the Developer Sandbox for Red Hat OpenShift, or on your own machine with OpenShift Local.

- **Build with S2I:** run `oc new-app nodejs:22-ubi9~https://github.com/sclorg/nodejs-ex.git --name=hello` and watch the build log.
- **Expose it:** run `oc create route edge hello --service=hello` and open the URL.
- **Check the user:** run `oc exec deployment/hello -- id` and note the random UID and group 0.
- **Break and fix shutdown:** add the SIGTERM handler from section 7 to a small Express app, run `oc rollout restart` while a loop of curl requests runs, and compare errors before and after.

---

## 12. Key Takeaways

- Build Node.js images on UBI, either with S2I or a multi stage Dockerfile on ubi9/nodejs-22.
- OpenShift runs pods as a random UID in group 0, so files must be group readable and logs go to stdout.
- Listen on 0.0.0.0:8080, run node as the main process and drain connections on SIGTERM.
- Use separate liveness and readiness probes, maxUnavailable 0 and a short preStop pause for clean rollouts.
- Keep the V8 heap below the memory limit and scale with replicas, not PM2 cluster mode.
- Next up is **Python applications**, which applies the same rules to Flask, Django and FastAPI apps with Gunicorn and Uvicorn on OpenShift.
