# Default Backend

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-default-backend

Saanvi was the only platform engineer at a direct to consumer ethnic wear brand in Jaipur. The shop ran on a small Kubernetes cluster in the AWS Mumbai region, with the ingress-nginx controller in front of about a dozen services. Two days before Diwali, marketing sent an SMS to 3.2 lakh customers with a link to `shop.example.com/sale/diwali-24`. The problem was that the frontend team had renamed that page to `/offers/diwali` the week before.

Every click landed on a plain white page that said *404 Not Found* and, under a thin line, the word *nginx*. No logo, no link back to the shop, nothing. In the first hour 41,000 people opened the link, and almost all of them closed the tab. The marketing head estimated about ₹6 lakh in lost orders that evening. Worse, the on call dashboard showed nothing wrong, because every app Service was healthy. The requests were never reaching any app at all.

Saanvi had to answer one question fast: where does a request go when it matches no Ingress rule, and how do you control what the user sees? That place is called the **default backend**, and this topic is all about it.

![Map of this topic. At the top is a black header node, Default Backend, pointing to a dashed box with six parts. What it is, the catch all for no match. Two levels, Ingress and controller. The YAML, spec.defaultBackend. A real 404 page, the status code matters. Saanvi's fix, the Diwali link that broke. And interview questions, what they really ask.](../images/kubernetes-default-backend/1796028698689-372519435.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Default Backend Is

> 💡 **In one line**
> 
> A default backend is the Service that receives every HTTP request an Ingress controller cannot match to any host and path rule, so unmatched traffic still gets a clear, controlled response instead of a bare error.

An Ingress controller reads all Ingress objects in the cluster and builds one big routing table out of them. Most requests match a rule: a host such as `shop.example.com` and a path such as `/api`. Some never will. A customer types a wrong URL, an old link points to a page that moved, a bot scans for `/wp-admin`, or someone points a random domain at your load balancer IP.

Those requests have already crossed DNS, the cloud load balancer and the controller. Something has to answer them. If you do nothing, the controller answers with its own built in page. If you configure a default backend, your own Service answers instead.

> Unmatched traffic is not an edge case. On a public site it is a steady stream, and the default backend decides how it is treated.

---

## 2. The Two Levels: Ingress and Controller

There are two places where a default backend can be set, and they cover different situations.

| Level | Where you set it | What it catches | Who usually owns it |
|---|---|---|---|
| Per Ingress | `spec.defaultBackend` in the Ingress | Requests for that Ingress that match no path; with no rules, every request that reaches it | The application team |
| Controller wide | Controller setting, for ingress-nginx the `--default-backend-service` flag | Requests that match no Ingress anywhere, such as unknown hosts | The platform team |
| Built in | Nothing to set | Anything left over when neither of the above exists | The controller itself |

The Kubernetes API defines only the first one. The Kubernetes docs say that when `defaultBackend` is not set, handling of unmatched requests is up to the controller. That is why the exact behaviour can differ between ingress-nginx, Traefik, HAProxy and cloud controllers, and why you should always test it with `curl`.

> **Note**
> 
> The community ingress-nginx controller was retired in March 2026 and no longer gets releases or security fixes. Existing installs keep working, and many clusters in India still run it, so this lesson uses it for examples. New clusters should pick a maintained controller or the Gateway API, where the same idea exists in a different form.

---

## 3. How a Request Finds Its Way

Here is the decision a controller like ingress-nginx makes for each request.

![Decision flow for one request from top to bottom. Request arrives with a Host header and path. First check, highlighted in yellow: does the host match a rule, for example shop.example.com. If no, the request goes to the catch all Ingress that has no rules and only a defaultBackend. If yes, second yellow check: does the path match a rule such as /api, /offers or exact /. If yes, it goes to the app Service in black for a normal response. If no, it goes to the Ingress defaultBackend, not-found-page port 80. Both the catch all Ingress and the Ingress defaultBackend end at the black node, branded 404 page with status 404 and useful links.](../images/kubernetes-default-backend/1796028699342-909007318.png)

*Two different misses, a wrong host and a wrong path, both end at the same page when you set it up well.*

Saanvi's Diwali link was the second kind of miss. The host `shop.example.com` matched, but no rule covered `/sale/diwali-24`, so the request fell through to the fallback.

---

## 4. Seeing the Fallback in Action

Before changing anything, Saanvi reproduced the problem. The outputs below are from a test cluster with ingress-nginx; your IPs and dates will differ.

```bash
kubectl get ingress -n shop
kubectl describe ingress shop -n shop | grep -i 'default backend'
```

*List the Ingress objects, then check whether the shop Ingress has its own default backend.*

```plaintext
NAME   CLASS   HOSTS              ADDRESS        PORTS   AGE
shop   nginx   shop.example.com   203.0.113.25   80      41d
Default backend:  <default>
```

`<default>` means the Ingress sets nothing, so the controller decides. Now send the broken URL with the right Host header:

```bash
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: shop.example.com' http://203.0.113.25/sale/diwali-24
curl -s -H 'Host: shop.example.com' http://203.0.113.25/sale/diwali-24
```

*The first command prints only the status code, the second prints the body.*

```plaintext
404
<html>
<head><title>404 Not Found</title></head>
<body>
<center><h1>404 Not Found</h1></center>
<hr><center>nginx</center>
</body>
</html>
```

That is the exact page 41,000 customers saw. The status code is right, but the page does nothing to keep the customer.

---

## 5. Building a Proper Not Found Service

A default backend is just a normal Service with Pods behind it. Saanvi used a tiny unprivileged nginx container that serves a branded page. The key detail is that it must return status **404**, not 200.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: not-found-page
  namespace: shop
data:
  default.conf: |
    server {
      listen 8080;
      root /usr/share/nginx/html;
      location = /healthz {
        access_log off;
        return 200 "ok\n";
      }
      location = /404.html {
        internal;
      }
      location / {
        return 404;
      }
      error_page 404 /404.html;
    }
  404.html: |
    <!doctype html>
    <html><head><title>Page not found</title></head>
    <body><h1>We could not find that page</h1>
    <p>The Diwali offers are now at <a href="/offers/diwali">/offers/diwali</a>.</p>
    <p><a href="/">Go to the home page</a></p></body></html>
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: not-found-page
  namespace: shop
spec:
  replicas: 2
  selector:
    matchLabels:
      app: not-found-page
  template:
    metadata:
      labels:
        app: not-found-page
    spec:
      containers:
        - name: nginx
          image: nginxinc/nginx-unprivileged:1.27-alpine
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 10m
              memory: 16Mi
            limits:
              memory: 32Mi
          volumeMounts:
            - name: conf
              mountPath: /etc/nginx/conf.d
            - name: html
              mountPath: /usr/share/nginx/html
      volumes:
        - name: conf
          configMap:
            name: not-found-page
            items:
              - key: default.conf
                path: default.conf
        - name: html
          configMap:
            name: not-found-page
            items:
              - key: 404.html
                path: 404.html
---
apiVersion: v1
kind: Service
metadata:
  name: not-found-page
  namespace: shop
spec:
  selector:
    app: not-found-page
  ports:
    - port: 80
      targetPort: 8080
```

*A ConfigMap holds the nginx config and the HTML. The Deployment mounts both. The Service exposes port 80 and sends traffic to 8080 in the Pod.*

- **location /:** `return 404` for every path, because a default backend only ever handles pages that do not exist.
- **error_page 404 /404.html:** replaces nginx's plain error body with your HTML while keeping the 404 status.
- **location = /404.html:** marked `internal` so nobody can load it directly and get a 200.
- **/healthz:** returns 200 so the readiness probe and the controller know the Pod is alive.
- **Two replicas:** this page is now on the path of real customers, so one Pod restart should not take it down.

![Flow inside the not found service, in two rows. Top row: the Ingress controller finds no rule matched, sends the request to the Service not-found-page on port 80, which forwards to the Pod running nginx on port 8080, highlighted in yellow. Bottom row: inside nginx, location / returns 404, highlighted in yellow, then error_page serves 404.html, and the browser receives the branded page with status 404, shown in black.](../images/kubernetes-default-backend/1796028700017-877280156.png)

*The page looks friendly, but the status code stays honest.*

> 💡 **Why the status code matters**
> 
> If a fallback page returns 200, search engines index thousands of fake pages, uptime checks report broken links as healthy, and your access logs hide real 404s. A soft 404 looks fine to people and wrong to every machine that reads your site.

---

## 6. Wiring It Into the Ingress

With the Service ready, Saanvi added `spec.defaultBackend` to the shop Ingress. It sits next to `rules`, not inside one, and uses the same `service.name` and `service.port` shape as a normal path backend.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
  namespace: shop
spec:
  ingressClassName: nginx
  defaultBackend:
    service:
      name: not-found-page
      port:
        number: 80
  rules:
    - host: shop.example.com
      http:
        paths:
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api
                port:
                  number: 80
          - path: /offers
            pathType: Prefix
            backend:
              service:
                name: offers
                port:
                  number: 80
          - path: /
            pathType: Exact
            backend:
              service:
                name: web
                port:
                  number: 80
```

*Any request for shop.example.com that matches no path now goes to not-found-page.*

To catch requests for unknown hosts too, such as someone pointing an old domain at the load balancer, a second Ingress with no rules at all does the job. The Kubernetes API allows an Ingress with no rules only when `defaultBackend` is set.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: catch-all
  namespace: shop
spec:
  ingressClassName: nginx
  defaultBackend:
    service:
      name: not-found-page
      port:
        number: 80
```

*An Ingress with only a defaultBackend becomes a catch all for traffic no other rule claims.*

```bash
kubectl apply -f not-found-page.yaml -f shop-ingress.yaml -f catch-all.yaml
kubectl describe ingress shop -n shop | grep -i 'default backend'
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: shop.example.com' http://203.0.113.25/sale/diwali-24
```

```plaintext
configmap/not-found-page created
deployment.apps/not-found-page created
service/not-found-page created
ingress.networking.k8s.io/shop configured
ingress.networking.k8s.io/catch-all created
Default backend:  not-found-page:80 (10.244.1.17:8080,10.244.2.31:8080)
404
```

The status is still 404, which is correct, but the body is now the branded page with a link to the new offers URL. The two Pod IPs in brackets confirm the Service has ready endpoints.

---

## 7. Controller Wide Default and Other Options

If several teams share a cluster, the platform team can set one fallback for the whole controller. With the ingress-nginx Helm chart that looks like this:

```yaml
controller:
  extraArgs:
    default-backend-service: shop/not-found-page
defaultBackend:
  enabled: false
```

*values.yaml: point the controller at your own Service in namespace/name form instead of the chart's sample backend.*

```bash
helm upgrade ingress-nginx ingress-nginx/ingress-nginx -n ingress-nginx -f values.yaml
```

| Option | What it does | When to use it |
|---|---|---|
| `spec.defaultBackend` | Fallback for one Ingress | One app wants its own branded 404 |
| Ingress with no rules | Catch all for unknown hosts | Stop random domains reaching the bare page |
| `--default-backend-service` | Controller wide fallback | A platform team owns one shared page |
| `nginx.ingress.kubernetes.io/default-backend` annotation | Used when the rule's Service has no ready endpoints, and for `custom-http-errors` | Show a maintenance page instead of a bare 503 |
| Gateway API catch all HTTPRoute | A route with no matches, which defaults to prefix / | Clusters that moved off Ingress |

---

## 8. Common Myths

**✅ Pros**

- Reality: it is just a normal Service, so any image that returns proper status codes works.
- Reality: it should return 404 for missing pages; a 200 creates soft 404s.
- Reality: behaviour differs between controllers, so test both a wrong path and a wrong host.
- Reality: it is customer facing traffic, so give it replicas, probes and small resource limits.

**❌ Cons**

- Myth: you need a special default backend image from the controller project.
- Myth: a friendly fallback page should return 200 so it looks successful.
- Myth: setting defaultBackend on one Ingress covers every host in the cluster.
- Myth: the fallback is unimportant, so a single Pod with no probe is fine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Returning 200 from the fallback page | Search engines index junk URLs and monitors miss broken links | Return 404 and serve the HTML through error_page |
| Default backend Service in another namespace | `spec.defaultBackend` only points to a Service in the Ingress's own namespace | Run the page in that namespace or use the controller wide setting |
| Selector that matches no Pods | The fallback itself fails, usually with a 503 | Check endpoints in `kubectl describe ingress` |
| Testing without the Host header | You hit the catch all and think the per Ingress fallback works | Always curl with `-H 'Host: ...'` |
| Using the fallback as a redirect tool | Every typo is treated like a moved page | Add an explicit rule or redirect for known old URLs |

---

## 10. Saanvi's Fix, End to End

Here is how the Diwali problem was actually closed, in about 40 minutes.

1. **Reproduce:** curl the old link with the right Host header and confirm the bare nginx 404.
2. **Build the page:** deploy not-found-page with two replicas, a readiness probe and a real 404 status.
3. **Wire it in:** add `spec.defaultBackend` to the shop Ingress and create the catch all Ingress.
4. **Fix the known link:** add an explicit `/sale` rule to a small redirect Service that sends visitors to `/offers/diwali`, because a known moved page deserves a redirect, not a 404.
5. **Verify:** curl a wrong path, a wrong host and the old link; expect 404, 404 and a 301.
6. **Watch:** add a dashboard panel for 404 counts per host so the next broken campaign link shows up in minutes.

The next morning the old SMS link sent people straight to the offers page, and every other wrong URL showed the brand's page with a search box and a home link. Orders from the campaign recovered within the day, and the 404 panel caught a broken WhatsApp link the following week before marketing even noticed.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a default backend in Kubernetes Ingress? | The Service that handles requests matching no host or path rule |
| Where can you configure it? | `spec.defaultBackend` per Ingress, plus a controller wide setting |
| Can an Ingress have no rules? | Yes, only when defaultBackend is set; it then acts as a catch all |
| What status code should it return? | 404 for missing pages, with friendly HTML, never a soft 200 |
| How do you debug where a 404 came from? | curl with the Host header, compare bodies, check describe ingress and controller logs |

#### A weak answer and a strong one

> The default backend is the page that shows 404 when something is not found.

> It is the Service that gets requests no Ingress rule matches. I set it per Ingress with spec.defaultBackend, use an Ingress with no rules as a catch all for unknown hosts, and the platform team can set a controller wide one. It must return a real 404 with useful HTML. I once fixed a broken campaign link this way and added a redirect for the known old URL.

The strong answer covers both levels, the status code trap and a real story, which is exactly what interviewers probe next.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Set up:** start minikube, then run `minikube addons enable ingress` to get ingress-nginx locally for free.
- **Deploy:** apply the not-found-page YAML from section 5 and one Ingress with a single path rule.
- **Test:** run `curl -i -H 'Host: demo.local' http://$(minikube ip)/nope` before and after adding `spec.defaultBackend`, and compare the bodies.
- **Check:** make sure the status line says 404 both times, and read `kubectl describe ingress` to see the endpoints.

#### Key Takeaways

- The default backend answers every request that matches no Ingress host or path rule.
- Set it per Ingress with `spec.defaultBackend`, or controller wide for the whole cluster.
- An Ingress with no rules and only a defaultBackend is a clean catch all for unknown hosts.
- A fallback page must return a real 404 status; friendly HTML is fine, a soft 200 is not.
- Always test with curl and the Host header, because controllers handle unmatched traffic differently.
- Next up is **Ingress vs LoadBalancer**, which compares exposing apps through one shared Ingress against giving each Service its own cloud load balancer.
