# Passthrough

*OpenShift › OpenShift Routes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-passthrough

Vihaan worked on the platform team of a payments aggregator in Pune. Every night at 11 PM a partner bank pushed a settlement file to the `settlement` service on OpenShift, roughly 18,000 transactions worth about ₹3.6 crore. The bank had one strict rule: its servers would connect only with **mutual TLS**. The bank presents a client certificate, the settlement service checks it, and no box in the middle is allowed to decrypt the traffic.

The service was exposed with an edge route, so the OpenShift router terminated TLS and sent plain HTTP to the pods. The bank's client certificate stopped at the router and never reached the app. Every call came back `401 Unauthorized`, and for four nights in a row the operations team uploaded the settlement files by hand over SFTP. On the fifth day the bank's security team sent a one line email: the router decrypting traffic broke their policy anyway. Vihaan needed TLS to travel all the way to the pod untouched. That is exactly what a passthrough route does.

![Map of this topic. A black header node, Passthrough, points to six parts. TLS goes to the pod, the router never decrypts. SNI based routing, HAProxy in TCP mode. Creating the route, with oc and YAML. The pod side, certificate, key and client CA. What you give up, paths, cookies and headers. And interview questions, what they really ask.](../images/openshift-passthrough/1796025094258-71864884.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Passthrough Route Is

> 💡 **In one line**
> 
> A passthrough route is an OpenShift Route with `tls.termination: passthrough`, where the router forwards the encrypted TLS stream to the pod without decrypting it, so the application holds the certificate and key and does the whole TLS handshake itself.

OpenShift has three kinds of secure routes. With **edge**, TLS ends at the router. With **re-encrypt**, TLS ends at the router and a second TLS connection goes to the pod. With **passthrough**, TLS does not end at the router at all. The router behaves like a smart TCP switch: it looks at the host name the client asks for and pipes the bytes to the right pods.

Because nothing in the middle decrypts the traffic, passthrough is the natural fit for mutual TLS at the app, for strict end to end encryption rules, and for TLS protocols that are not HTTP, as long as the client sends a host name.

> With passthrough, the router knows where the traffic is going but has no idea what it says.

---

## 2. How the Router Routes Traffic It Cannot Read

If the router cannot decrypt anything, how does it know which app the traffic is for? The answer is **SNI**, Server Name Indication. In the very first TLS message, the ClientHello, the client names the host it wants in plain text, for example `settlement.apps.prod.example.in`. The router reads that one field and nothing else.

![Path of a passthrough connection from top to bottom. The bank server opens TLS with a client certificate. A cloud load balancer passes port 443 as plain TCP. The router pod, HAProxy, highlighted in yellow, reads only the SNI host name. The be_tcp backend, also yellow, balances by source IP by default. The settlement pod, in black, terminates TLS on port 8443.](../images/openshift-passthrough/1796025095498-714554210.png)

*The router reads the SNI host name from the ClientHello and forwards the encrypted bytes untouched.*

- **TCP mode:** the router's HAProxy frontend on port 443 runs in TCP mode, peeks at the ClientHello and matches the SNI against passthrough routes first.
- **Backend:** each passthrough route becomes a backend named like `be_tcp:payments-prod:settlement`, with one server line per ready pod IP.
- **Balancing:** since there are no cookies to read, passthrough backends balance by `source` IP by default, so one client tends to stick to one pod.
- **Health:** the router can only check that the pod's TCP port accepts connections. HTTP level checks are the job of your readiness probe.

---

## 3. Creating a Passthrough Route With oc

The quickest way is `oc create route passthrough`. You do not pass any certificate flags, because the router does not need one for this route.

```bash
oc create route passthrough settlement \
  --service=settlement \
  --port=https \
  --hostname=settlement.apps.prod.example.in \
  --insecure-policy=Redirect \
  -n payments-prod
oc get route settlement -n payments-prod
```

*`--port` names the Service port that serves TLS. `--insecure-policy=Redirect` sends plain HTTP on port 80 to HTTPS.*

On an OpenShift 4.18 cluster the output looks like this; your host names will differ.

```plaintext
route.route.openshift.io/settlement created
NAME         HOST/PORT                         PATH   SERVICES     PORT    TERMINATION            WILDCARD
settlement   settlement.apps.prod.example.in          settlement   https   passthrough/Redirect   None
```

The `TERMINATION` column is the first thing to check during an incident. If it says `edge`, the app will never see the client certificate, no matter how you configure the app.

---

## 4. The Route YAML, Field by Field

In Git you keep the YAML, not the command. This is the same route as a manifest.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: settlement
  namespace: payments-prod
spec:
  host: settlement.apps.prod.example.in
  to:
    kind: Service
    name: settlement
    weight: 100
  port:
    targetPort: https
  tls:
    termination: passthrough
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None
```

*settlement-route.yaml*

- **spec.host:** the name clients put in SNI. It must match a name on the pod's certificate, or clients will reject the handshake.
- **spec.port.targetPort:** the Service port name or number that speaks TLS. Pointing it at a plain HTTP port is the classic passthrough bug.
- **tls.termination:** `passthrough`. The other values are `edge` and `reencrypt`.
- **insecureEdgeTerminationPolicy:** only `None` or `Redirect` are accepted for passthrough. `Allow` is rejected, because the router cannot serve the app over plain HTTP for a TLS only backend.
- **No certificate fields:** leave out `certificate`, `key`, `caCertificate` and `destinationCACertificate`. The API rejects them on a passthrough route.
- **No path:** `spec.path` must be empty. The router cannot see URLs inside encrypted traffic.

---

## 5. Making the Pod Serve TLS

With passthrough, all the TLS work moves into your pod. The certificate must be valid for the public host name, because the bank sees it directly. The service serving certificates that OpenShift generates are for names like `settlement.payments-prod.svc` and are signed by an internal CA, so outside clients will not trust them here.

```bash
oc create secret generic settlement-tls \
  --from-file=tls.crt=settlement.crt \
  --from-file=tls.key=settlement.key \
  --from-file=client-ca.crt=bank-ca.pem \
  -n payments-prod
```

*One secret holds the server certificate, its key and the bank's CA used to verify client certificates.*

The Spring Boot app reads PEM files directly, using Spring Boot's standard `server.ssl.*` properties set through environment variables.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: settlement
  namespace: payments-prod
spec:
  selector:
    app: settlement
  ports:
    - name: https
      port: 8443
      targetPort: 8443
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: settlement
  namespace: payments-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: settlement
  template:
    metadata:
      labels:
        app: settlement
    spec:
      containers:
        - name: app
          image: quay.io/example/settlement:2.4.1
          ports:
            - containerPort: 8443
              name: https
          env:
            - name: SERVER_PORT
              value: "8443"
            - name: SERVER_SSL_CERTIFICATE
              value: /etc/tls/tls.crt
            - name: SERVER_SSL_CERTIFICATE_PRIVATE_KEY
              value: /etc/tls/tls.key
            - name: SERVER_SSL_TRUST_CERTIFICATE
              value: /etc/tls/client-ca.crt
            - name: SERVER_SSL_CLIENT_AUTH
              value: need
          volumeMounts:
            - name: tls
              mountPath: /etc/tls
              readOnly: true
          readinessProbe:
            tcpSocket:
              port: 8443
            periodSeconds: 10
      volumes:
        - name: tls
          secret:
            secretName: settlement-tls
```

*settlement-app.yaml: the Service port is named https so the route can point at it.*

`SERVER_SSL_CLIENT_AUTH=need` makes the app refuse any client without a certificate signed by the bank's CA. That check now happens inside the pod, which is what the bank asked for. Certificate renewal is also now your job: when the certificate changes, update the secret and restart the pods, or let cert-manager manage the secret.

---

## 6. Testing It From Outside the Cluster

First prove that the certificate a client receives is the pod's own, not the router's default certificate.

```bash
openssl s_client -connect settlement.apps.prod.example.in:443 \
  -servername settlement.apps.prod.example.in </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -enddate
```

From a RHEL 9 jump host with OpenSSL 3 the output looks like this:

```plaintext
subject=CN=settlement.apps.prod.example.in
issuer=C=IN, O=Example Payments, CN=Example Payments Issuing CA
notAfter=Mar 14 23:59:59 2027 GMT
```

If the issuer says something like `CN=ingress-operator@1729500000`, you are seeing the router's default wildcard certificate. Either the route is not passthrough, or the client did not send SNI. Next, call the app with and without a client certificate.

```bash
curl -s --cacert example-ca.pem \
  --cert bank-client.crt --key bank-client.key \
  https://settlement.apps.prod.example.in/actuator/health
curl -s --cacert example-ca.pem \
  https://settlement.apps.prod.example.in/actuator/health
```

```plaintext
{"status":"UP"}
curl: (56) OpenSSL SSL_read: OpenSSL/3.0.7: error:0A00045C:SSL routines::tlsv13 alert certificate required, errno 0
```

The first call succeeds. The second is refused by the pod during the TLS handshake with *certificate required*. That error proves the TLS session really ends inside the app.

---

## 7. What You Give Up, and When to Pick Something Else

Passthrough is powerful, but the router becomes blind. Everything that needs to read HTTP stops working at the router.

| Feature | Edge | Re-encrypt | Passthrough |
|---|---|---|---|
| Where TLS ends | Router | Router, then again at pod | Pod |
| Certificate lives on | Route or default cert | Route plus pod | Pod only |
| Path based routing | Yes | Yes | No |
| Sticky cookie sessions | Yes | Yes | No, source IP balancing |
| X-Forwarded-For header | Added by router | Added by router | Not possible |
| Client certificate at the app | No | No | Yes |
| HTTP/2 or gRPC end to end | Depends on router settings | Depends on router settings | Yes, negotiated by the pod |

The client IP problem matters for audit logs. The pod sees connections from the router's IP, and there is no header to carry the real IP. Some teams turn on the PROXY protocol on the Ingress Controller for this, but that only works when the load balancer in front supports it, so check your platform first.

![Decision flow for choosing a route type. First question, in yellow: must the app itself see the TLS session? If yes, choose passthrough, shown in black, where the pod holds the certificate and key. If no, second question in yellow: must traffic stay encrypted inside the cluster? If yes, choose re-encrypt, where the router decrypts and encrypts again. If no, choose edge, where the router terminates TLS.](../images/openshift-passthrough/1796025096266-484605293.png)

*Pick passthrough only when the app itself must own the TLS session.*

---

## 8. Vihaan's Fix, Step by Step

Here is how Vihaan moved the settlement service in one change window of about 30 minutes.

1. **Get the right certificate:** requested a certificate for `settlement.apps.prod.example.in` from the company CA, and got the bank's CA file for client checks.
2. **Create the secret:** stored the certificate, key and bank CA in `settlement-tls`.
3. **Turn on TLS in the app:** set the `SERVER_SSL_*` variables, changed the Service port to 8443 named `https`, and rolled out.
4. **Swap the route:** deleted the edge route and applied the passthrough YAML from Git.
5. **Test from outside:** ran `openssl s_client` to confirm the pod's certificate and `curl` with the bank's test client certificate.
6. **Tell the bank:** shared the new server certificate chain so the bank could pin it.

At 11 PM that night the settlement push went through automatically. All 18,000 transactions were posted in under 3 minutes, and nobody touched SFTP again.

> 💡 **What changed**
> 
> The app code barely changed. Vihaan moved the TLS boundary from the router into the pod. Once the TLS session ended inside the settlement service, the client certificate arrived where the check lived, and the bank's no decryption rule was met.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: passthrough routes by SNI, so many apps share one router on port 443.
- Reality: the router still balances across pods, using source IP instead of cookies.
- Reality: you can test it end to end with openssl and curl in minutes.
- Reality: it is the right tool only when the app must own TLS; most web apps are better on edge or re-encrypt.

**❌ Cons**

- Myth: passthrough needs a separate load balancer for each app.
- Myth: passthrough means no load balancing at all.
- Myth: you cannot debug what you cannot decrypt.
- Myth: passthrough is always the most secure choice.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing the route at a plain HTTP port | Handshake fails and clients see connection errors | Target the Service port that serves TLS |
| Using the service serving certificate | External clients do not trust the internal CA | Use a certificate for the public host name |
| Adding spec.path to the route | The API rejects it; the router cannot read URLs | Route by host name, or use re-encrypt |
| Expecting X-Forwarded-For in logs | Every request appears to come from the router | Plan for PROXY protocol or log at the edge |
| Forgetting certificate expiry | The app breaks when its own certificate expires | Use cert-manager or a renewal alert |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a passthrough route? | Router forwards encrypted bytes; the pod terminates TLS and holds the key |
| How does the router route traffic it cannot decrypt? | SNI in the ClientHello, HAProxy TCP mode |
| When would you pick passthrough over re-encrypt? | Mutual TLS at the app, no decryption policies, non HTTP TLS |
| What breaks with passthrough? | Paths, sticky cookies, forwarded headers; balancing falls back to source IP |
| A client gets the default router certificate. Why? | Route is not passthrough, or the client is not sending SNI |

#### A weak answer and a strong one

> Passthrough is the most secure route type because the traffic is encrypted.

> With passthrough the router reads only the SNI host name and pipes the TLS stream to the pod, which holds the certificate and finishes the handshake. I would use it when the app must verify client certificates itself, like a bank integration with mutual TLS. The trade off is that the router loses paths, cookies and X-Forwarded-For, so for normal web apps I prefer edge or re-encrypt.

The strong answer explains the mechanism, gives a real reason to choose it and names the trade off. Interviewers listen for that trade off.

---

## 11. Try This Today

You can practise this for free on the Developer Sandbox for Red Hat OpenShift or on a local OpenShift Local (CRC) cluster.

- **Make a certificate:** run `openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=demo" -keyout tls.key -out tls.crt` for a quick self signed pair.
- **Run a TLS app:** deploy any image that serves HTTPS on 8443 with that pair mounted from a secret, and a Service port named `https`.
- **Expose it:** run `oc create route passthrough demo --service=demo --port=https` and note the generated host.
- **Check it:** use `openssl s_client -connect HOST:443 -servername HOST` and confirm you see `subject=CN=demo`, not the router certificate.
- **Break it:** add `spec.path: /api` to the route with `oc edit` and read the error message the API returns.

---

## 12. Key Takeaways

- A passthrough route sends the encrypted TLS stream straight to the pod; the router never decrypts it.
- The router routes by the SNI host name in the ClientHello, in HAProxy TCP mode.
- The pod holds the certificate and key, and it must be valid for the public host name.
- Passthrough loses paths, cookies and forwarded headers, and balances by source IP by default.
- Use it for mutual TLS at the app and strict no decryption rules; prefer edge or re-encrypt for normal web apps.
- Next up is **Re-encryption**, which shows how the router can read HTTP and still keep traffic encrypted all the way to the pod.
