# React frontend + OpenShift backend

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-react-frontend-openshift-backend

Rudra was a full stack engineer on the digital team of an insurance broker in Gurugram. The team's React portal let about 600 field agents issue motor insurance policies from their phones, and it talked to a policy API. When the company moved both to OpenShift, Rudra built a separate frontend image for each environment, because the API address was baked in at build time through `VITE_API_URL`.

One Monday at 10 AM the production portal went out with the staging API address inside it. For 45 minutes agents issued 212 policies that landed in the staging database, and every one had to be entered again by hand. The same week, agents complained that links shared on WhatsApp, such as a link to one policy, showed a 404 page. Neither problem was in the React code. Both came from how the frontend was built, served and connected to the backend.

![Map of this topic. In the centre is React frontend plus OpenShift backend. Around it are six parts: three ways to connect, same host, an nginx proxy or CORS. nginx on UBI, which serves the React build. One host, two Routes, for / and /api. Build once, with config at runtime. The backend side, covering paths, headers and probes. And interview questions, what they really ask.](../images/openshift-react-frontend-openshift-backend/1796022971853-394114436.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Setup Means

> 💡 **In one line**
> 
> A React frontend with an OpenShift backend means the React app is compiled into static files served by a small web server pod, the API runs as its own Deployment, and the OpenShift router sends each browser request to the right one, ideally on the same hostname so the browser never needs CORS.

A React app built with Vite is not a server. `npm run build` produces `index.html`, a few JavaScript and CSS files with hashed names, and images. All of it runs in the user's browser. On OpenShift you serve these files from an nginx pod, and the browser calls your backend for data.

That gives you two Deployments, two Services and at least one Route. How you connect them decides whether you fight CORS errors, environment mix ups and 404s, or not.

---

## 2. Three Ways to Connect Frontend and Backend

| Pattern | How it works | Good | Watch out for |
|---|---|---|---|
| Same host, path based Routes | agents.example.in/ goes to nginx, /api goes to the API | No CORS, relative URLs, native OpenShift | Backend must serve under /api or use a rewrite annotation |
| nginx proxies /api | nginx forwards /api to the API Service inside the cluster | No CORS, API needs no Route of its own | nginx fails to start if the upstream name does not resolve |
| Separate hosts with CORS | app.example.in calls api.example.in | Teams deploy fully apart | Preflight requests, CORS config, cookies across sites |

Rudra picked the first pattern. The frontend calls `/api/policies`, a relative path, so the same build works in every environment and the staging address can never sneak in again.

---

## 3. Serving the React Build With nginx on UBI

The official `nginx` image from Docker Hub listens on port 80 and writes to folders owned by a fixed user. Under OpenShift's `restricted-v2` SCC the pod runs as a random UID, so it crashes with `bind() to 0.0.0.0:80 failed (13: Permission denied)`. Red Hat's `ubi9/nginx-124` image listens on 8080 and works with a random UID out of the box.

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-22:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci
COPY --chown=1001:0 . .
RUN npm run build

FROM registry.access.redhat.com/ubi9/nginx-124:1
COPY --from=build /opt/app-root/src/dist /opt/app-root/src
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
USER 1001
CMD ["nginx", "-g", "daemon off;"]
```

*Build the React app with Node.js, then copy only the dist folder into an nginx image.*

The final image holds only nginx and static files, with no Node.js and no node_modules. Rudra replaced the image's nginx.conf with a small one that keeps every writable path in `/tmp`.

```plaintext
worker_processes auto;
error_log /dev/stderr warn;
pid /tmp/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    access_log /dev/stdout;
    sendfile on;
    client_body_temp_path /tmp/client_temp;
    proxy_temp_path /tmp/proxy_temp;
    fastcgi_temp_path /tmp/fastcgi_temp;
    uwsgi_temp_path /tmp/uwsgi_temp;
    scgi_temp_path /tmp/scgi_temp;

    server {
        listen 8080;
        root /opt/app-root/src;

        location /assets/ {
            add_header Cache-Control "public, max-age=31536000, immutable";
        }

        location /runtime/ {
            add_header Cache-Control "no-store";
        }

        location = /index.html {
            add_header Cache-Control "no-cache";
        }

        location / {
            try_files $uri $uri/ /index.html;
        }
    }
}
```

*nginx.conf: logs to stdout and stderr, temp files in /tmp, SPA fallback and cache rules.*

---

## 4. SPA Routing and Caching

React Router handles paths like `/policies/MOT-2291` in the browser. When someone opens that link directly, the request reaches nginx, and there is no such file on disk. Without a fallback nginx returns 404, which is exactly what the agents saw. `try_files $uri $uri/ /index.html` serves index.html for any path that is not a real file, and React Router takes over from there.

- **/assets/:** Vite puts a content hash in every file name, like `index-B3kX9q2L.js`, so these can be cached for a year.
- **index.html:** must never be cached for long, or users keep loading old asset names after a release.
- **/runtime/:** holds the runtime config file, which should always be fetched fresh.

```bash
curl -sI https://agents.example.in/policies/MOT-2291
curl -sI https://agents.example.in/assets/index-B3kX9q2L.js | grep -i cache-control
```

*Check that a deep link returns index.html and that assets get long cache headers.*

Through the OpenShift router the output looks like this; dates, sizes and the cookie name will differ.

```plaintext
HTTP/1.1 200 OK
server: nginx/1.24.0
date: Mon, 30 Nov 2026 04:41:12 GMT
content-type: text/html
content-length: 612
cache-control: no-cache
set-cookie: 7a1c9e0b4d2f8a6e3b5c1d7f9e2a4b6c=1f2e3d4c5b6a; path=/; HttpOnly; Secure; SameSite=None

