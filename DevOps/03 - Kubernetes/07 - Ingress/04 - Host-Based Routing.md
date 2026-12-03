# Host-Based Routing

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-host-based-routing

Charvi ran the platform team at an edtech company in Hyderabad that sold a school management app to 120 schools. Each school got its own address like `dps.schools.example.com`, where parents checked attendance and fees. Every new school meant a ticket for Charvi: add a DNS record, add a host rule to one giant Ingress file, and apply it. The file had grown to about 3,100 lines, and onboarding a school took two days.

Then came board exam results day. Around 40,000 parents logged in between 10 AM and noon. At 10:20 a teammate applied an old copy of the Ingress file from a laptop, one that was missing the six newest schools. Those six schools showed a plain 404 page for 25 minutes while their phones kept ringing.

Nothing was wrong with Kubernetes. The routing design simply did not fit the business. This lesson covers host-based routing properly, including the wildcard rule that let Charvi replace 120 host entries with one.

![Map of this topic. At the top is the Host-Based Routing header. Below it are six parts: routing by domain, such as app, api and blog. How the host arrives, through DNS, the Host header and SNI. Wildcard hosts, exactly one label deep. Host plus path, both in one rule. Charvi's 120 schools, one rule instead of 120. And interview questions, what they really ask.](../images/kubernetes-host-based-routing/1796028867918-324028984.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Host-Based Routing Is

> 💡 **In one line**
> 
> Host-based routing is an Ingress feature that sends requests to different Services depending on the domain name the client asked for, so app.example.com and api.example.com can share one load balancer and one controller while reaching different Pods.

In the previous topic every request had the same domain and the *path* decided the Service. Here the `host` field of an Ingress rule decides first. Each rule can name one host, and each host gets its own list of paths.

Host-based routing is how one cluster serves a web app, an API, a blog and hundreds of customer subdomains from a single public entry point. Like path routing, it saves a cloud load balancer per app, and it keeps every domain's routing in plain YAML that lives in Git.

> Path routing asks where on the site. Host routing asks which site.

---

## 2. How the Host Reaches the Controller

The controller never sees the domain the user typed in the address bar. It sees what the client sends, so it helps to follow one request end to end.

![Request flow from top to bottom. A browser asks for dps.schools.example.com. A DNS wildcard record for *.schools points to the NLB. The Network Load Balancer is one address for every domain. It forwards to the Ingress controller, highlighted in yellow, which reads the Host header. The controller sends app.example.com to app-svc, the main web app. It sends api.example.com to api-svc, the REST API. It sends anything under *.schools.example.com to tenant-web, the school portals, shown in black.](../images/kubernetes-host-based-routing/1796028869057-481697644.png)

*Every domain resolves to the same load balancer. The Host header is what tells them apart.*

- **DNS:** every domain you route must resolve to the controller's load balancer. On AWS that is usually a Route 53 alias record pointing at the NLB.
- **Host header:** with plain HTTP, the browser sends `Host: dps.schools.example.com` in every request. HTTP/2 carries the same value as `:authority`. This is what the rule's `host` is compared with.
- **SNI:** with HTTPS, the client also sends the name during the TLS handshake so the controller can pick the right certificate. You will use this in the next topic.
- **Forwarding:** NGINX based controllers pass the original Host header on to your Pod, so a multi tenant app can read it and load the right school.

---

## 3. Writing Host Rules

Charvi's cluster runs on Amazon EKS in Mumbai. After the community ingress-nginx project was retired in March 2026, the team moved to the F5 NGINX Ingress Controller, which also uses the class `nginx`. Here are the three fixed domains.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: platform
  namespace: prod
spec:
  ingressClassName: nginx
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: app-svc
                port:
                  number: 80
    - host: api.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
    - host: blog.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: blog-svc
                port:
                  number: 80
```

*platform.yaml: one rule per host, each with its own paths list.*

```bash
kubectl apply -f platform.yaml
kubectl describe ingress platform -n prod
```

*Check that each host shows real Pod IPs under Backends.*

On the EKS cluster the output looks like this; your addresses will differ.

```plaintext
ingress.networking.k8s.io/platform created
Name:             platform
Labels:           <none>
Namespace:        prod
Address:          k8s-nginx-nginxing-7c2e91ab40-5f8d3e21c9a04b7e.elb.ap-south-1.amazonaws.com
Ingress Class:    nginx
Default backend:  <default>
Rules:
  Host              Path  Backends
  ----              ----  --------
  app.example.com
                    /   app-svc:80 (10.0.11.5:80,10.0.12.9:80)
  api.example.com
                    /   api-svc:8080 (10.0.11.21:8080,10.0.13.4:8080)
  blog.example.com
                    /   blog-svc:80 (10.0.12.17:80)
Annotations:        <none>
Events:
  Type    Reason          Age   From                      Message
  ----    ------          ----  ----                      -------
  Normal  AddedOrUpdated  6s    nginx-ingress-controller  Configuration for prod/platform was added or updated
```

> **Note**
> 
> The host field takes a DNS name only. It cannot hold an IP address or a port, and a rule with no host at all applies to every domain that reaches the controller.

---

## 4. Wildcard Hosts and Match Order

A wildcard host starts with `*.` and covers exactly one extra label in front of the rest of the name. That is what Charvi needed for the schools.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: tenants
  namespace: prod
spec:
  ingressClassName: nginx
  rules:
    - host: "*.schools.example.com"
      http:
        paths:
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: api-svc
                port:
                  number: 8080
          - path: /
            pathType: Prefix
            backend:
              service:
                name: tenant-web
                port:
                  number: 80
    - host: demo.schools.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: demo-web
                port:
                  number: 80
```

*tenants.yaml: the wildcard host must be in quotes, because a bare * starts a YAML alias and the file will not parse.*

| Rule host | Request host | Matches? | Why |
|---|---|---|---|
| *.schools.example.com | dps.schools.example.com | Yes | Exactly one label replaces the * |
| *.schools.example.com | a.b.schools.example.com | No | Two labels in front, wildcard covers only one |
| *.schools.example.com | schools.example.com | No | The * needs a label, it cannot be empty |
| demo.schools.example.com | demo.schools.example.com | Yes | Exact name, chosen over the wildcard |
| (no host) | anything | Yes | Catch all, used only when nothing more specific matches |

When an exact host and a wildcard both match, NGINX based controllers follow the nginx server name order: the exact name wins, then the wildcard, then a rule without a host. That is how the sales team's `demo` school got its own Service while every real school shared one.

![Host matching decision from top to bottom. A Host header arrives, for example dps.schools.example.com. First the controller checks for an exact host rule, like demo.schools.example.com, highlighted in yellow. If yes, it uses that rule's paths and then does path matching, shown in black. If no, it checks for a wildcard rule that covers one extra label, also yellow. If yes, it uses that rule. If no, it checks for a rule with no host, which catches every domain. If yes, it uses that rule. If no, the default backend answers, usually with a 404 page, shown in grey.](../images/kubernetes-host-based-routing/1796028869962-823737499.png)

*Exact host first, then wildcard, then a rule with no host, then the default backend.*

---

## 5. Host and Path Together, and Testing

Notice that the wildcard rule above also has a `/api` path. Host matching happens first, then the path rules from the previous topic run inside the chosen host. So `dps.schools.example.com/api/fees` reaches the API and `dps.schools.example.com/` reaches the school portal.

#### Testing before DNS exists

You do not need DNS to test host rules. Send any Host header straight to the load balancer with curl. Each app sets an `x-app` response header with its name.

```bash
LB=k8s-nginx-nginxing-7c2e91ab40-5f8d3e21c9a04b7e.elb.ap-south-1.amazonaws.com
for host in app.example.com api.example.com blog.example.com dps.schools.example.com demo.schools.example.com a.b.schools.example.com example.com; do
  printf '%-26s ' "$host"
  curl -s -o /dev/null -w '%{http_code} %header{x-app}\n' -H "Host: $host" "http://$LB/"
done
```

```plaintext
app.example.com            200 app
api.example.com            200 api
blog.example.com           200 blog
dps.schools.example.com    200 tenant-web
demo.schools.example.com   200 demo
a.b.schools.example.com    404 
example.com                404 
```

The last two lines have no `x-app` header because the controller's own default backend answered. For HTTPS, use `--resolve dps.schools.example.com:443:<lb-ip>` instead of `-H`, so the TLS handshake carries the right name too.

```bash
dig +short dps.schools.example.com
```

*Once the wildcard DNS record exists, any school name resolves to the load balancer.*

```plaintext
13.234.118.42
65.1.92.7
```

---

## 6. Host Routing Compared With Path Routing

|  | Host-based routing | Path-based routing |
|---|---|---|
| Decides by | Domain name in the Host header or SNI | URL path after the domain |
| Example | api.example.com goes to api-svc | example.com/api goes to api-svc |
| DNS work | One record per name, or one wildcard | One record for the whole site |
| Browser origin | Different origins, so CORS applies | Same origin, no CORS |
| Cookies | Separate per subdomain by default | Shared across the site |
| App changes | Usually none, app serves from / | App may need to serve a prefix |
| Best for | Separate products, tenants, environments | Parts of one product |

> 💡 **How teams usually combine them**
> 
> Most real setups use both. Host decides the product or customer, and path decides the part of that product. Pick host routing when things have different owners, cookies or certificates, and path routing when they are one app to the user.

---

## 7. Charvi's Fix, Done Properly

A week after the results day outage, Charvi rebuilt the school routing.

1. **Make the app tenant aware:** the portal already read the Host header to load the right school from the database, so nothing changed there.
2. **Add one DNS record:** a Route 53 alias record for `*.schools.example.com` pointing at the NLB.
3. **Replace 120 rules with one:** the quoted wildcard host in `tenants.yaml`, plus an exact rule for the demo school.
4. **Test with curl:** the Host header loop above, run against the load balancer before deleting the old rules.
5. **Delete the giant file:** the old Ingress went from 3,100 lines to about 60 lines across two files, all applied from Git by the CD pipeline.
6. **Return 404 properly:** the portal now shows a friendly "school not found" page for unknown names instead of a blank error.

Onboarding a school became a row in the database and took about five minutes. When the next results day came, 140 schools were live and nobody touched the Ingress at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: one load balancer can serve any number of domains, as long as DNS points them at it.
- Reality: *.example.com covers one label only, so a.b.example.com needs its own rule.
- Reality: you can test any host rule with curl and a Host header before DNS exists.
- Reality: the Pod still gets the original Host header, so one app can serve many tenants.

**❌ Cons**

- Myth: each domain needs its own LoadBalancer Service.
- Myth: a wildcard matches every subdomain at any depth.
- Myth: host rules cannot be tested until DNS is live.
- Myth: the controller hides the domain from your app.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing host: *.example.com without quotes | YAML fails to parse and kubectl apply errors out | Always quote wildcard hosts |
| Adding a host rule but no DNS record | Users get a DNS error, the controller never sees them | Create the record in the same change |
| Putting an IP or port in host | The API server rejects the Ingress | Use a plain DNS name only |
| Two teams define the same host in different Ingresses | Depending on the controller, rules merge or one is rejected | Give each host one owner and read describe events |
| Testing HTTPS with -H Host only | Wrong certificate, because SNI still has the old name | Use curl --resolve for HTTPS |

---

## 10. Interview Questions on This Topic

Host routing questions often appear together with DNS and TLS questions, so link the three in your answers.

| Question | What a strong answer includes |
|---|---|
| How does the controller know the domain? | Host header or :authority for HTTP, SNI for TLS |
| Does *.example.com match a.b.example.com? | No, one label only, and not the bare example.com either |
| Exact host and wildcard both match. Which wins? | Exact, following the controller's name order |
| How do you test a host rule without DNS? | curl with a Host header, or --resolve for HTTPS |
| Host or path routing for separate tenants? | Host, for separate origins, cookies and certificates |

#### A weak answer and a strong one

> Host-based routing means different domains go to different services.

> Each Ingress rule can name a host, and the controller compares it with the Host header, or SNI for HTTPS. A wildcard like *.schools.example.com covers exactly one label, and an exact host wins over it. I used that to replace 120 school rules with one wildcard rule and one DNS record, and I test new rules with curl and a Host header before DNS goes live.

The strong answer explains where the host comes from, gets the wildcard rule exactly right and shows a real design decision with a measurable result.

---

## 11. Try This Today

Practise host routing on your laptop for free in about 30 minutes with k3d, which ships Traefik as its Ingress controller.

- **Create a cluster:** `k3d cluster create lab -p "8080:80@loadbalancer"`.
- **Run two apps:** `kubectl create deployment shop --image=hashicorp/http-echo -- /http-echo -text=shop` and the same for `blog`, then `kubectl expose deployment shop --port=5678` and the same for blog.
- **Write the Ingress:** two rules with hosts `shop.localtest.me` and `blog.localtest.me`, `ingressClassName: traefik`, both on port 5678.
- **Test:** `curl -H "Host: shop.localtest.me" localhost:8080` prints shop, the blog host prints blog, and a random host returns 404. The public localtest.me domain resolves every name to 127.0.0.1, so `curl shop.localtest.me:8080` works too.
- **Clean up:** `k3d cluster delete lab`.

---

## 12. Key Takeaways

- Host-based routing picks a Service by domain name, using the Host header for HTTP and SNI for HTTPS.
- Every routed domain needs DNS pointing at the controller's load balancer.
- A quoted wildcard like *.schools.example.com covers exactly one label, and exact hosts win over it.
- Host matching runs first, then path matching runs inside the chosen host.
- Test new host rules with curl and a Host header before DNS goes live.
- Next up is **TLS**, which adds HTTPS to these hosts with certificates stored in Kubernetes Secrets and renewed by cert-manager.
