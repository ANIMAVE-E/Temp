# Path-Based Routing

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-path-based-routing

Kartik was the only platform engineer at a cloud kitchen startup in Pune that took around 9,000 orders a day. The product had three parts: a React storefront, a Spring Boot orders API and a small admin panel for the kitchen staff. Each one ran on Amazon EKS behind its own Service of type LoadBalancer, so the company paid for three AWS load balancers, roughly ₹5,400 a month, and juggled three DNS names: shop, api and admin.

The split names caused daily pain. Every API call from the storefront crossed to a different domain, so browsers sent CORS preflight requests that added about 120 ms to each checkout step. When finance asked why the AWS bill had a line for load balancers that nobody used directly, Kartik decided to put everything behind one address: `shop.example.com` for the store, `/api` for the API and `/admin` for the panel.

The first attempt went out on a Saturday morning. Within minutes, 40% of API calls returned 404, carts would not load, and Kartik rolled back after 18 tense minutes. The Ingress was routing correctly. The problem was a detail of path-based routing that nobody had explained, and this lesson walks through it.

![Map of this topic. At the top is the Path-Based Routing header. Below it are six parts: one host with many paths such as /, /api and /admin. The three pathTypes, Prefix, Exact and ImplementationSpecific. Who wins a match, the longest path with Exact first. Rewrites, for when apps expect /. Kartik's migration from three load balancers to one. And interview questions, what they really ask.](../images/kubernetes-path-based-routing/1796028694119-30662949.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Path-Based Routing Is

> 💡 **In one line**
> 
> Path-based routing is an Ingress feature that sends requests to different Services depending on the URL path, so /api can go to one set of Pods and / to another while users see a single domain and a single load balancer.

An Ingress object holds a list of **rules**. Each rule can name a host and a list of **paths**. Each path has three parts: the path string, a `pathType` that says how to compare it, and a `backend` that names a Service and port. The Ingress controller, such as an NGINX or Traefik based controller, turns this list into proxy configuration and does the actual routing.

Path-based routing is how most teams put a frontend, an API and small tools under one name. It saves money because many Services share one cloud load balancer, and it removes CORS trouble because the browser sees one origin.

> The Ingress does not care what your apps do. It only reads the path and picks a Service.

---

## 2. How a Request Finds Its Service

Follow one request for `shop.example.com/api/orders` through the cluster.

![Request flow from top to bottom. A browser asks for shop.example.com/api/orders. It reaches a cloud load balancer, the one public address. That forwards to the Ingress controller, highlighted in yellow, which reads the paths list. The controller sends / to web-svc on port 80, the React storefront. It sends /api to api-svc on port 8080, the Spring Boot orders API, highlighted in black. It sends /admin to admin-svc on port 3000, the internal admin panel.](../images/kubernetes-path-based-routing/1796028694934-752965310.png)

*One public address, one controller, and the path decides which Service gets the request.*

- **Load balancer:** the only public entry. On EKS it is usually a Network Load Balancer created for the controller's own Service.
- **Ingress controller:** Pods running a proxy. They watch Ingress objects through the API server and rebuild their routing table when a rule changes.
- **Service:** the stable name for a group of Pods. The controller usually sends traffic straight to the Pod IPs listed in the Service's EndpointSlices.
- **Pod:** your container, which receives the request with the original path unless something rewrites it.

That last point is the one that broke Kartik's Saturday release. Remember it for Section 6.

---

## 3. The Three pathType Values

Since `networking.k8s.io/v1`, every path must have a `pathType`. The API server rejects a path without one.

| pathType | How it matches | Example path | Matches | Does not match |
|---|---|---|---|---|
| Prefix | Splits the URL on / and compares whole segments | /api | /api, /api/, /api/orders | /apikeys, /API |
| Exact | The whole path must be identical, case sensitive | /healthz | /healthz | /healthz/, /healthz/live |
| ImplementationSpecific | The controller decides, often regex or plain string prefix | /api(/\|$)(.*) | Depends on the controller | Depends on the controller |

**Prefix** is the one you will use most. It works on path *segments*, not characters, so `/api` never catches `/apikeys`. A trailing slash in the rule is ignored, so `/api` and `/api/` behave the same.

**Exact** is for single endpoints like a health check or a webhook. **ImplementationSpecific** exists for controller extras such as regex. It is not portable, so a manifest using it may behave differently if you switch controllers.

> **Note**
> 
> Query strings are not part of the path. A rule for /search matches /search?q=biryani exactly as it matches /search.

---

## 4. How the Controller Picks a Winner

Several paths often match the same request. `/` as a Prefix matches everything, so it overlaps with every other rule. Kubernetes defines a clear order, and the position of a path in your YAML does not change it.

![Matching decision from top to bottom. A request path arrives, for example /api/orders. The controller asks which rules match, checking Exact and Prefix rules, highlighted in yellow. If several match, the longest path wins and a tie goes to Exact, also yellow. If exactly one matches, that rule's Service gets the request. If none match, the default backend answers, usually with a 404 page, shown in grey. The chosen Service then passes the request to a Pod, shown in black.](../images/kubernetes-path-based-routing/1796028695703-220961808.png)

*Longest matching path wins. On a tie in length, Exact beats Prefix.*

With Kartik's rules for `/`, `/api`, `/admin` and an Exact `/healthz`, here is where common requests land.

| Request path | Matching rules | Winner | Service |
|---|---|---|---|
| / | / (Prefix) | / | web-svc |
| /menu/thali | / (Prefix) | / | web-svc |
| /api/orders/77 | / and /api (Prefix) | /api, longer | api-svc |
| /admin | / and /admin (Prefix) | /admin, longer | admin-svc |
| /healthz | / (Prefix) and /healthz (Exact) | /healthz | api-svc |
| /healthz/ | / only, Exact does not match | / | web-svc |
| /administrator | / only, admin is not a full segment | / | web-svc |

---

## 5. Writing and Checking the Ingress

This is the Ingress Kartik shipped. The cluster still ran the community ingress-nginx controller, so the class is `nginx`.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: prod
spec:
  ingressClassName: nginx
  rules:
    - host: shop.example.com
      http:
        paths:
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
          - path: /admin
            pathType: Prefix
            backend:
              service:
                name: admin-svc
                port:
                  number: 3000
          - path: /healthz
            pathType: Exact
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
          - path: /
            pathType: Prefix
            backend:
              service:
                name: web-svc
                port:
                  number: 80
```

*shop-ingress.yaml: one host, four paths. The Services must live in the same namespace as the Ingress.*

```bash
kubectl apply -f shop-ingress.yaml
kubectl get ingress shop -n prod
kubectl describe ingress shop -n prod
```

*Apply it, then check the address and the resolved backends.*

On an EKS cluster the output looks like this; your names and IPs will differ.

```plaintext
ingress.networking.k8s.io/shop created
NAME   CLASS   HOSTS              ADDRESS                                                     PORTS   AGE
shop   nginx   shop.example.com   k8s-ingress-nginx-4b1f2c9e7a-1d2e3f4a5b6c7d8e.elb.ap-south-1.amazonaws.com   80      35s

Name:             shop
Labels:           <none>
Namespace:        prod
Address:          k8s-ingress-nginx-4b1f2c9e7a-1d2e3f4a5b6c7d8e.elb.ap-south-1.amazonaws.com
Ingress Class:    nginx
Default backend:  <default>
Rules:
  Host              Path  Backends
  ----              ----  --------
  shop.example.com
                    /api       api-svc:8080 (10.0.21.14:8080,10.0.34.9:8080)
                    /admin     admin-svc:3000 (10.0.22.31:3000)
                    /healthz   api-svc:8080 (10.0.21.14:8080,10.0.34.9:8080)
                    /          web-svc:80 (10.0.21.40:80,10.0.33.12:80)
Annotations:        <none>
Events:
  Type    Reason  Age   From                      Message
  ----    ------  ----  ----                      -------
  Normal  Sync    34s   nginx-ingress-controller  Scheduled for sync
```

Read the Backends column first. Pod IPs in brackets mean the Service has ready endpoints. If you see `<error: services "api-svc" not found>`, the Service name or namespace is wrong.

#### Testing every path in one go

Each of Kartik's apps sets a response header `x-app` with its own name, so a small loop shows exactly who answered.

```bash
for p in / /menu /api/orders /admin/login /healthz /healthz/ /apikeys /API/orders; do
  printf '%-14s ' "$p"
  curl -s -o /dev/null -w '%{http_code} %header{x-app}\n' "https://shop.example.com$p"
done
```

*Needs curl 7.84 or newer for %header{}.*

```plaintext
/              200 web
/menu          200 web
/api/orders    404 api
/admin/login   200 admin
/healthz       200 api
/healthz/      200 web
/apikeys       200 web
/API/orders    200 web
```

Every request reached the right Service. Yet `/api/orders` returned 404 *from the API itself*. That was the Saturday outage.

---

## 6. The Prefix Problem and Rewrites

The Ingress passes the full path to the Pod. Kartik's Spring Boot API had routes like `/orders`, not `/api/orders`, so it answered 404 to every proxied call. There are three ways to fix this, from most to least portable.

#### Option 1: let the app serve its own prefix

In Spring Boot, set `server.servlet.context-path=/api`. In Express, mount the router on `/api`. Nothing in the Ingress changes and it works with every controller. This is usually the best fix.

#### Option 2: rewrite with ingress-nginx annotations

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-rewrite
  namespace: prod
  annotations:
    nginx.ingress.kubernetes.io/use-regex: "true"
    nginx.ingress.kubernetes.io/rewrite-target: /$2
spec:
  ingressClassName: nginx
  rules:
    - host: shop.example.com
      http:
        paths:
          - path: /api(/|$)(.*)
            pathType: ImplementationSpecific
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
```

*The second capture group (.*) becomes the new path, so /api/orders reaches the Pod as /orders.*

Two cautions. Once regex is on for a host, ingress-nginx treats every path of that host as a case insensitive regex, which can change matches in other Ingresses. And the community ingress-nginx project was retired in March 2026 and no longer gets fixes, so new clusters usually choose a different controller or the Gateway API.

#### Option 3: strip the prefix in Traefik

```yaml
apiVersion: traefik.io/v1alpha1
kind: Middleware
metadata:
  name: strip-api
  namespace: prod
spec:
  stripPrefix:
    prefixes:
      - /api
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-strip
  namespace: prod
  annotations:
    traefik.ingress.kubernetes.io/router.middlewares: prod-strip-api@kubernetescrd
spec:
  ingressClassName: traefik
  rules:
    - http:
        paths:
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
```

*Traefik keeps a normal Prefix path and strips /api with a Middleware. The annotation format is namespace-name@kubernetescrd.*

> 💡 **Why Option 1 wins**
> 
> Rewrites live in controller specific annotations or custom resources. When the team changes controllers, every rewrite must be translated by hand. A prefix the app serves itself moves with the app and never needs translating.

---

## 7. Kartik's Migration, Done Properly

Two weeks later Kartik tried again, this time with a plan.

1. **Fix the app first:** the API team set `server.servlet.context-path=/api` and shipped it while the old api domain still worked.
2. **Write the Ingress:** Prefix rules for `/`, `/api` and `/admin`, plus an Exact `/healthz`.
3. **Check the backends:** `kubectl describe ingress shop -n prod` showed Pod IPs for all three Services.
4. **Test before DNS:** run the curl loop with `--resolve shop.example.com:443:<lb-ip>` so real users were not affected.
5. **Switch the frontend:** API calls moved from the api domain to the relative path `/api`, and the CORS preflights vanished.
6. **Remove the extra load balancers:** changed api-svc and admin-svc to type ClusterIP, which deleted two AWS load balancers.

The second release took 11 minutes with zero errors. Checkout got about 120 ms faster per step, and the load balancer line on the AWS bill dropped from ₹5,400 to about ₹1,800 a month.

---

## 8. Common Myths

**✅ Pros**

- Reality: Prefix compares whole segments, so /api never matches /apikeys.
- Reality: for Prefix and Exact the longest match wins, wherever the path sits in the YAML.
- Reality: the Pod receives the full original path unless a rewrite changes it.
- Reality: Prefix and Exact behave the same on every conformant controller.

**❌ Cons**

- Myth: Prefix is a simple string match, so /api catches /apikeys too.
- Myth: rules are checked top to bottom, so / must always go last.
- Myth: the Ingress strips the matched prefix before calling the app.
- Myth: path matching works differently on every controller.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming the prefix is stripped | The app gets /api/orders and returns 404 | Serve the prefix in the app or add a rewrite |
| Using Exact for a whole API | /api/orders falls through to the / rule | Use Prefix for families of routes |
| Mixing regex and plain paths on one host | ingress-nginx turns all of them into regex | Keep regex Ingresses on a separate host or avoid them |
| Backend Service in another namespace | describe shows services not found | Create the Ingress in the Service's namespace |
| Testing only the happy path | /healthz/ quietly hits the storefront | Test trailing slashes and similar names too |

---

## 10. Interview Questions on This Topic

Ingress questions come up in most Kubernetes rounds, and path matching is where interviewers separate reading from doing.

| Question | What a strong answer includes |
|---|---|
| What pathTypes exist? | Prefix, Exact, ImplementationSpecific, and that only the first two are portable |
| Does /api match /apikeys? | No, Prefix matches whole path segments |
| Two rules match. Which wins? | Longest path, then Exact over Prefix on a tie |
| App returns 404 behind Ingress but works directly. Why? | The full path is forwarded; fix with app context path or a rewrite |
| Why use paths instead of many LoadBalancers? | One load balancer, lower cost, one origin with no CORS |

#### A weak answer and a strong one

> Path-based routing means the Ingress sends different URLs to different services.

> An Ingress rule lists paths, each with a pathType and a backend Service. Prefix compares whole segments, Exact needs an identical path, and when several match the longest one wins, with Exact winning a tie. The full path still reaches the Pod, so I once fixed a wave of 404s by setting the API's context path to /api instead of adding controller specific rewrites.

The strong answer explains the matching rules, names the most common production trap and shows real experience with it.

---

## 11. Try This Today

Build the same routing on your laptop for free in about 30 minutes using k3d, which runs k3s in Docker and ships Traefik as its Ingress controller.

- **Create a cluster:** `k3d cluster create lab -p "8080:80@loadbalancer"` so port 8080 on your laptop reaches Traefik.
- **Run two apps:** `kubectl create deployment web --image=nginx` and `kubectl create deployment api --image=hashicorp/http-echo -- /http-echo -text=api -listen=:5678`, then expose them with `kubectl expose deployment web --port=80` and `kubectl expose deployment api --port=5678`.
- **Write the Ingress:** use the shop example without the host line, set `ingressClassName: traefik`, point / to web on port 80 and /api to api on port 5678.
- **Test:** `curl localhost:8080/api/anything` should print api, while `curl localhost:8080/apikeys` should return a 404 page from nginx, because apikeys is not inside the /api segment.
- **Clean up:** `k3d cluster delete lab`.

---

## 12. Key Takeaways

- Path-based routing sends different URL paths on one host to different Services through one load balancer.
- Every path needs a pathType: Prefix for families of routes, Exact for single endpoints, ImplementationSpecific only for controller extras.
- Prefix matches whole segments, and the longest matching path wins, with Exact beating Prefix on a tie.
- The Pod receives the full path, so serve the prefix in the app or use a controller rewrite.
- Test trailing slashes, similar names and case before moving DNS.
- Next up is **Host-Based Routing**, which routes by domain name so api.example.com and shop.example.com can share one Ingress controller.
