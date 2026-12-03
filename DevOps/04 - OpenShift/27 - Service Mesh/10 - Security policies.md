# Security policies

*OpenShift › Service Mesh*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-security-policies

Charvi was the platform engineer at a health tech company in Pune that ran 40 microservices on OpenShift. Everything sat inside OpenShift Service Mesh, the sidecars were injected, Kiali showed a pretty graph, and the team felt safe. Then an external penetration test came back with one finding marked critical. From inside the `marketing` namespace, a pod running a harmless banner service could call `patient-records` on port 8080 and download data for 1.2 lakh patients. Nothing in the mesh stopped it.

The auditor gave the company 10 days to fix it before the hospital partners were told. Charvi had turned on the mesh months ago, but had never written a single security policy. The mesh had all the machinery for identity and access control. Nobody had switched it on. This lesson walks through exactly what Charvi did in those 10 days.

![Map of this topic. A black header node reads Security policies and points to six parts. Three policy types: three Istio resources. Default deny: allow nothing, then allow. Strict mTLS: no plain text calls. JWT for users: tokens on requests. How rules are checked: custom, deny, allow. And interview questions: what they really ask.](../images/openshift-security-policies/1796031341529-476253506.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Security Policies Are in a Service Mesh

> 💡 **In one line**
> 
> Service mesh security policies are Kubernetes resources that tell every Envoy sidecar which callers to trust, how they must prove who they are, and which requests they are allowed to make, so access control happens in the network layer without changing application code.

OpenShift Service Mesh 3 is built on upstream Istio, so the security resources are the standard Istio ones in the `security.istio.io` API group. Every workload in the mesh gets a cryptographic identity tied to its Kubernetes service account. Policies use that identity, plus details of the request such as path, method and headers, to decide what gets through.

The important word is *policy*. By default the mesh allows every call it can route. Sidecars encrypt traffic, but encryption alone does not stop the banner pod from calling the records service. You have to write the rules.

---

## 2. The Three Policy Resources

| Resource | Question it answers | Typical use |
|---|---|---|
| PeerAuthentication | Must the caller use mTLS to talk to this workload? | STRICT mode mesh wide so plain text is refused |
| RequestAuthentication | Is the end user JWT on this request valid? | Validate tokens from Keycloak or Red Hat build of Keycloak |
| AuthorizationPolicy | Is this caller allowed to make this request? | Only frontend may GET /api/patients |

The first two are about **authentication**, proving who someone is. PeerAuthentication handles service to service identity and RequestAuthentication handles end user identity. The third is about **authorization**, deciding what an authenticated identity may do. Most real setups use all three together.

---

## 3. How a Request Gets Checked

When the frontend pod calls the records service, both sides have an Envoy sidecar. The caller's sidecar opens an mTLS connection and presents a certificate whose SPIFFE ID looks like `spiffe://cluster.local/ns/web/sa/frontend`. The receiving sidecar checks that certificate, validates any JWT, runs the authorization rules and only then forwards the request to the app container on localhost.

![Request flow drawn in two rows. Top row: the caller sidecar in the frontend pod in the web namespace sends to the mTLS handshake, where certificates are checked, highlighted yellow, then to the JWT check, where the user token is validated. Bottom row: AuthorizationPolicy, highlighted yellow, decides who, which path and which method. If allowed, the request reaches the app container, shown in black, which gets only allowed calls. If not, the sidecar returns 403 access denied, shown in grey, and the app never sees it.](../images/openshift-security-policies/1796031342703-840028956.png)

*Every check runs in the receiving sidecar before the application sees a single byte.*

Because the decision happens in the sidecar, a denied request never reaches your Java or Node code. That also means your app logs will show nothing. The evidence lives in the sidecar logs and in Kiali.

---

## 4. PeerAuthentication: Strict mTLS

PeerAuthentication has four modes. **PERMISSIVE** accepts both mTLS and plain text and is the default, which makes migration easy. **STRICT** accepts only mTLS. **DISABLE** turns mTLS off. **UNSET** inherits from the parent policy. A policy in the root namespace, which is the control plane namespace `istio-system` in a default install, applies to the whole mesh.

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

*Mesh wide STRICT mTLS. The name default and the root namespace make it apply everywhere unless a namespace or workload policy overrides it.*

```bash
oc apply -f mesh-strict.yaml
oc get peerauthentication -A
```

```plaintext
NAMESPACE      NAME      MODE     AGE
istio-system   default   STRICT   12s
```

Now a pod without a sidecar cannot talk to meshed workloads at all. On Charvi's cluster, a debug pod in a namespace outside the mesh got this when it called the records service:

```plaintext
curl: (56) Recv failure: Connection reset by peer
```

> **Note**
> 
> Turn on STRICT only after every caller has a sidecar. Check Kiali first: any edge without a lock icon is plain text traffic that will break the moment STRICT is applied. You can set PERMISSIVE on a single namespace while it migrates.

---

## 5. AuthorizationPolicy: Default Deny, Then Allow

STRICT mTLS proves who the banner pod is. It does not stop it. For that Charvi needed AuthorizationPolicy. The safest pattern is to deny everything in a namespace first, then open exactly the paths each caller needs.

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: allow-nothing
  namespace: records
spec: {}
```

*An AuthorizationPolicy with an empty spec matches every workload in the namespace and allows nothing, so all requests are denied.*

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: frontend-reads-patients
  namespace: records
spec:
  selector:
    matchLabels:
      app: patient-records
  action: ALLOW
  rules:
    - from:
        - source:
            principals: ["cluster.local/ns/web/sa/frontend"]
      to:
        - operation:
            methods: ["GET"]
            paths: ["/api/patients", "/api/patients/*"]
```

*Only the frontend service account in the web namespace may send GET requests to the patient paths. Principals only work when mTLS is on, because the identity comes from the certificate.*

Inside one rule, the `from`, `to` and `when` parts are combined with AND. Separate rules, and separate ALLOW policies, are combined with OR. Remember that: it is the source of most surprises.

#### Testing it from both sides

```bash
oc exec -n marketing deploy/banner -c banner -- \
  curl -s -w '\n%{http_code}\n' http://patient-records.records.svc:8080/api/patients

oc exec -n web deploy/frontend -c frontend -- \
  curl -s -o /dev/null -w '%{http_code}\n' http://patient-records.records.svc:8080/api/patients
```

*The first call comes from the banner pod, the second from the frontend. Use -c to pick the app container, not the istio-proxy sidecar.*

```plaintext
RBAC: access denied
403
200
```

#### How the rules are evaluated

A workload can have several policies with different actions. The sidecar checks them in a fixed order, and the first decision wins.

![Decision flow from top to bottom with four numbered checks. A request reaches the sidecar, shown in black. Check 1: does a CUSTOM policy say deny? If yes, denied, shown grey. If no, check 2: does a DENY policy match? If yes, denied. If no, check 3: is there any ALLOW policy on this workload, highlighted yellow? If no, the request is allowed, shown black. If yes, check 4: does one ALLOW rule match, also yellow? If yes, allowed. If no, denied.](../images/openshift-security-policies/1796031344003-789014268.png)

*CUSTOM first, then DENY, then ALLOW. Once any ALLOW policy exists, everything it does not match is denied.*

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: deny-admin-outside-ops
  namespace: records
spec:
  selector:
    matchLabels:
      app: patient-records
  action: DENY
  rules:
    - from:
        - source:
            notNamespaces: ["ops"]
      to:
        - operation:
            paths: ["/admin/*"]
```

*A DENY policy always beats an ALLOW policy. Here nobody outside the ops namespace can reach /admin, even if some later ALLOW rule is written too loosely.*

---

## 6. RequestAuthentication: JWT for End Users

Service identity tells you the frontend made the call. It does not tell you which doctor clicked the button. For that, the frontend forwards the user's JWT, and the mesh validates it with RequestAuthentication.

```yaml
apiVersion: security.istio.io/v1
kind: RequestAuthentication
metadata:
  name: clinic-jwt
  namespace: records
spec:
  selector:
    matchLabels:
      app: patient-records
  jwtRules:
    - issuer: "https://sso.example.in/realms/clinic"
      jwksUri: "https://sso.example.in/realms/clinic/protocol/openid-connect/certs"
```

*The sidecar downloads the signing keys from jwksUri and rejects tokens with a bad signature, a wrong issuer or an expired time.*

Here is the trap. RequestAuthentication rejects an *invalid* token with a 401, but a request with *no token at all* is still let through. To require a token, the ALLOW rule must ask for a request principal. Charvi changed the frontend rule so that both conditions sit in the same source block, which means both must be true:

```yaml
rules:
  - from:
      - source:
          principals: ["cluster.local/ns/web/sa/frontend"]
          requestPrincipals: ["*"]
    to:
      - operation:
          methods: ["GET"]
          paths: ["/api/patients", "/api/patients/*"]
```

*Only the frontend, and only when it carries a valid user token. A request principal has the form issuer/subject from the JWT.*

> 💡 **Why one block and not two policies**
> 
> If Charvi had written a second ALLOW policy that only said requestPrincipals: ["*"], the two policies would be combined with OR. Any pod in the mesh with a stolen but valid token could then read patients. Putting both conditions in one source block makes them AND, which is what the auditor wanted.

---

## 7. Charvi's Rollout, Step by Step

Charvi did not flip everything on at once. With 40 services and real hospitals using the app, a wrong policy would have been its own outage. The rollout took 6 working days.

1. **Map the traffic:** open the Kiali graph for 24 hours of traffic and list every caller of every service. This produced 63 real edges.
2. **Fix the gaps:** two batch jobs ran without sidecars. Charvi added the namespaces to the mesh and restarted the jobs.
3. **Go STRICT:** apply the mesh wide PeerAuthentication and watch Kiali for 30 minutes. Every edge showed a lock.
4. **Write ALLOW policies first:** one per service, from the edge list, using service account principals.
5. **Add allow-nothing last:** namespace by namespace, starting with records, testing each one with curl from an allowed and a blocked pod.
6. **Add DENY and JWT rules:** block admin paths and require user tokens on patient data.
7. **Keep it in Git:** all policies went into the GitOps repository so Argo CD reapplies them if someone deletes one by hand.

When the penetration testers came back on day 9, the banner pod got `RBAC: access denied` on every records path, and plain text calls from outside the mesh were reset. The critical finding was closed, and the hospital partners never had to be told.

---

## 8. Common Myths

**✅ Pros**

- Reality: mTLS proves identity; only AuthorizationPolicy decides who may call what.
- Reality: RequestAuthentication lets tokenless requests through unless a rule asks for requestPrincipals.
- Reality: DENY is evaluated before ALLOW, so a DENY policy wins every conflict.
- Reality: OpenShift NetworkPolicy and mesh policies work at different layers and are best used together.

**❌ Cons**

- Myth: turning on the mesh means services are already locked down.
- Myth: adding RequestAuthentication forces every request to carry a JWT.
- Myth: the last policy applied wins when two policies disagree.
- Myth: with a service mesh, NetworkPolicy is no longer needed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| STRICT mTLS before every caller has a sidecar | Calls from unmeshed pods get connection reset | Check Kiali for edges without a lock, migrate, then go STRICT |
| Using principals while mTLS is off | There is no peer identity, so the rule never matches | Turn on mTLS first; principals come from the certificate |
| Two ALLOW policies for two conditions | They combine with OR and open more than intended | Put conditions that must both hold in one source block |
| Applying allow-nothing first | Every service in the namespace breaks at once | Write ALLOW policies first, then add allow-nothing |
| Reading only app logs when debugging 403s | The app never saw the request | Check istio-proxy logs and Kiali for RBAC denials |

---

## 10. Interview Questions on This Topic

Security policies come up in any interview for a platform role that mentions Istio or OpenShift Service Mesh.

| Question | What a strong answer includes |
|---|---|
| PeerAuthentication vs AuthorizationPolicy? | Authentication of the peer with mTLS vs authorization of what it may do |
| What do the PeerAuthentication modes do? | PERMISSIVE accepts both, STRICT only mTLS, DISABLE off, UNSET inherits |
| How are AuthorizationPolicy actions evaluated? | CUSTOM, then DENY, then ALLOW; no match with any ALLOW policy means deny |
| Does RequestAuthentication require a token? | No, it only rejects invalid tokens; require requestPrincipals in an ALLOW rule |
| How do you roll out default deny safely? | Map traffic in Kiali, write ALLOW rules, then allow-nothing per namespace |

#### A weak answer and a strong one

> We enable mTLS in the mesh, so all our services are secure.

> mTLS gives each workload a verified identity from its service account, and STRICT mode refuses plain text. Access control is a separate step: I put an allow-nothing AuthorizationPolicy in each namespace and ALLOW rules per service account and path, with DENY rules for admin paths. For user calls I add RequestAuthentication and require requestPrincipals in the same source block. On my last project this closed a pen test finding where any pod could read patient data.

The second answer separates identity from access, knows the evaluation order and the JWT trap, and ends with a real result. That is what an interviewer is listening for.

---

## 11. Try This Today

You can practise all of this for free in about 45 minutes, with no OpenShift cluster needed.

- **Get a cluster:** run kind or minikube on your laptop and install upstream Istio, which uses the same security resources as OpenShift Service Mesh, with `istioctl install --set profile=demo`.
- **Deploy two apps:** the Istio sample `sleep` (called `curl` in newer releases) and `httpbin`, each in its own namespace with sidecar injection on.
- **Lock it down:** apply allow-nothing in the httpbin namespace and confirm the curl pod gets 403 with `RBAC: access denied`.
- **Open one path:** add an ALLOW rule for the curl service account on GET `/headers` only, then show that `/headers` returns 200 while `/ip` still returns 403.

---

## 12. Key Takeaways

- A mesh allows everything by default; security policies are what turn identity into access control.
- PeerAuthentication in STRICT mode makes mTLS mandatory and gives every caller a verified service account identity.
- AuthorizationPolicy is checked as CUSTOM, then DENY, then ALLOW, and an allow-nothing policy is the base of default deny.
- RequestAuthentication only rejects bad tokens; require requestPrincipals to block requests with no token.
- Conditions in one source block are AND, separate rules and policies are OR.
- Next up is **Retries**, which shows how the mesh can retry failed calls for you, and how retries done badly can turn a small blip into an outage.