cache-control: public, max-age=31536000, immutable
```

The `set-cookie` line comes from the OpenShift HAProxy router, which adds a sticky session cookie by default. It is harmless for static files.

---

## 5. One Host, Two Routes

OpenShift lets two Routes share a hostname when they use different paths. The router sends each request to the Route with the longest matching path.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: agent-portal
spec:
  host: agents.example.in
  to:
    kind: Service
    name: agent-portal
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: policy-api
spec:
  host: agents.example.in
  path: /api
  to:
    kind: Service
    name: policy-api
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*routes.yaml: the same host, with /api going to the backend and everything else to nginx.*

![Request routing on one hostname. The browser opens agents.example.in and reaches the OpenShift router, highlighted in yellow, which matches the host and the path. Requests on path / go to the agent-portal Service, nginx with the React build, which returns static files such as index.html and assets. Requests on path /api go to the policy-api Service and its backend pods, which return JSON responses such as /api/policies. Both results are shown in black.](../images/openshift-react-frontend-openshift-backend/1796022972575-462797973.png)

*One hostname, two Routes. The browser sees a single origin, so there is no CORS.*

```bash
oc apply -f routes.yaml
oc get routes
```

```plaintext
route.route.openshift.io/agent-portal created
route.route.openshift.io/policy-api created
NAME           HOST/PORT           PATH   SERVICES       PORT   TERMINATION     WILDCARD
agent-portal   agents.example.in          agent-portal   http   edge/Redirect   None
policy-api     agents.example.in   /api   policy-api     http   edge/Redirect   None
```

> **Note**
> 
> Path based Routes work with edge and re-encrypt TLS, not passthrough, because the router has to read the HTTP path. Routes in different projects cannot claim the same host by default, so keep both in one project or ask the platform team.

---

## 6. Build Once, Configure at Runtime

Vite replaces `import.meta.env.VITE_*` values at build time. Anything set that way is frozen into the JavaScript, which is how a staging URL reached production. The fix is to build one image and give each environment its own small config file through a ConfigMap.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: agent-portal-config
data:
  config.json: |
    {
      "environment": "production",
      "apiBase": "/api",
      "showClaimsBeta": false
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: agent-portal
  labels:
    app: agent-portal
spec:
  replicas: 2
  selector:
    matchLabels:
      app: agent-portal
  template:
    metadata:
      labels:
        app: agent-portal
    spec:
      containers:
        - name: nginx
          image: image-registry.openshift-image-registry.svc:5000/prod/agent-portal:3.2.0
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /index.html
              port: http
            periodSeconds: 10
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
          volumeMounts:
            - name: runtime-config
              mountPath: /opt/app-root/src/runtime
              readOnly: true
      volumes:
        - name: runtime-config
          configMap:
            name: agent-portal-config
---
apiVersion: v1
kind: Service
metadata:
  name: agent-portal
spec:
  selector:
    app: agent-portal
  ports:
    - name: http
      port: 8080
      targetPort: http
```

*frontend.yaml: the ConfigMap is mounted as /runtime/config.json next to the React build.*

The React app loads this file before it renders anything.

```javascript
export async function loadConfig() {
  const res = await fetch("/runtime/config.json", { cache: "no-store" });
  if (!res.ok) {
    throw new Error(`config load failed: ${res.status}`);
  }
  return res.json();
}
```

*src/config.js: one fetch at startup, before the app renders.*

![Build once, deploy many, top to bottom. A Git commit on the main branch triggers npm run build inside the image build. That produces one image, agent-portal:3.2.0, highlighted in yellow. The same image goes to dev with its own ConfigMap, to staging with its own ConfigMap, and to prod with its own ConfigMap, shown in black.](../images/openshift-react-frontend-openshift-backend/1796022973286-482679177.png)

*The image never changes between environments. Only the ConfigMap does.*

> 💡 **Why this ends the mix ups**
> 
> When the image is identical everywhere, the only thing that differs is a ConfigMap that lives in that environment's project. A staging value cannot reach production unless someone puts it in the production project on purpose.

---

## 7. The Backend Side

