# HTTP/2

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-http-2

Nakul ran the platform for a logistics startup in Gurugram. The rider tracking service, written in Go, spoke gRPC and handled location pings from about 38,000 delivery riders every 10 seconds. In August a quick commerce partner signed a deal worth ₹42 lakh a year to stream live rider ETAs straight from that service, using a gRPC streaming call over the internet. Nakul exposed it the usual way: an edge route on OpenShift with the cluster's default wildcard certificate.

The partner's first test failed in under a second with `credentials: cannot check peer: missing selected ALPN property`. Inside the cluster the same call worked perfectly. Under deadline pressure the team built a REST to gRPC gateway as a stopgap. It needed 9 extra pods, added about 220 ms to every ETA, and turned a streaming API into polling every 5 seconds. Nakul had three weeks before the partner's go live to make real gRPC work through the router. The missing piece was HTTP/2, on both hops.

![Map of this topic. A black header node, HTTP/2, points to six parts. Why HTTP/2 matters, streams on one connection. Turning it on, the Ingress Controller annotation. Client side rules, a custom certificate and ALPN. Router to pod hop, where only re-encrypt gets h2. gRPC through routes, Nakul's partner API. And interview questions, what they really ask.](../images/openshift-http-2/1796025517535-727230987.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What HTTP/2 Is and Why It Matters Here

> 💡 **In one line**
> 
> HTTP/2 is the binary version of HTTP that carries many requests as parallel streams over one TCP connection with compressed headers, and on OpenShift the router speaks it to clients only when you turn it on and the route has its own certificate, and to pods only on re-encrypt routes.

HTTP/1.1 sends one request at a time per connection. Browsers work around that by opening about six connections per host. HTTP/2 keeps one connection and splits it into **streams**, so dozens of requests and responses travel at the same time. Headers are compressed with HPACK, which matters when every request carries the same cookies and tokens.

For browsers, HTTP/2 is a speed improvement. For **gRPC**, it is not optional. gRPC is defined on top of HTTP/2 streams and trailers. If any hop between client and server falls back to HTTP/1.1, gRPC calls fail.

- **ALPN:** the TLS extension where the client offers protocols like `h2` and `http/1.1` and the server picks one during the handshake.
- **h2:** HTTP/2 over TLS. Browsers only use this form.
- **h2c:** HTTP/2 in clear text. Used inside some clusters, but not by browsers and not offered by the router to clients.

---

## 2. Two Hops, Two Negotiations

On any route that the router decrypts, there are two separate connections, and each one negotiates its own protocol.

![Path of a gRPC call through the router from top to bottom. The gRPC client offers h2 through ALPN. The router frontend, in yellow, accepts h2 only if HTTP/2 is enabled and the route has a custom certificate. The router backend, also yellow, runs a separate ALPN negotiation with the pod. The tracking pod, in black, gets h2 only on a re-encrypt route.](../images/openshift-http-2/1796025518224-208069071.png)

*The client to router hop and the router to pod hop are negotiated independently.*

- **Client to router:** HTTP/2 needs the feature enabled on the Ingress Controller and a route with its own certificate. Routes on the default wildcard certificate stay on HTTP/1.1.
- **Router to pod:** the router can use HTTP/2 only on **re-encrypt** routes, where it opens TLS to the pod and offers h2 through ALPN. Edge and plain HTTP routes always use HTTP/1.1 to the pod.
- **Passthrough:** the router does not take part. The client and pod negotiate HTTP/2 directly inside the TLS stream.

Nakul's edge route failed on both hops. The default certificate kept the client side on HTTP/1.1, and edge termination would have sent HTTP/1.1 to the pod anyway.

> **Note**
> 
> The default certificate rule exists because of connection coalescing. With one wildcard certificate for every route, an HTTP/2 client could reuse one connection for many different host names, and the router could send requests to the wrong backend. A route specific certificate avoids that.

---

## 3. Checking What the Router Does Today

Before changing anything, find out what the router negotiates now. Two commands tell you.

```bash
curl -s -o /dev/null -w '%{http_version}\n' https://track.apps.prod.example.in/healthz
openssl s_client -connect track.apps.prod.example.in:443 \
  -servername track.apps.prod.example.in -alpn h2 </dev/null 2>/dev/null | grep ALPN
```

*curl offers HTTP/2 by default over HTTPS and prints the version it got. openssl shows what ALPN picked.*

From a laptop with curl 8 and OpenSSL 3, against Nakul's original edge route, the output looked like this:

```plaintext
1.1
No ALPN negotiated
```

You can also check the router deployment directly. The Ingress Operator sets an environment variable on the router pods.

```bash
oc -n openshift-ingress get deployment router-default \
  -o jsonpath='{range .spec.template.spec.containers[0].env[?(@.name=="ROUTER_DISABLE_HTTP2")]}{.name}={.value}{"\n"}{end}'
```

```plaintext
ROUTER_DISABLE_HTTP2=true
```

`true` means HTTP/2 is off for this Ingress Controller. That is the normal state on a fresh cluster.

---

## 4. Turning HTTP/2 On

HTTP/2 is enabled with an annotation, either on one Ingress Controller or for the whole cluster. Changing one controller is safer, because you can test it before touching everything else.

```bash
oc -n openshift-ingress-operator annotate ingresscontrollers/default \
  ingress.operator.openshift.io/default-enable-http2=true
oc -n openshift-ingress rollout status deployment/router-default
```

*Per controller. The Ingress Operator updates the router deployment, so router pods roll one by one.*

```plaintext
ingresscontroller.operator.openshift.io/default annotated
Waiting for deployment "router-default" rollout to finish: 1 old replicas are pending termination...
deployment "router-default" successfully rolled out
```

For every Ingress Controller at once, annotate the cluster Ingress config instead.

```bash
oc annotate ingresses.config/cluster \
  ingress.operator.openshift.io/default-enable-http2=true
```

In a GitOps repo, the per controller setting is just an annotation on the IngressController object. Keep it next to the rest of the controller's spec so nobody removes it by accident.

```yaml
apiVersion: operator.openshift.io/v1
kind: IngressController
metadata:
  name: default
  namespace: openshift-ingress-operator
  annotations:
    ingress.operator.openshift.io/default-enable-http2: "true"
spec:
  replicas: 3
```

*ingresscontroller-default.yaml*

Do this in a quiet window. Long lived connections on the old router pods close when those pods stop, and clients have to reconnect.

---

## 5. Route Types and Which Hops Get HTTP/2

| Route setup | Client to router | Router to pod |
|---|---|---|
| Plain HTTP route | HTTP/1.1 | HTTP/1.1 |
| Edge, default certificate | HTTP/1.1 | HTTP/1.1 |
| Edge, custom certificate, HTTP/2 on | HTTP/2 | HTTP/1.1 |
| Re-encrypt, custom certificate, HTTP/2 on | HTTP/2 | HTTP/2 if the pod offers h2 |
| Passthrough | Negotiated by the pod | Same TLS stream as the client |

For a website, an edge route with a custom certificate already gives browsers most of the benefit, since the slow part is usually the internet hop. For gRPC you need HTTP/2 on both hops, which leaves re-encrypt or passthrough.

![Decision flow for exposing gRPC. First yellow question: must the pod see the client TLS session? If yes, choose passthrough, where the pod negotiates h2 itself. If no, second yellow question: can the pod serve TLS with h2? If yes, choose re-encrypt with a custom certificate and HTTP/2 turned on, shown in black. If no, shown in grey, edge will not work because the router sends HTTP/1.1 to the pod.](../images/openshift-http-2/1796025518909-618450053.png)

*For gRPC through the router, re-encrypt with a custom certificate is the usual answer.*

---

## 6. Building the gRPC Route

Nakul picked re-encrypt. The partner did not need mutual TLS, and the team wanted the router's access logs and request level balancing. First the pod needed TLS. The Service got a service serving certificate, and the Go server loaded it and kept gRPC's built in h2 support.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: track
  namespace: logistics-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: track-tls
spec:
  selector:
    app: track
  ports:
    - name: https
      port: 8443
      targetPort: 8443
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: track
  namespace: logistics-prod
spec:
  replicas: 6
  selector:
    matchLabels:
      app: track
  template:
    metadata:
      labels:
        app: track
    spec:
      containers:
        - name: server
          image: quay.io/example/track:1.9.4
          args:
            - --listen=:8443
            - --tls-cert=/etc/tls/tls.crt
            - --tls-key=/etc/tls/tls.key
          ports:
            - name: https
              containerPort: 8443
          readinessProbe:
            tcpSocket:
              port: 8443
            periodSeconds: 10
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
      volumes:
        - name: tls
          secret:
            secretName: track-tls
```

*track-app.yaml*

The readiness probe is a TCP check. Kubernetes also has a built in `grpc` probe, but the kubelet makes that call without TLS, so it cannot check a TLS only port like this one. Then the route, with the public certificate for `track.apps.prod.example.in`:

```bash
oc create route reencrypt track \
  --service=track \
  --port=https \
  --hostname=track.apps.prod.example.in \
  --cert=track-public.crt \
  --key=track-public.key \
  --ca-cert=public-ca-chain.crt \
  -n logistics-prod
```

*The route certificate unlocks HTTP/2 on the client side. The service CA covers trust to the pod.*

---

## 7. Testing gRPC End to End

Run the same checks again, then call the service with grpcurl, which uses TLS by default and lists services when the server has reflection turned on.

```bash
curl -s -o /dev/null -w '%{http_version}\n' https://track.apps.prod.example.in/healthz
grpcurl track.apps.prod.example.in:443 list
grpcurl -d '{"order_id":"ORD-88213"}' \
  track.apps.prod.example.in:443 tracking.v1.RiderTracking/GetEta
```

From Nakul's laptop the output looked like this; your service names will differ.

```plaintext
2
grpc.health.v1.Health
grpc.reflection.v1.ServerReflection
tracking.v1.RiderTracking
{
  "orderId": "ORD-88213",
  "etaSeconds": 412,
  "riderDistanceMeters": 1870
}
```

The first line shows HTTP/2 on the client hop. The successful gRPC call proves the router to pod hop is HTTP/2 too, because gRPC would fail on HTTP/1.1.

---

## 8. Nakul's Fix, Step by Step

1. **Measure first:** curl and openssl showed `1.1` and no ALPN on the edge route.
2. **Enable HTTP/2** on the default Ingress Controller in a 2 AM window and watched the router rollout finish.
3. **Give the pod TLS** with a service serving certificate and a TCP readiness probe.
4. **Replace the route** with a re-encrypt route that carries its own public certificate.
5. **Test with grpcurl** from outside, including a 30 minute streaming call.
6. **Remove the stopgap:** switched the partner to direct gRPC and deleted the 9 gateway pods.

ETA updates went from 5 second polling with about 220 ms of extra delay to a live stream. The partner went live four days early, and the cluster had 9 fewer pods to pay for.

> 💡 **What changed**
> 
> Nakul stopped thinking of the router as one box. There were two connections, each with its own negotiation. The client hop needed HTTP/2 enabled and a route certificate. The pod hop needed re-encrypt and a TLS server that offered h2. Fixing only one of them would still have broken gRPC.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: on a fresh cluster the router usually has HTTP/2 off until you annotate it.
- Reality: edge routes always speak HTTP/1.1 to the pod, even with HTTP/2 on.
- Reality: routes on the default wildcard certificate stay on HTTP/1.1 on purpose.
- Reality: gRPC needs HTTP/2 on every hop, not only the first one.

**❌ Cons**

- Myth: OpenShift speaks HTTP/2 everywhere out of the box.
- Myth: turning HTTP/2 on makes every route HTTP/2 end to end.
- Myth: the default certificate is fine for HTTP/2 routes.
- Myth: if the browser shows h2, gRPC will work too.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Exposing gRPC with an edge route | Router sends HTTP/1.1 and calls fail | Use re-encrypt or passthrough |
| Relying on the default certificate | Client hop stays on HTTP/1.1 | Put a route specific certificate on it |
| Enabling HTTP/2 at peak traffic | Router pods roll and connections drop | Change it in a quiet window |
| Pod serves TLS without h2 in ALPN | Router falls back to HTTP/1.1 to the pod | Use a server that offers h2 |
| Checking only in a browser | Misses the router to pod hop | Test with grpcurl from outside |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you enable HTTP/2 on the router? | default-enable-http2 annotation on the IngressController or ingresses.config cluster |
| Why does a route on the default cert stay on HTTP/1.1? | Connection coalescing across hosts sharing one wildcard certificate |
| Which route types use HTTP/2 to the pod? | Re-encrypt with h2 offered by the pod; passthrough negotiates end to end |
| How would you expose gRPC on OpenShift? | Re-encrypt with custom cert and HTTP/2 on, or passthrough |
| How do you check the negotiated protocol? | curl http_version, openssl s_client -alpn h2, grpcurl |

#### A weak answer and a strong one

> HTTP/2 is faster than HTTP/1.1, so we just turn it on in OpenShift.

> The router negotiates HTTP/2 separately on each hop. For clients it needs the default-enable-http2 annotation and a route with its own certificate, because default certificate routes stay on HTTP/1.1 to avoid connection coalescing. To the pod it only uses HTTP/2 on re-encrypt routes. So for gRPC I use re-encrypt with a service serving certificate on the pod, and I verify with grpcurl from outside.

The strong answer shows the candidate understands both hops and the certificate rule, which is exactly where real projects get stuck.

---

## 11. Try This Today

Use OpenShift Local (CRC) on your laptop, where you have cluster admin rights to annotate the Ingress Controller.

- **Measure:** expose any HTTPS app with an edge route and run `curl -s -o /dev/null -w '%{http_version}\n'` against it.
- **Enable:** annotate the default Ingress Controller with `default-enable-http2=true` and wait for the rollout.
- **Compare:** curl again, then add a self signed certificate to the route with `oc create route edge --cert --key` and curl once more.
- **Go further:** deploy a small gRPC server with reflection, expose it with re-encrypt and call it with grpcurl.

---

## 12. Key Takeaways

- HTTP/2 multiplexes many streams over one TLS connection, and gRPC depends on it.
- Turn it on with the default-enable-http2 annotation on an IngressController or the cluster Ingress config.
- Clients get HTTP/2 only on routes with their own certificate, never on the default wildcard certificate.
- The router uses HTTP/2 to pods only on re-encrypt routes; passthrough negotiates end to end.
- Check each hop with curl, openssl and grpcurl rather than trusting a browser.
- Next up is **WebSockets**, which covers how the router upgrades connections and keeps long lived sockets alive through timeouts and reloads.
