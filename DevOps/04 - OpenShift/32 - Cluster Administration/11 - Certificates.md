# Certificates

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-certificates-2

Yuvan ran the platform team at a logistics company in Pune that tracked 18,000 delivery vans across Maharashtra. Everything ran on an on premises OpenShift 4.16 cluster with 3 control plane nodes and 11 workers. One Monday, the security team shared an internal audit report with 37 findings. Number one on the list: the web console and the API were using self signed certificates, and every one of the 46 developers had simply learned to click past the red "Your connection is not private" page.

It got worse. Fourteen CI pipelines logged in with `oc login --insecure-skip-tls-verify=true`, which means a fake API server could have stolen their tokens without anyone noticing. Then, two weeks earlier, a planned power shutdown of the data centre had stretched to 19 days, and when the cluster came back, four workers sat in NotReady for an hour until someone found a pile of pending certificate requests. The auditor gave Yuvan 30 days to fix all of it.

![Map of this topic. A black header node called Certificates points to a dashed box with six parts. Who owns what, platform versus admin certificates, in yellow. API and ingress certs, replacing the self signed ones, in yellow. Checking expiry with openssl and annotations. Service CA, free TLS inside the cluster. Node CSRs after a long shutdown. And interview questions, what they really ask, in grey.](../images/openshift-certificates-2/1796029973481-898999330.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Certificates Mean for a Cluster Admin

> 💡 **In one line**
> 
> Cluster certificates are the TLS certificates that let every part of OpenShift prove its identity, and as an admin your job is to replace the two public facing ones (the API and the *.apps wildcard) with trusted ones, keep an eye on expiry, and let the operators rotate everything else.

A fresh OpenShift cluster contains well over a hundred certificates. etcd members talk to each other over TLS. Every kubelet has a client certificate to reach the API and a serving certificate so the API can reach it. The API server, the OAuth server and the router all serve TLS. The installer creates private signers for all of this, so the cluster works on day one without any certificate from you.

The catch is that those signers are private. Laptops and CI runners do not trust them, which is exactly why Yuvan's developers saw browser warnings. Replacing the public facing certificates is a normal day two task, and Red Hat documents it as a supported procedure.

---

## 2. Who Owns Which Certificate

The most useful thing to learn first is which certificates you should touch and which you should leave alone.

![Diagram of certificate ownership. A black node called OpenShift cluster certificates splits into three branches. Platform managed, covering etcd, kubelet and the internal API, leads to rotated by operators, you only watch them. Service CA, for service to service TLS, leads to annotation driven, the secret appears by itself. Admin owned, covering the API URL and the *.apps wildcard, highlighted in yellow, leads to you bring and renew, a secret plus a patch, also in yellow.](../images/openshift-certificates-2/1796029975078-597369194.png)

*Only the yellow branch is your job. The other two are handled by operators.*

| Certificate | Who manages it | What you do |
|---|---|---|
| etcd, kube-apiserver internal, kubelet | Platform operators, rotated automatically | Monitor; never replace by hand |
| Service CA and service serving certs | service-ca operator | Add an annotation to a Service |
| API server URL (port 6443) | You, through the APIServer resource | Add a named certificate |
| *.apps wildcard (console, OAuth, routes) | You, through the IngressController | Set defaultCertificate |
| Corporate CA trust for the cluster | You, through the Proxy resource | Set trustedCA |
| Installer admin kubeconfig | Nobody, long lived client cert | Lock it away like a root password |

> **Note**
> 
> The admin kubeconfig that the installer writes uses a client certificate for system:admin with a lifetime of about ten years, and there is no simple way to revoke it. Keep it in a vault and log in with real identity providers for daily work.

---

## 3. Checking What a Certificate Says

Before changing anything, Yuvan wanted to see what the API was actually serving. `openssl` answers that from any machine that can reach port 6443.

```bash
echo | openssl s_client -connect api.prod.fleet.internal:6443 -servername api.prod.fleet.internal 2>/dev/null \
  | openssl x509 -noout -subject -issuer -enddate
```

*`s_client` fetches the certificate the server presents; `x509` prints who it is for, who signed it and when it expires.*

On Yuvan's cluster, before the fix, the output looked like this; your names and dates will differ.

```plaintext
subject=CN=api.prod.fleet.internal
issuer=OU=openshift, CN=kube-apiserver-lb-signer
notAfter=Dec 29 04:10:40 2026 GMT
```

The issuer `kube-apiserver-lb-signer` is one of the installer's private signers. No laptop trusts it, so the browser complains and CI jobs need the insecure flag.

#### Listing the soonest expiring cluster certificates

Secrets that hold certificates managed by OpenShift carry an annotation called `auth.openshift.io/certificate-not-after`. Sorting on it gives a quick expiry report.

```bash
#!/usr/bin/env bash
set -euo pipefail
oc get secrets -A -o json \
  | jq -r '.items[]
      | select(.metadata.annotations["auth.openshift.io/certificate-not-after"] != null)
      | [.metadata.annotations["auth.openshift.io/certificate-not-after"], .metadata.namespace, .metadata.name]
      | @tsv' \
  | sort \
  | head -n 6
```

*A read only report. It needs cluster wide read access to secrets, so run it as a cluster admin.*

```plaintext
2026-12-21T04:10:33Z	openshift-kube-apiserver	aggregator-client
2026-12-28T04:10:31Z	openshift-kube-apiserver-operator	aggregator-client-signer
2027-01-09T11:42:07Z	openshift-kube-apiserver	check-endpoints-client-cert-key
2027-01-09T11:42:08Z	openshift-kube-apiserver	kubelet-client
2027-01-21T04:10:35Z	openshift-kube-controller-manager	kube-controller-manager-client-cert-key
2027-01-21T04:10:36Z	openshift-kube-scheduler	kube-scheduler-client-cert-key
```

Do not panic at dates only weeks away. Many internal certificates are deliberately short lived and the operators rotate them well before expiry. What matters is that the dates keep moving forward. A date in the past, or one that stops moving, is the real alarm.

---

## 4. Replacing the API Server Certificate

Yuvan asked the corporate PKI team for a certificate for `api.prod.fleet.internal`, signed by the company root CA that is already pushed to every laptop. The file must contain the full chain: server certificate first, then intermediates.

```bash
oc create secret tls api-cert \
  --cert=api-fullchain.crt --key=api.key -n openshift-config
oc patch apiserver cluster --type=merge -p \
  '{"spec":{"servingCerts":{"namedCertificates":[{"names":["api.prod.fleet.internal"],"servingCertificate":{"name":"api-cert"}}]}}}'
oc get clusteroperator kube-apiserver -w
```

*The secret must live in `openshift-config`. The patch tells the API server to serve it for that exact host name.*

The same change as YAML, which is better for Git:

```yaml
apiVersion: config.openshift.io/v1
kind: APIServer
metadata:
  name: cluster
spec:
  servingCerts:
    namedCertificates:
      - names:
          - api.prod.fleet.internal
        servingCertificate:
          name: api-cert
```

The kube-apiserver operator now rolls out a new revision, one control plane node at a time. The output on Yuvan's cluster while it watched:

```plaintext
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
kube-apiserver   4.16.21   True        True          False      12s     NodeInstallerProgressing: 1 node is at revision 18; 2 nodes are at revision 17
kube-apiserver   4.16.21   True        True          False      4m      NodeInstallerProgressing: 2 nodes are at revision 18; 1 node is at revision 17
kube-apiserver   4.16.21   True        False         False      9m      NodeInstallerProgressing: 3 nodes are at revision 18
```

> **Note**
> 
> Never add a named certificate for `api-int`, the internal API name. Nodes and operators trust the internal signer for that name, and replacing it can cut nodes off from the control plane.

---

## 5. Replacing the *.apps Wildcard Certificate

The console, the OAuth login page and every default route are served by the router under `*.apps.prod.fleet.internal`. A wildcard certificate from the corporate CA fixes all of them in one go. Yuvan also told the cluster to trust the corporate root CA, so cluster components can verify anything that CA signs.

```bash
oc create configmap corp-ca --from-file=ca-bundle.crt=fleet-root-ca.crt -n openshift-config
oc patch proxy/cluster --type=merge -p '{"spec":{"trustedCA":{"name":"corp-ca"}}}'
oc create secret tls apps-cert \
  --cert=apps-fullchain.crt --key=apps.key -n openshift-ingress
oc patch ingresscontroller.operator default -n openshift-ingress-operator \
  --type=merge -p '{"spec":{"defaultCertificate":{"name":"apps-cert"}}}'
oc get pods -n openshift-ingress -w
```

*The config map key must be named `ca-bundle.crt`. The wildcard secret goes into `openshift-ingress`, where the router pods run.*

The ingress operator restarts the router pods with the new certificate. The full sequence Yuvan followed looks like this:

![Flow in two rows. Top row from left to right: Corporate CA signs api and *.apps. trustedCA, the corp-ca config map. Secrets api-cert and apps-cert, in yellow. Then down to the second row: patch APIServer and IngressController, in yellow. Operators roll pods, the API and router restart. Verify with openssl, new issuer and date, as the black final step.](../images/openshift-certificates-2/1796029976412-638393028.png)

*Bring the files, create two secrets, patch two resources, and let the operators do the rollout.*

```plaintext
subject=CN=*.apps.prod.fleet.internal
issuer=C=IN, O=Fleet Logistics, CN=Fleet Issuing CA 02
notAfter=Nov 29 23:59:59 2027 GMT
```

That is the openssl check run against `console-openshift-console.apps.prod.fleet.internal:443` after the rollout. The issuer is now the company CA, which every laptop already trusts.

---

## 6. The Service CA: Free TLS Inside the Cluster

For traffic between services, you rarely need the corporate CA at all. The service-ca operator runs a cluster CA and issues a certificate for any Service that asks. The CA itself is valid for 26 months and is rotated automatically.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: billing
  namespace: payments
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: billing-tls
spec:
  selector:
    app: billing
  ports:
    - name: https
      port: 8443
      targetPort: 8443
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: service-ca
  namespace: payments
  annotations:
    service.beta.openshift.io/inject-cabundle: "true"
```

*The first annotation creates a secret with `tls.crt` and `tls.key` for `billing.payments.svc`. The second fills the config map with the CA, so clients can verify it.*

- **Server side:** mount the `billing-tls` secret into the pod and point the app at the two files.
- **Client side:** mount the `service-ca` config map and trust its `service-ca.crt` key.
- **Renewal:** the operator renews the secret before it expires; your app must reload the files or restart to pick them up.

> 💡 **Two CAs, two jobs**
> 
> The corporate CA is for names that humans and outside systems use, like the console URL. The service CA is for names that only exist inside the cluster, like billing.payments.svc. Mixing them up is the cause of most certificate confusion in OpenShift.

---

## 7. Node CSRs After a Long Shutdown

Kubelets renew their own certificates by sending Certificate Signing Requests (CSRs) to the API. Normally the cluster machine approver approves them within seconds. After a long shutdown, the old certificates may have expired, and some requests wait for a human. This is what bit Yuvan after the 19 day outage.

```bash
oc get csr
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' \
  | xargs --no-run-if-empty oc adm certificate approve
```

*The second command approves every pending request. Run it from a Linux bastion; `--no-run-if-empty` is a GNU xargs flag.*

```plaintext
NAME        AGE   SIGNERNAME                                    REQUESTOR                                                                   REQUESTEDDURATION   CONDITION
csr-4kq8n   6m    kubernetes.io/kube-apiserver-client-kubelet   system:serviceaccount:openshift-machine-config-operator:node-bootstrapper   <none>              Pending
csr-9xw2d   2m    kubernetes.io/kubelet-serving                 system:node:worker-07.prod.fleet.internal                                   <none>              Pending
certificatesigningrequest.certificates.k8s.io/csr-4kq8n approved
certificatesigningrequest.certificates.k8s.io/csr-9xw2d approved
```

Client CSRs often come in two waves: approve the first batch, wait a minute, and run `oc get csr` again for the serving requests that follow. Only approve requests from node names you recognise.

---

## 8. Common Myths

**✅ Pros**

- Reality: the operators rotate internal certificates; you replace only the public facing ones.
- Reality: trusted API and *.apps certificates remove the need for any insecure flag.
- Reality: short dates on internal certificates are normal as long as they keep moving.
- Reality: the service CA gives free, automatic TLS between services.

**❌ Cons**

- Myth: an admin must renew every cluster certificate by hand each year.
- Myth: --insecure-skip-tls-verify is fine inside a private network.
- Myth: a certificate expiring in three weeks means the cluster is about to break.
- Myth: internal service traffic needs certificates from the corporate CA.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uploading only the server cert, no chain | Clients fail with unknown authority errors | Put the full chain in the cert file |
| Replacing the api-int certificate | Nodes lose trust in the control plane | Name only the external API host |
| Secret in the wrong namespace | The patch is accepted but nothing changes | openshift-config for API, openshift-ingress for apps |
| Wrong key name in the CA config map | trustedCA is ignored | Use the key ca-bundle.crt |
| Approving every CSR without reading | A rogue machine can join the cluster | Check the requestor and node name first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Which certificates does an admin replace? | API named cert and the ingress default cert; operators rotate the rest |
| How do you replace the API certificate? | TLS secret in openshift-config, namedCertificates on the APIServer resource |
| Nodes NotReady after a long shutdown? | Pending CSRs; check oc get csr and approve after verifying |
| What is the service CA? | Annotation based certificates for Services, CA bundle injection, automatic rotation |
| How do you check expiry? | openssl s_client and x509, and the certificate-not-after annotation |

#### A weak answer and a strong one

> OpenShift has a lot of certificates, and when they expire we renew them and restart the cluster.

> Internal certificates for etcd, kubelets and the API are rotated by operators, so I only monitor them. I replace two things: the API certificate with a named certificate in the APIServer resource, and the *.apps wildcard through the IngressController default certificate, both from our corporate CA. For internal TLS I use the service CA annotation. After a long shutdown I check oc get csr and approve the pending node requests after confirming the node names.

The strong answer separates the three ownership groups, names the exact resources and shows real operational experience.

---

## 11. Try This Today

You can practise most of this for free on Red Hat OpenShift Local (formerly CodeReady Containers) on your laptop, or in the Developer Sandbox for the service CA part.

1. Install OpenShift Local and run `crc start`.
2. Run the openssl command against `api.crc.testing:6443` and note the issuer.
3. Create a test CA and a wildcard certificate for `*.apps-crc.testing` with openssl.
4. Create the `apps-cert` secret and patch the default IngressController as shown above.
5. Open the console again and check the new issuer with openssl.
6. Create a Service with the serving cert annotation and run `oc get secret` to watch the secret appear.

Back in Pune, Yuvan finished in 11 days, not 30. Both public certificates came from the corporate CA, the console warnings disappeared, all 14 pipelines dropped the insecure flag, and a weekly job ran the expiry report and posted it to the team channel. The next audit closed the finding in one line.

---

## 12. Key Takeaways

- OpenShift creates and rotates its internal certificates; you own only the public facing ones.
- Replace the API certificate with namedCertificates on the APIServer resource, secret in openshift-config.
- Replace the *.apps wildcard with defaultCertificate on the IngressController, secret in openshift-ingress.
- Use trustedCA on the Proxy resource so the cluster trusts your corporate CA.
- Use the service CA annotation for free TLS between services.
- After long shutdowns, check oc get csr and approve verified node requests.
- Next up is **Cluster policies**, which shows how one admin sets cluster wide rules for projects, images, quotas and pod security.
