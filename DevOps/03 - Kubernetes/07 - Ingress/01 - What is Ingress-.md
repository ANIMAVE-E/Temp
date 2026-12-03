# What is Ingress?

*Kubernetes › Ingress*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-ingress

Samar was the only DevOps engineer at an edtech startup in Pune that sold live classes to school students. The product ran on an Amazon EKS cluster with nine public pieces: the website, the main API, an admin panel for teachers, a payments webhook, a video notes service and four smaller tools. Every one of them was a Service of type `LoadBalancer`, so every one had its own cloud load balancer, its own DNS record and its own certificate.

Two things went wrong in the same month. The finance head asked why the load balancer line on the AWS bill was about ₹16,000 a month when most of those nine machines handled a few requests a minute. Then the certificate on the admin panel's load balancer expired on a Monday morning, and 2,000 teachers could not log in for three hours. Samar had renewed eight certificates and missed the ninth.

A senior engineer from a partner company looked at the setup for five minutes and asked one question: "Why not one Ingress?" This lesson is the answer to that question.

![Map of this topic. A black header node named What is Ingress points to six parts in a dashed box. What Ingress is, HTTP routing rules. The problem, one load balancer each. A request's journey, rules plus a controller. Host and path rules, who gets which request. HTTPS with TLS, one certificate place. And interview questions, what they really ask.](../images/kubernetes-what-is-ingress/1796028835918-425149040.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ingress Is

> 💡 **In one line**
> 
> An Ingress is a Kubernetes object in the `networking.k8s.io/v1` API that declares how outside HTTP and HTTPS traffic should reach Services in the cluster, based on the host name and URL path, so many Services can share one entry point.

Think of the reception desk in a big office building. Visitors all walk through one front door. The receptionist checks who they came to see and sends them to the right floor. An Ingress is the instruction sheet on that desk: requests for `api.example.in` go to the API Service, requests for `admin.example.in` go to the admin Service, everything for `example.in` goes to the website.

One detail matters from the start. An Ingress object is only a set of rules. It does not move a single packet. A separate program called an **Ingress controller** reads those rules and does the actual routing. Without a controller in the cluster, an Ingress does nothing at all.

> Ingress is the rule sheet. The Ingress controller is the receptionist who reads it.

---

## 2. The Problem Ingress Solves

A `LoadBalancer` Service is simple: one Service, one cloud load balancer, one public address. That is fine for one or two apps. With nine apps, Samar paid for nine load balancers, managed nine DNS records and renewed nine certificates. Each one also worked only at layer 4, so none of them could route by URL path.

| Way in | What it gives you | Good for | Watch out for |
|---|---|---|---|
| NodePort Service | A port from 30000 to 32767 on every node | Labs and quick tests | Odd ports, you manage node IPs yourself |
| LoadBalancer Service | One cloud load balancer per Service | TCP or UDP apps, a few public Services | Cost and certificates grow with each Service |
| Ingress | Host and path routing for HTTP and HTTPS through one entry | Many web apps and APIs sharing one address | Needs an Ingress controller; HTTP only |
| Gateway API | Newer routing API with roles and more protocols | New platforms, advanced traffic rules | Needs a controller that implements it |

Ingress works at layer 7. It understands HTTP, so it can read the `Host` header and the path, and that is what lets one load balancer serve many Services. It does not handle raw TCP or UDP, so a database or a game server still needs a `LoadBalancer` Service or the Gateway API.

---

## 3. How a Request Travels Through Ingress

![Request flow through Ingress. A browser asks for api.example.in/v1/courses. The request reaches one cloud load balancer, the only public entry. It forwards to the Ingress controller Pods, highlighted in yellow, which read the Ingress rules. A black Ingress object with hosts, paths and TLS feeds its rules to the controller with a dotted line. The controller sends traffic to three Services: frontend for example.in, api-v1 for api.example.in/v1, and admin for admin.example.in.](../images/kubernetes-what-is-ingress/1796028836643-618986146.png)

*Only the controller is exposed. Every app Service stays internal as ClusterIP.*

1. DNS for all three host names points to the same load balancer.
2. The load balancer forwards every request to the Ingress controller Pods, which are themselves behind one `LoadBalancer` Service.
3. The controller reads the `Host` header and path and finds the matching rule in the Ingress objects it watches.
4. It sends the request to the Pod IPs behind the target Service, learned from that Service's EndpointSlices.

The app Services change to type `ClusterIP`. They no longer need any public address, which also shrinks what an attacker can reach directly.

---

## 4. Your First Ingress Manifest

Here is the Ingress Samar wrote for the website and the API. The controller in this cluster is Traefik, so the class is `traefik`.

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: main
  namespace: web
spec:
  ingressClassName: traefik
  rules:
    - host: example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: frontend
                port:
                  number: 80
    - host: api.example.in
      http:
        paths:
          - path: /v1
            pathType: Prefix
            backend:
              service:
                name: api-v1
                port:
                  number: 8080
```

*ingress-main.yaml*

- **ingressClassName:** picks which controller should handle this Ingress. A cluster can run more than one controller, and each owns an IngressClass.
- **rules[].host:** the host name to match. Leave it out and the rule matches any host.
- **paths[].path and pathType:** the URL path and how strictly to match it.
- **backend.service:** a Service name and port in the **same namespace** as the Ingress. An Ingress cannot point to a Service in another namespace.

---

## 5. Host and Path Rules

The `pathType` field decides how a path matches. There are three values.

| pathType | Rule path | Matches | Does not match |
|---|---|---|---|
| Exact | /login | /login only | /login/ and /login/otp |
| Prefix | /v1 | /v1, /v1/ and /v1/courses | /v1beta, because matching is per path segment |
| ImplementationSpecific | depends | Whatever the controller decides | Avoid unless the controller docs say why |

- **Longest path wins:** if `/` and `/v1` both match, `/v1` is chosen. If an Exact and a Prefix path are the same, Exact wins.
- **Wildcard hosts:** `*.example.in` matches `app.example.in` but not `example.in` or `a.b.example.in`; the star covers exactly one label.
- **Default backend:** requests that match no rule go to `spec.defaultBackend` if set, otherwise the controller's own default, usually a 404.

![How the controller picks a backend. A request arrives for api.example.in/v2/orders. Step 1, highlighted in yellow: match the host, which finds the api.example.in rule. Step 2, also yellow: match the path, where the longest match wins, here /v2. That leads to the black node, Service api-v2 on port 8080. Dotted lines from both steps, labelled no host match and no path match, lead to the grey default backend, usually a 404 page.](../images/kubernetes-what-is-ingress/1796028837362-155280689.png)

*Host first, then the longest matching path, then the default backend.*

---

## 6. HTTPS With TLS

This is where Samar's certificate outage would have been avoided. With Ingress, TLS is set up in one place and the controller terminates HTTPS for every host listed.

```bash
kubectl create secret tls example-in-tls --cert=fullchain.pem --key=privkey.pem -n web
```

*Stores the certificate and key as a Secret of type kubernetes.io/tls in the same namespace as the Ingress.*

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: main
  namespace: web
spec:
  ingressClassName: traefik
  tls:
    - hosts:
        - example.in
        - api.example.in
        - admin.example.in
      secretName: example-in-tls
  rules:
    - host: admin.example.in
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: admin
                port:
                  number: 80
```

*The tls block lists the hosts the certificate covers and the Secret that holds it.*

In real teams nobody creates that Secret by hand for long. A tool like cert-manager watches the Ingress, gets a free certificate from Let's Encrypt and renews it before it expires. One renewal job for every host, instead of nine reminders in a calendar.

> **Note**
> 
> TLS ends at the controller. Traffic from the controller to your Pods is plain HTTP inside the cluster unless you configure backend TLS or use a service mesh.

---

## 7. Samar's Migration, Replayed Properly

Samar moved all nine apps over two evenings with no downtime.

1. **Install one controller:** Traefik with Helm, behind a single `LoadBalancer` Service.
2. **Write the Ingress:** one object per team namespace, with host and path rules and one TLS block.
3. **Automate certificates:** cert-manager issues and renews a certificate for all hosts.
4. **Test before DNS:** use `curl --resolve` to hit the new entry point while the old one still serves users.
5. **Switch DNS:** point each host to the new load balancer, one app at a time.
6. **Clean up:** change the app Services to ClusterIP, which deletes their eight extra load balancers.

```bash
kubectl get ingress -n web
```

```plaintext
NAME   CLASS     HOSTS                                         ADDRESS                                                                   PORTS     AGE
main   traefik   example.in,api.example.in,admin.example.in   a3f9c1e07b2d44c8a9e1f6d5b8c2e7a1-1849203345.ap-south-1.elb.amazonaws.com   80, 443   12m
```

```bash
kubectl describe ingress main -n web
```

```plaintext
Name:             main
Labels:           <none>
Namespace:        web
Address:          a3f9c1e07b2d44c8a9e1f6d5b8c2e7a1-1849203345.ap-south-1.elb.amazonaws.com
Ingress Class:    traefik
Default backend:  <default>
TLS:
  example-in-tls terminates example.in,api.example.in,admin.example.in
Rules:
  Host              Path  Backends
  ----              ----  --------
  example.in
                    /     frontend:80 (10.244.1.12:3000,10.244.2.9:3000)
  api.example.in
                    /v1   api-v1:8080 (10.244.3.4:8080,10.244.1.30:8080)
  admin.example.in
                    /     admin:80 (10.244.2.41:8080)
Annotations:        <none>
Events:             <none>
```

*Output from Samar's cluster; your addresses will differ. The Pod IPs in brackets prove each Service has ready endpoints.*

```bash
curl -s -o /dev/null -w '%{http_code}\n' --resolve api.example.in:443:13.232.88.14 https://api.example.in/v1/health
```

```plaintext
200
```

The load balancer line on the next bill was about ₹1,800 instead of ₹16,000, and there was one certificate to watch, renewed by a machine.

> 💡 **What changed**
> 
> The apps did not change at all. Samar moved the routing decision out of nine separate load balancers and into one set of rules that a single controller reads. Adding a tenth app is now a few lines of YAML, not a new bill and a new certificate.

---

## 8. Common Myths

**✅ Pros**

- Reality: an Ingress is only rules; an Ingress controller must be installed to route anything.
- Reality: Ingress handles HTTP and HTTPS; TCP and UDP need a LoadBalancer Service or the Gateway API.
- Reality: the Ingress API is stable and supported, while new features go into the Gateway API.
- Reality: Ingress sits in front of Services; the Services still exist as ClusterIP.

**❌ Cons**

- Myth: creating an Ingress object is enough to expose an app.
- Myth: Ingress can route any protocol, including databases.
- Myth: Ingress is deprecated and will stop working soon.
- Myth: Ingress replaces Services, so you can delete them.

> **Note**
> 
> Do not confuse the Ingress API with one controller. The community ingress-nginx controller was retired in March 2026 and no longer gets fixes. The Ingress API itself is still part of Kubernetes, and other controllers keep supporting it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No Ingress controller installed | ADDRESS stays empty and nothing answers | Install a controller and check its Pods first |
| Missing or wrong ingressClassName | No controller picks up the Ingress | Run kubectl get ingressclass and use the right name |
| Backend Service in another namespace | The rule cannot resolve the Service | Create the Ingress in the Service's namespace |
| Expecting /api to match /apiv2 | Prefix matches whole path segments only | Write paths with clear segment boundaries |
| TLS Secret in a different namespace | The controller serves its default certificate | Keep the Secret next to the Ingress |

---

## 10. Interview Questions on This Topic

Ingress questions usually follow Service questions, often as "how would you expose ten web apps?".

| Question | What a strong answer includes |
|---|---|
| What is an Ingress? | Layer 7 rules for HTTP and HTTPS by host and path, through one entry point |
| Ingress vs LoadBalancer Service? | One cloud load balancer per Service versus one shared entry with routing |
| Why does my Ingress do nothing? | No controller, wrong ingressClassName, or backend Service has no endpoints |
| Explain pathType. | Exact, Prefix by path segment, ImplementationSpecific; longest match wins |
| Where does TLS end? | At the controller, using a kubernetes.io/tls Secret, often managed by cert-manager |

#### A weak answer and a strong one

> Ingress is used to expose applications to the internet in Kubernetes.

> An Ingress is a set of HTTP routing rules by host and path that an Ingress controller reads and applies, so many ClusterIP Services share one load balancer and one TLS setup. Without a controller the object does nothing. We moved nine LoadBalancer Services behind one Ingress with cert-manager, which cut the load balancer bill by most of its cost and removed manual certificate renewals.

The strong answer explains what Ingress is, says who actually does the work, and ends with a measurable result.

---

## 11. Try This Today

You can build this on your laptop for free in about 20 minutes with kind, Helm and Traefik.

```bash
kind create cluster --name ingress-lab
helm repo add traefik https://traefik.github.io/charts
helm install traefik traefik/traefik -n traefik --create-namespace
kubectl create deployment web --image=nginx:1.27 --port=80
kubectl expose deployment web --port=80
kubectl create ingress web --class=traefik --rule="demo.local/*=web:80"
kubectl port-forward -n traefik svc/traefik 8080:80
```

- **Test:** in a second terminal run `curl -H 'Host: demo.local' http://localhost:8080/` and see the nginx welcome page.
- **Then:** run the same curl with `-H 'Host: other.local'` and see the 404 from the default backend.
- **Finally:** run `kubectl get ingress web -o yaml` and match each field to this lesson, then `kind delete cluster --name ingress-lab`.

---

## 12. Key Takeaways

- An Ingress declares HTTP and HTTPS routing by host and path so many Services share one entry point.
- The Ingress object is only rules; an Ingress controller does the routing.
- pathType can be Exact, Prefix or ImplementationSpecific, and the longest matching path wins.
- TLS is configured once in the Ingress and ends at the controller.
- Ingress is HTTP only; TCP and UDP need a LoadBalancer Service or the Gateway API.
- Next up is **Ingress Controller**, which explains what actually runs behind an Ingress, how to install one and how to pick between the options.