- **Serve under /api:** the router does not strip the path, so the API receives `/api/policies`. Either mount routes under /api in the app or add the `haproxy.router.openshift.io/rewrite-target: /` annotation on the API Route.
- **Trust proxy headers:** TLS ends at the router, which adds `X-Forwarded-Proto` and `X-Forwarded-For`. Configure the backend framework to trust them so redirects and logs are correct.
- **Cookies:** with one host, a session cookie set by the API is a first party cookie for the React app. No SameSite workarounds needed.
- **CORS only if split:** if you ever use separate hosts, allow only the exact frontend origin, never `*` with credentials.
- **Probes on both sides:** nginx gets a readiness probe on `/index.html`; the API gets its own readiness and liveness endpoints.

---

## 8. Rudra's Release, Replayed Properly

1. **Remove VITE_API_URL** and call `/api` with relative paths everywhere.
2. **Move environment values** such as the environment name and feature flags into `config.json` in a ConfigMap per project.
3. **Build one image** per commit in the pipeline and promote the same tag from dev to staging to prod.
4. **Serve it from ubi9/nginx-124** on 8080 with the SPA fallback and cache headers.
5. **Create two Routes** on `agents.example.in`, one for / and one for /api.
6. **Test deep links and cache headers** with curl before announcing the release.

```bash
oc tag dev/agent-portal:3.2.0 prod/agent-portal:3.2.0
oc -n prod set image deployment/agent-portal nginx=image-registry.openshift-image-registry.svc:5000/prod/agent-portal:3.2.0
oc -n prod rollout status deployment/agent-portal
```

*Promote the exact image that passed testing into the prod project and roll it out.*

```plaintext
Tag agent-portal:3.2.0 set to dev/agent-portal@sha256:9c4e1f0b7a2d...
deployment.apps/agent-portal image updated
Waiting for deployment "agent-portal" rollout to finish: 1 of 2 updated replicas are available...
deployment "agent-portal" successfully rolled out
```

The next Monday release went out at 10 AM like before. This time every policy landed in production, WhatsApp links opened the right policy page, and the agents did not notice anything except that the portal loaded faster thanks to cached assets.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a React build is static files; a small nginx pod with 64 MiB of memory serves it well.
- Reality: one image with runtime config is safer than one image per environment.
- Reality: same host Routes remove CORS entirely for browser calls.
- Reality: Vite env values are public; anything in the bundle can be read by any user.

**❌ Cons**

- Myth: you need a Node.js server in production to serve a React app.
- Myth: building a separate image per environment is the normal way.
- Myth: every frontend and backend split needs CORS settings.
- Myth: VITE_ variables are a safe place for API keys and secrets.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Docker Hub nginx on port 80 | Permission denied under a random UID | Use ubi9/nginx-124 on 8080 |
| No try_files fallback | Deep links and refreshes return 404 | Fall back to /index.html |
| Caching index.html for a long time | Users load old asset names after a release | no-cache for index.html, long cache only for hashed assets |
| API URL baked into the build | Wrong environment in production | Relative /api paths plus runtime config |
| Running npm run dev in the pod | Slow, large and not meant for production | Serve the built dist folder with nginx |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you deploy a React app on OpenShift? | Multi stage build, nginx on 8080, SPA fallback, Service and Route |
| How do you avoid CORS? | Same host with path based Routes, or nginx proxying /api |
| How do you handle config per environment? | Build once, ConfigMap mounted as config.json, relative API paths |
| Why does refresh on a React route return 404? | No file on disk; add try_files fallback to index.html |
| How should caching work after a release? | Hashed assets cached long, index.html not cached |

#### A weak answer and a strong one

> I put the React app in a Docker image with npm start and set the API URL as an environment variable for each environment.

> I build the React app in a multi stage image and serve dist from ubi9/nginx-124 on 8080 with a try_files fallback. The API and frontend share one hostname through two Routes, / and /api, so there is no CORS and the frontend uses relative paths. Per environment values come from a ConfigMap mounted as config.json, so the same image is promoted from dev to prod. That stopped a staging API mix up we once had in production.

The strong answer explains why build time variables are risky and shows a clear promotion path for one image.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create a React app:** run `npm create vite@latest portal -- --template react`, add React Router and one page at `/items/:id`.
- **Serve it:** build an image with the Dockerfile and nginx.conf from section 3, deploy it and open `/items/42` directly to test the fallback.
- **Add an API:** deploy any small API that serves `/api/hello`, then create the two Routes from section 5 on the same host.
- **Change config without a rebuild:** edit the ConfigMap, wait about a minute for the mounted file to update, and reload the page to see the new value.

---

## 12. Key Takeaways

- A React build is static files; serve it from an nginx pod such as ubi9/nginx-124 on port 8080.
- Add a try_files fallback to index.html so deep links work, and cache only hashed assets for a long time.
- Put the frontend and API on one host with two path based Routes, so the browser needs no CORS.
- Build one image and supply per environment values through a ConfigMap mounted as config.json.
- Make the backend serve under /api and trust the router's X-Forwarded headers.
- Next up is **Microservices architecture**, which grows this two part setup into many services with clear boundaries, service to service traffic and independent releases.
