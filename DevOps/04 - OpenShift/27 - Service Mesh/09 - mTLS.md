# mTLS

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-mtls

Kartik was a DevOps engineer at a health insurance claims company in Chennai. Thirty eight services ran on OpenShift with Service Mesh installed, and everyone assumed that meant traffic was encrypted. Then a large bank that sold the company's policies sent its security auditors. On the second day, an auditor ran a packet capture on one worker node and showed Kartik customer names, policy numbers and claim amounts in readable text, flowing from the claims service to payments. The finding came with a deadline: fix it within 30 days or lose the partnership.

Kartik wanted to close it fast. On a Friday evening, a single YAML file switched the whole mesh to STRICT mutual TLS. By 9 PM, the nightly reconciliation report had failed for 12,000 claims, because an old reporting service in a namespace that had never joined the mesh could no longer call the claims API. The change was rolled back at midnight. The mesh had always been able to encrypt everything; the problem was that nobody had understood how **mTLS** worked in it, or how to turn it on without breaking callers.

![Map of this topic. A black header node reads mTLS and points to six parts in a dashed box. What mTLS is, both sides prove identity. Mesh certificates, SPIFFE IDs and 24 hour rotation. PeerAuthentication, PERMISSIVE versus STRICT. Rolling out STRICT, Kartik's safe migration. Verifying it with certificates, metrics and tests. And interview questions, what they really ask.](../images/openshift-mtls/1796031754305-113451723.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What mTLS Is

> 💡 **In one line**
> 
> Mutual TLS (mTLS) is TLS where both the client and the server present certificates and verify each other, so every connection is encrypted and each side knows exactly which workload is on the other end; in OpenShift Service Mesh, the sidecars do this for you with certificates the mesh issues and rotates.

Normal TLS, the kind your browser uses, is one way. The server proves it is `bank.example.com`, but the server has no idea who the client is. In **mutual** TLS, the client also presents a certificate. Inside a mesh this matters because a service should not just accept a request; it should know that the request really came from the claims service and not from some pod that got into the network.

The best part is where it happens. The application talks plain HTTP to its own sidecar on localhost. The sidecar wraps the connection in mTLS, the other sidecar unwraps it, and the receiving app gets plain HTTP again. No code change, no certificate files in your Java app.

![mTLS between two services in two rows. Top row: the claims sidecar presents its certificate, the payments sidecar checks it and sends its own, and both verify with the mesh root CA, highlighted in yellow. Bottom row: an encrypted channel is set up and identities are now known, highlighted in yellow, and the apps see plain HTTP with no code change, shown in black.](../images/openshift-mtls/1796031756566-44841423.png)

*The handshake happens between sidecars. The apps never see a certificate.*

---

## 2. Where the Certificates Come From

Every workload in the mesh gets its own certificate, and the identity in it comes from the Kubernetes service account, not the IP address. The identity is written as a **SPIFFE ID** in the certificate's Subject Alternative Name, like `spiffe://cluster.local/ns/claims/sa/claims`. Pods come and go and IPs change, but the service account stays the same.

![Certificate lifecycle in two rows. Top row: istio-agent in the pod makes a private key and a certificate signing request, istiod acting as the CA signs it with a SPIFFE ID, highlighted in yellow, and Envoy gets the certificate through SDS, the secret discovery service. Bottom row: the certificate is valid for 24 hours and the key never leaves the pod, then it is renewed before expiry with no restart needed, shown in black.](../images/openshift-mtls/1796031758462-951956736.png)

*Certificates are short lived and renewed automatically, so there is nothing to rotate by hand.*

- **istiod as CA:** by default istiod signs workload certificates with a self signed root it creates. Most companies plug in their own intermediate CA, for example through cert-manager, so mesh certificates chain to the company root.
- **Short lifetime:** workload certificates last 24 hours by default and are renewed well before expiry. A stolen certificate is useful for a day at most.
- **Root of trust:** every namespace in the mesh gets a ConfigMap called `istio-ca-root-cert` that the sidecars use to verify peers.

You can see a sidecar's live certificate directly. The output below is from an OpenShift 4.18 cluster running OpenShift Service Mesh 3; serial numbers and dates will differ on yours.

```bash
istioctl proxy-config secret deploy/claims -n claims
```

```plaintext
RESOURCE NAME     TYPE           STATUS     VALID CERT     SERIAL NUMBER                        NOT AFTER                NOT BEFORE
default           Cert Chain     ACTIVE     true           6d3c5f0a9b8e7d6c5b4a39281706f5e4     2026-12-01T09:14:22Z     2026-11-30T09:12:22Z
ROOTCA            CA             ACTIVE     true           1f2e3d4c5b6a79880716253443526170     2036-11-12T05:01:10Z     2026-11-14T05:01:10Z
```

Notice the workload certificate is valid for exactly one day, while the root lasts ten years. To read the SPIFFE ID inside it, decode the certificate.

```bash
istioctl proxy-config secret deploy/claims -n claims -o json \
  | jq -r '.dynamicActiveSecrets[0].secret.tlsCertificate.certificateChain.inlineBytes' \
  | base64 -d \
  | openssl x509 -noout -ext subjectAltName
```

```plaintext
X509v3 Subject Alternative Name: critical
    URI:spiffe://cluster.local/ns/claims/sa/claims
```

---

## 3. PeerAuthentication: PERMISSIVE vs STRICT

The server side of mTLS is controlled by a `PeerAuthentication` resource. It decides what a workload *accepts*. On the client side, Istio's **auto mTLS** already sends mTLS whenever the destination has a sidecar, so in most meshes you only write PeerAuthentication.

| Mode | What the server sidecar accepts | When to use it |
|---|---|---|
| PERMISSIVE | Both mTLS and plain text | Default; during migration |
| STRICT | Only mTLS from mesh workloads | The goal for production |
| DISABLE | Plain text only | Rare; debugging or special ports |
| UNSET | Inherits from the parent policy | Workload or namespace overrides |

This table explains the audit finding. PERMISSIVE is the default, so the claims to payments traffic was mTLS whenever both had sidecars, but any caller without a sidecar, like the old reporting service, sent plain text and was accepted. The auditor's capture caught exactly that kind of flow.

#### Three scopes, most specific wins

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: istio-system
spec:
  mtls:
    mode: STRICT
```

*Mesh wide: a policy named default in the root namespace, istio-system in a standard OpenShift Service Mesh 3 install.*

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: claims
spec:
  mtls:
    mode: PERMISSIVE
```

*Namespace wide: overrides the mesh policy for everything in the claims namespace.*

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: claims-api
  namespace: claims
spec:
  selector:
    matchLabels:
      app: claims
  mtls:
    mode: STRICT
  portLevelMtls:
    9090:
      mode: PERMISSIVE
```

*Workload wide: only pods labelled app: claims, with one port left PERMISSIVE. Port level settings need a selector.*

> **Note**
> 
> Older OpenShift Service Mesh 2 control planes also had an mTLS switch in the ServiceMeshControlPlane resource. In version 3 that resource is gone, and PeerAuthentication is the one way to set it.

---

## 4. Finding Plain Text Traffic Before You Switch

Kartik's Friday mistake was switching to STRICT without knowing who still sent plain text. The mesh already records this. Every request metric has a `connection_security_policy` label set by the receiving sidecar.

```plaintext
sum by (source_workload, source_workload_namespace, destination_workload) (
  rate(istio_requests_total{reporter="destination", connection_security_policy!="mutual_tls"}[30m])
)
```

*PromQL to run in the OpenShift console under Observe, Metrics, or in Prometheus. Any row is a caller that will break under STRICT.*

```plaintext
source_workload="unknown", source_workload_namespace="unknown", destination_workload="claims"    0.42
```

A source of `unknown` means the caller has no sidecar, so the mesh cannot even name it. That was the reporting service. Kiali shows the same thing visually: turn on the Security display option in the traffic graph and mTLS edges get a lock icon while plain text edges do not.

---

## 5. Rolling Out STRICT Safely

Here is the order Kartik used the second time. It took four working days and caused zero failed requests.

1. **Check the default:** `oc get peerauthentication -A` to confirm nothing is already set, or what is.
2. **Find plain text callers:** run the PromQL query over a full day so nightly jobs show up.
3. **Bring callers into the mesh:** label the reports namespace for injection and run `oc rollout restart deployment -n reports` so pods get sidecars.
4. **Go STRICT one namespace at a time:** start with a low risk namespace, watch error rates for a day, then the next.
5. **Make it mesh wide:** once every namespace is STRICT, apply the istio-system default and remove the namespace copies.
6. **Keep exceptions narrow:** a workload and port level PERMISSIVE policy with an owner and an end date, never a whole namespace.

```bash
oc label namespace reports istio-injection=enabled
oc rollout restart deployment -n reports
oc get pods -n reports
```

*The label works when the mesh's Istio resource is named default; revision based installs use istio.io/rev instead.*

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
report-api-6f7c9d8b4c-8kq2z   2/2     Running   0          41s
report-api-6f7c9d8b4c-tn5vw   2/2     Running   0          38s
```

2/2 means each pod now has the app container and the sidecar, so the reporting service sends mTLS automatically.

---

## 6. Proving STRICT Is Working

The auditors did not want screenshots of YAML. They wanted proof that plain text is refused. A pod without a sidecar makes a good test client.

```bash
oc apply -f mesh-strict.yaml
oc get peerauthentication -A
oc run mtls-test -n default --image=curlimages/curl:8.11.1 --restart=Never -it --rm \
  -- curl -sS -o /dev/null -w '%{http_code}\n' http://claims.claims.svc:8080/health
```

*The default namespace is not in the mesh, so this pod sends plain text.*

```plaintext
NAMESPACE      NAME      MODE     AGE
istio-system   default   STRICT   12s
curl: (56) Recv failure: Connection reset by peer
000
pod "mtls-test" deleted
```

The same call from a pod inside the mesh returns 200, because its sidecar does the mTLS handshake. Kartik ran the auditor's packet capture again on the same node: the traffic between claims and payments was now TLS records, with nothing readable.

> 💡 **Encrypted is not the same as allowed**
> 
> STRICT mTLS proves who is calling and encrypts the call. It does not decide whether that caller is allowed. Any mesh workload can still call claims. Limiting that is the job of authorization policies, which use the SPIFFE identity mTLS gives you.

---

## 7. Common Myths

**✅ Pros**

- Reality: the default is PERMISSIVE, which still accepts plain text from callers without sidecars.
- Reality: mTLS gives identity and encryption; authorization policies decide who may call.
- Reality: the sidecars handle certificates, so the app keeps speaking plain HTTP to localhost.
- Reality: certificates live 24 hours and rotate automatically with no restarts.

**❌ Cons**

- Myth: installing a service mesh means every call is encrypted from day one.
- Myth: once mTLS is STRICT, services are fully protected from each other.
- Myth: every app needs TLS libraries and certificate files for mTLS.
- Myth: mesh certificates must be renewed by hand once a year.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Switching the whole mesh to STRICT in one go | Callers without sidecars fail instantly | Find plain text callers first, then go namespace by namespace |
| OpenShift Route straight to a STRICT app | The router sends plain text and gets connection resets | Send outside traffic through an ingress gateway |
| DestinationRule with tls mode DISABLE | Client sends plain text to a STRICT server and fails | Leave tls unset and rely on auto mTLS |
| Port level policy without a selector | The setting is ignored | Add a workload selector with portLevelMtls |
| Treating STRICT as access control | Any mesh workload can still call any service | Add AuthorizationPolicy rules |
| Querying metrics for one hour only | Nightly or weekly jobs are missed | Look at a full day or a full week |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| TLS vs mTLS? | One way server proof versus both sides presenting and verifying certificates |
| How does a workload get its identity? | Service account based SPIFFE ID in a cert signed by istiod, delivered by SDS, 24 hour lifetime |
| PERMISSIVE vs STRICT? | PERMISSIVE accepts plain text too and is the default; STRICT accepts only mTLS |
| How do you move a live mesh to STRICT? | Metrics on connection_security_policy, add callers to the mesh, namespace by namespace, then mesh wide |
| Does STRICT mTLS stop service A calling service B? | No; it authenticates and encrypts. AuthorizationPolicy controls access |

#### A weak answer and a strong one

> mTLS encrypts traffic between services in Istio. You just enable it.

> mTLS means both sidecars present certificates, so traffic is encrypted and each side knows the other's SPIFFE identity, which comes from its service account. istiod issues 24 hour certificates and rotates them. The default is PERMISSIVE, so we found plain text callers with the connection_security_policy metric, added them to the mesh, moved namespaces to STRICT one by one and then set a mesh wide default. Then we added authorization policies, because mTLS alone does not limit who can call whom.

The strong answer covers identity, the default mode trap, a safe rollout and the limit of mTLS, all in under a minute.

---

## 10. Kartik's Audit, Closed Properly

On day 12 of the 30 day deadline, Kartik sent the bank's auditors three things: the mesh wide STRICT PeerAuthentication, a packet capture showing only TLS between services, and the PromQL query returning no rows for a full week. The reconciliation report ran every night through the change without a single failed claim. The auditors closed the finding, and the bank renewed the partnership the following quarter.

The YAML that fixed it was seven lines long. The four days of work were in knowing who would break and bringing them into the mesh first.

---

## 11. Try This Today

Everything here runs free on a laptop with kind and upstream Istio, which uses the same PeerAuthentication API.

- **Set up:** create a kind cluster, run `istioctl install --set profile=demo -y` and create two namespaces, `mesh` with `istio-injection=enabled` and `legacy` without it.
- **Deploy:** run the Istio `httpbin` and `curl` samples in both namespaces.
- **Test PERMISSIVE:** curl httpbin in the mesh namespace from both curl pods; both get 200.
- **Go STRICT:** apply a STRICT PeerAuthentication to the mesh namespace and repeat. The legacy pod now gets a connection reset.
- **Inspect:** run `istioctl proxy-config secret` on the httpbin pod and decode its SPIFFE ID with openssl.

---

## 12. Key Takeaways

- mTLS means both sides present and verify certificates, giving encryption plus workload identity.
- Sidecars do the work, so apps keep speaking plain HTTP on localhost.
- Identities are SPIFFE IDs from service accounts, in 24 hour certificates that istiod issues and rotates.
- The default is PERMISSIVE; find plain text callers with the connection_security_policy metric before going STRICT.
- STRICT mTLS authenticates and encrypts, but it does not decide who may call whom.
- Next up is **Security policies**, which shows how AuthorizationPolicy uses these identities to allow or deny calls between services.
