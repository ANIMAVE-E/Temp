# Passthrough termination

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-passthrough-termination

Aditya was a DevOps engineer at a payments company in Mumbai. Fourteen partner banks sent settlement instructions to one API every night, and each bank proved who it was with a client certificate, a setup called mutual TLS. For six years the Java service had handled this itself on four virtual machines. In March the team moved it to OpenShift, created an edge route for `settle.example.com`, and ran a quick test with curl. It returned 200, everyone signed off, and the old machines were switched off on a Friday.

That night 9,400 settlement calls failed. Every bank got `401 Unauthorized: no client certificate` from the app. The banks were sending their certificates correctly, but the router was ending TLS at the edge, so the certificates never reached the pods. Aditya's quick test had used a debug endpoint that skipped the certificate check. The next settlement window opened at 6 AM, and if instructions missed it, merchants across the country would be paid a day late. Aditya had a few hours to give the pods their TLS back.

![Map of this topic. A black header node reads Passthrough termination and points to six parts. How it works, the router reads SNI only. Mutual TLS, client certs reach the pod. Creating the route, with oc and YAML. What you give up, paths, cookies and headers. Preparing the pod, serving TLS yourself. And interview questions, what they really ask.](../images/openshift-passthrough-termination/1796025734963-762123666.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Passthrough Termination Is

> 💡 **In one line**
> 
> Passthrough termination means the OpenShift router never decrypts the traffic: it reads only the SNI host name from the start of the TLS handshake, then forwards the encrypted bytes untouched to a pod that serves TLS with its own certificate and key.

With edge and re-encrypt, the router is a TLS endpoint. It holds a certificate, finishes the handshake with the client and reads the HTTP request. With passthrough, the router is just a smart pipe. The TLS session runs directly between the client and your pod, so the pod sees everything the client sends in the handshake, including a client certificate.

That makes passthrough the right tool for a short list of jobs: mutual TLS that the app must verify itself, rules that say only the application may hold the private key, and protocols over TLS that are not plain HTTP. For an ordinary web app it is usually the wrong choice, as section 5 shows.

> With passthrough the router knows where the traffic is going, but never what it says.

---

## 2. How the Router Routes Traffic It Cannot Read

If the router cannot decrypt anything, how does it know which pod to send traffic to? The answer is SNI. The first message of every TLS handshake, the ClientHello, carries the host name in plain text.

![Flow of a passthrough connection in two rows. First row: the client sends a ClientHello with SNI, the router, highlighted in yellow, peeks at the SNI in TCP mode, and picks the backend by host name only. Second row: the router forwards the bytes untouched and still encrypted, highlighted in yellow, the pod completes the handshake with its own certificate and key, and the final black node shows traffic encrypted all the way from client to pod.](../images/openshift-passthrough-termination/1796025735754-659845358.png)

*The router looks at one field in the handshake and never touches the rest.*

1. The client connects to port 443 and sends a ClientHello with `settle.example.com` in SNI.
2. HAProxy, running in TCP mode for this route, inspects the SNI without completing any handshake.
3. It matches the host to the passthrough route and picks a pod IP behind the Service.
4. It opens a TCP connection to that pod and copies bytes in both directions.
5. The pod completes the TLS handshake, so the client sees the pod's certificate.

Two things follow from this. A client that does not send SNI, such as some very old Java or embedded clients, cannot reach a passthrough route at all. And since the router cannot see cookies, passthrough routes balance by client source IP by default, so one client keeps landing on the same pod.

---

## 3. Creating a Passthrough Route

The command is short because there is no certificate to attach. The router does not need one.

```bash
oc create route passthrough settle --service=settle --port=https \
  --hostname=settle.example.com -n payments

oc get route settle -n payments
```

On an OpenShift 4.16 cluster the result looks like this; your host will differ.

```plaintext
NAME     HOST/PORT            PATH   SERVICES   PORT    TERMINATION   WILDCARD
settle   settle.example.com          settle     https   passthrough   None
```

Here is the same route as YAML, with one useful annotation.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: settle
  namespace: payments
  annotations:
    haproxy.router.openshift.io/timeout-tunnel: "5m"
spec:
  host: settle.example.com
  to:
    kind: Service
    name: settle
    weight: 100
  port:
    targetPort: https
  tls:
    termination: passthrough
    insecureEdgeTerminationPolicy: None
```

*A passthrough route. There is no certificate, key or caCertificate, because the router never decrypts.*

- **port.targetPort:** must be the Service port where the pod serves TLS. Point it at a plain HTTP port and every handshake fails.
- **insecureEdgeTerminationPolicy:** can be `None` or `Redirect`. `Allow` is rejected, because the router cannot serve the app over plain HTTP.
- **timeout-tunnel:** for passthrough routes this annotation takes precedence over the normal timeout, which matters for long uploads and long lived connections.
- **spec.path:** is not allowed. The router cannot read the URL, so it cannot route by path.

---

## 4. Preparing the Pod: Serving TLS Yourself

All the TLS work the router did for an edge route now belongs to your pod. Aditya's pods needed three things: the server certificate for `settle.example.com` with its chain, the private key, and the bundle of partner bank CAs used to check client certificates.

```bash
oc create secret tls settle-tls --cert=settle-fullchain.crt --key=settle.key -n payments
oc create configmap partner-ca-bundle --from-file=ca-bundle.crt=partner-cas.pem -n payments
```

*The server certificate and key go into a TLS secret. The partner CA certificates are public, so a ConfigMap is fine.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: settle
  namespace: payments
spec:
  replicas: 3
  selector:
    matchLabels:
      app: settle
  template:
    metadata:
      labels:
        app: settle
    spec:
      containers:
        - name: settle
          image: quay.io/example/settle:4.2.0
          ports:
            - name: https
              containerPort: 8443
          env:
            - name: SERVER_PORT
              value: "8443"
            - name: SERVER_SSL_CERTIFICATE
              value: /tls/tls.crt
            - name: SERVER_SSL_CERTIFICATEPRIVATEKEY
              value: /tls/tls.key
            - name: SERVER_SSL_TRUSTCERTIFICATE
              value: /partner-ca/ca-bundle.crt
            - name: SERVER_SSL_CLIENTAUTH
              value: need
          readinessProbe:
            tcpSocket:
              port: https
            periodSeconds: 10
          volumeMounts:
            - name: tls
              mountPath: /tls
              readOnly: true
            - name: partner-ca
              mountPath: /partner-ca
              readOnly: true
      volumes:
        - name: tls
          secret:
            secretName: settle-tls
        - name: partner-ca
          configMap:
            name: partner-ca-bundle
---
apiVersion: v1
kind: Service
metadata:
  name: settle
  namespace: payments
spec:
  selector:
    app: settle
  ports:
    - name: https
      port: 8443
      targetPort: https
```

*The Spring Boot service reads PEM files directly. The environment variables map to server.ssl.certificate, server.ssl.certificate-private-key, server.ssl.trust-certificate and server.ssl.client-auth.*

- **The certificate must match the route host:** clients connect to `settle.example.com` and validate the pod's certificate against that name, not the Service name.
- **client-auth need:** makes the handshake fail unless the client presents a certificate signed by a CA in the bundle.
- **tcpSocket readiness probe:** an HTTPS probe would fail here, because the kubelet does not send a client certificate.
- **Renewal is now an app concern:** update the secret and make sure the app reloads the files or restarts with a rolling update.

---

## 5. What You Give Up

Passthrough is not the safe default it sounds like. Because the router cannot read HTTP, every HTTP level feature disappears for that route.

| Feature | Edge or re-encrypt | Passthrough |
|---|---|---|
| Path based routes | Yes | No, spec.path is not allowed |
| Sticky sessions with cookies | Yes | No, source IP balancing instead |
| X-Forwarded-For and Forwarded headers | Added by the router | None, the router cannot add headers |
| HSTS annotation | Yes | No, the app must send the header itself |
| Who manages the certificate | Platform team on the route | App team inside the pod |
| Client certificate reaches the app | No | Yes |

The missing client IP surprises people most. Behind passthrough, the pod's connection comes from the router, and there is no header to tell the app who the real client was. If the app needs client IPs for audit logs, plan for that before choosing passthrough.

> **Note**
> 
> OpenShift can also require client certificates at the router with `spec.clientTLS` on the IngressController. That setting applies to every route served by that IngressController, not just one app. When only one service needs mutual TLS and must decide itself which bank is calling, passthrough is the simpler fit.

---

## 6. Mutual TLS End to End

![Mutual TLS through a passthrough route in two rows. First row: the partner bank sends its client certificate, the router reads SNI only and does not decrypt, and the pod, highlighted in yellow, asks for a client certificate. Second row: the pod verifies the certificate against the partner CA bundle, highlighted in yellow, the app reads which bank is calling from the certificate, and the final black node shows the settlement accepted.](../images/openshift-passthrough-termination/1796025736690-780833682.png)

*The client certificate travels inside the encrypted stream, so only the pod can check it.*

Aditya tested three things from a Ubuntu 24.04 laptop: which certificate the client sees, a call with a bank's test certificate, and a call with no certificate. The outputs below are from that test; your names and dates will differ.

```bash
openssl s_client -connect settle.example.com:443 -servername settle.example.com </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer

curl -s --cert bank-a.crt --key bank-a.key https://settle.example.com/v1/health

curl -s https://settle.example.com/v1/health
```

```plaintext
subject=CN = settle.example.com
issuer=C = US, O = DigiCert Inc, CN = DigiCert Global G2 TLS RSA SHA256 2020 CA1
{"status":"UP"}
curl: (56) OpenSSL SSL_read: OpenSSL/3.0.13: error:0A00045C:SSL routines::tlsv13 alert certificate required, errno 0
```

- **First line:** the certificate comes from the pod, not from the cluster's default wildcard.
- **With a client certificate:** the handshake succeeds and the app answers.
- **Without one:** the pod ends the TLS 1.3 session with a *certificate required* alert before any HTTP is exchanged.

A different error, `wrong version number`, almost always means the route points at a port where the pod speaks plain HTTP. The pod replied to a ClientHello with an HTTP error page, and the client could not parse it as TLS.

---

## 7. Aditya's Fix, Step by Step

1. **Prove the cause:** the app logs showed no client certificate on any request, while the banks' logs showed certificates being sent.
2. **Give the pod its TLS:** created the `settle-tls` secret and the partner CA ConfigMap, and rolled out the Deployment on port 8443.
3. **Swap the route:** deleted the edge route and created a passthrough route for the same host pointing at the `https` port.
4. **Test like a bank:** called the real settlement endpoint with a test client certificate, and again without one to confirm the rejection.
5. **Replay the night:** asked the banks to resend the failed batch at 5:10 AM.

> 💡 **What changed**
> 
> The router stopped being a TLS endpoint for this one host and became a pipe. The client certificates that the banks had been sending all along finally reached the pods. All 9,400 instructions were processed before the 6 AM window, and the debug endpoint that skipped certificate checks was removed the same week.

---

## 8. Common Myths

**✅ Pros**

- Reality: passthrough removes paths, cookies, forwarded headers and HSTS at the router.
- Reality: edge routes are encrypted across the internet; passthrough is for specific needs.
- Reality: the router still reads SNI, so clients must send it.
- Reality: the app team now owns certificate renewal inside the pod.

**❌ Cons**

- Myth: passthrough is just edge with extra security, so use it everywhere.
- Myth: edge routes are unsafe, so every route should be passthrough.
- Myth: with passthrough the router sees nothing at all about the connection.
- Myth: passthrough means no one has to manage certificates.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing the route at a plain HTTP port | Clients see wrong version number errors | Target the port where the pod serves TLS |
| Pod certificate made for the Service name | Clients reject it with a name mismatch | Issue it for the route host name |
| Adding spec.path to a passthrough route | The route is rejected | Split hosts instead of paths |
| HTTPS readiness probe with client-auth need | Pods never become ready | Use a tcpSocket probe or a separate port |
| Expecting X-Forwarded-For in the app | Audit logs show only router IPs | Plan another way to record client IPs |

---

## 10. Interview Questions on This Topic

Passthrough questions usually test whether you know what the router can and cannot do.

| Question | What a strong answer includes |
|---|---|
| How does the router route passthrough traffic? | Reads SNI from the ClientHello in TCP mode, never decrypts |
| When would you choose passthrough? | App verified mutual TLS, key custody rules, TLS protocols that are not HTTP |
| What do you lose with passthrough? | Path routing, cookie stickiness, forwarded headers, HSTS annotation |
| Why can't passthrough use insecure policy Allow? | The router cannot serve the app's plain HTTP; only None or Redirect |
| Clients get wrong version number. Why? | Route targets a port where the pod speaks plain HTTP |

#### A weak answer and a strong one

> Passthrough is the most secure route type because the traffic is encrypted all the way, so I would use it for everything.

> With passthrough the HAProxy router reads only the SNI host name and forwards the encrypted stream to the pod, which holds its own certificate. I use it when the app must verify client certificates itself or when only the app may hold the key. The cost is losing path routing, cookies and forwarded headers. I moved a bank settlement API to passthrough because an edge route was stripping client certificates.

The second answer explains the mechanism, gives the right use cases, admits the trade offs and ends with real experience.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. In about 15 minutes you will see a pod serve its own certificate through a passthrough route. The service CA issues the pod's certificate, and go-httpbin serves HTTPS when given a certificate and key through `HTTPS_CERT_FILE` and `HTTPS_KEY_FILE`.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc new-app --image=ghcr.io/mccutchen/go-httpbin --name=secure
oc annotate service secure service.beta.openshift.io/serving-cert-secret-name=secure-tls
oc set volume deployment/secure --add --name=tls --type=secret --secret-name=secure-tls --mount-path=/tls
oc set env deployment/secure HTTPS_CERT_FILE=/tls/tls.crt HTTPS_KEY_FILE=/tls/tls.key
oc create route passthrough secure --service=secure
HOST=$(oc get route secure -o jsonpath='{.spec.host}')
sleep 30
openssl s_client -connect "$HOST:443" -servername "$HOST" </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer
curl -sk "https://$HOST/headers"
```

*curl -k is needed because the service CA certificate is made for the Service name, not the route host. That mismatch is exactly what the next check shows.*

- **First output:** the subject is `CN = secure.your-namespace.svc` and the issuer is `openshift-service-serving-signer`, proving the certificate came from the pod.
- **Second output:** the headers JSON has no `X-Forwarded-For` or `X-Forwarded-Proto`, because the router never saw the HTTP request.
- **Then try:** run `oc set env deployment/secure HTTPS_CERT_FILE- HTTPS_KEY_FILE-` so the pod falls back to plain HTTP, wait for the rollout, and watch openssl fail to read any certificate.

---

## 12. Key Takeaways

- Passthrough sends the encrypted stream to the pod; the router reads only SNI and never decrypts.
- The pod must serve TLS with a certificate for the route host, and owns its own renewal.
- It is the right choice for app verified mutual TLS and strict key custody, not for ordinary web apps.
- You lose path routes, cookie stickiness, forwarded headers and router HSTS.
- Insecure policy can only be None or Redirect, and clients must send SNI.
- Next up is **Re-encryption**, which keeps HTTP features at the router while still encrypting the hop to the pod.
