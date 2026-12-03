# API security

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-security

Samar runs the platform team at a health tech startup in Chennai that books home lab tests. About 3 lakh patients use the app, and every blood report ends up behind one API call: `GET /v1/reports/{id}`. The API sat behind HTTPS on OpenShift, and every request needed a valid login token. Samar believed it was safe.

One Sunday an email arrived from a security researcher. They had logged in with their own account, opened their own report, number 88412, and then changed the number to 88413. The API returned a stranger's thyroid results, name and phone number. Report IDs were sequential, so every one of roughly 9 lakh reports was a guess away. The token proved who the caller was; nothing checked whether that caller owned the report.

The same week, the researcher found an old `/v0/reports` path still running from a 2023 release, with no token check at all, and a Route that still answered on plain HTTP. Three different gaps, at three different layers. Fixing them properly is what API security is about.

![Map of this topic. A black header node, API security, points to six parts in two rows. What it means, who, what and how much. Object level checks, the BOLA fix in code. OWASP API Top 10, the usual attacks. Inside the cluster, mTLS, policies and NetworkPolicy. Defence in layers, from edge to database. Interview questions, what they really ask.](../images/openshift-api-security/1796031824582-194171544.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What API Security Means

> 💡 **In one line**
> 
> API security is making sure every API call comes from a known caller, touches only the data and actions that caller is allowed, stays within sensible limits, travels encrypted, and reaches only APIs you know you are running.

Those five ideas map to five questions you can ask of any endpoint:

- **Who is calling?:** authentication, usually a token from an identity provider. The next topic covers it in depth.
- **What may they touch?:** authorisation, at the level of functions and of individual objects.
- **How much?:** rate limits, page sizes and timeouts, so one client cannot exhaust the system.
- **Over what channel?:** TLS at the edge and mutual TLS between services.
- **What is exposed?:** an inventory of every route, version and host, so nothing old is left running.

Samar's API answered the first question well and failed the second and fifth. That is the most common pattern in real breaches: login works, but what happens after login is not checked.

---

## 2. The OWASP API Security Top 10

OWASP publishes a list of the most common API risks. The current edition is from 2023, and interviewers expect you to know the top few by name.

| ID | Risk | What it looks like |
|---|---|---|
| API1 | Broken Object Level Authorization (BOLA) | Changing an ID in the URL returns someone else's data |
| API2 | Broken Authentication | Weak tokens, no expiry checks, credential stuffing works |
| API3 | Broken Object Property Level Authorization | A response leaks fields like phone numbers, or a request can set fields like role |
| API4 | Unrestricted Resource Consumption | No rate limits or page size limits, so one client can flood the API |
| API5 | Broken Function Level Authorization | A normal user can call an admin endpoint |
| API6 | Unrestricted Access to Sensitive Business Flows | Bots buy all the slots or abuse a referral offer |
| API7 | Server Side Request Forgery | The API fetches a URL the attacker supplies, reaching internal systems |
| API8 | Security Misconfiguration | Plain HTTP allowed, verbose errors, open CORS |
| API9 | Improper Inventory Management | Old versions and forgotten hosts keep running unprotected |
| API10 | Unsafe Consumption of APIs | Trusting data from third party APIs without validating it |

Samar's three problems were API1 (the report ID), API9 (the forgotten v0 path) and API8 (the plain HTTP Route).

---

## 3. Defence in Layers on OpenShift

![Layers of defence in two rows. Top row: the patient app sends an HTTPS request. The edge, a Route or Gateway in black, handles TLS, token checks and limits. The mesh adds mTLS and policies. Bottom row: NetworkPolicy allows approved namespaces only. The service code, in yellow, runs the owner check. The database uses a least privilege account.](../images/openshift-api-security/1796031828783-146320916.png)

*Every layer stops a different attack. No single layer can stop all of them.*

Each layer has a job the others cannot do. The edge can reject a missing token, but it cannot know who owns report 88413. The mesh can stop the billing service from calling the reports service, but it cannot stop a logged in patient from asking for the wrong report. Only the service code knows the data, so object level checks must live there.

> **Note**
> 
> Security at the edge is necessary but never enough. Treat the gateway as the first filter, not the last word.

---

## 4. Fixing Broken Object Level Authorization

This was the original code, a FastAPI service that looked up a report by ID alone:

```python
@app.get("/v1/reports/{report_id}")
def get_report(report_id: int, user=Depends(current_user)):
    report = db.reports.find_one({"_id": report_id})
    if report is None:
        raise HTTPException(status_code=404, detail="Report not found")
    return report
```

*The token is checked by current_user, but the query ignores who the user is.*

The fix is one condition in the query: the report must belong to the caller. If it does not, the API answers 404, exactly as if the report did not exist, so an attacker cannot even learn which IDs are real.

```python
from fastapi import Depends, FastAPI, HTTPException

from .auth import current_user
from .db import db

app = FastAPI()


@app.get("/v1/reports/{report_id}")
def get_report(report_id: int, user=Depends(current_user)):
    report = db.reports.find_one(
        {"_id": report_id, "patient_id": user.patient_id},
        {"_id": 1, "test": 1, "result_url": 1, "collected_on": 1},
    )
    if report is None:
        raise HTTPException(status_code=404, detail="Report not found")
    return report
```

*reports.py: filter by owner, and return only the fields the screen needs, which also covers API3.*

![Flow of one request after the fix. Top row: a GET for report 88413 arrives with a valid token. The token is verified and the caller is patient 5521. The query, in yellow, searches by id and owner, and both must match. If a row is found, the answer is 200 OK with the patient's own report, in black. If no row is found, the answer is 404 Not Found, which reveals nothing.](../images/openshift-api-security/1796031830186-165349155.png)

*The owner check sits inside the database query, so it cannot be skipped by mistake.*

Samar's team repeated the researcher's test from a laptop with two real test accounts. `$TOKEN_A` belongs to the patient who owns report 88412.

```bash
curl -s -w "\n%{http_code}\n" -H "Authorization: Bearer $TOKEN_A" https://api.labkart.in/v1/reports/88412
curl -s -w "\n%{http_code}\n" -H "Authorization: Bearer $TOKEN_A" https://api.labkart.in/v1/reports/88413
```

*The first call asks for the caller's own report; the second for someone else's.*

```plaintext
{"_id":88412,"test":"Thyroid profile","result_url":"https://files.labkart.in/r/9f3c2a7e","collected_on":"2026-11-21"}
200
{"detail":"Report not found"}
404
```

They also added a test for this exact case to the CI pipeline, so the check can never quietly disappear in a refactor. For new data they switched to random UUIDs instead of counting numbers, which makes guessing harder. That helps, but it is not a fix by itself; the owner check is.

---

## 5. Locking Down Traffic Inside the Cluster

The reports service should only ever be called by `patient-bff`, the service behind the gateway. Samar added three guards with OpenShift Service Mesh and plain Kubernetes objects.

#### Mutual TLS for every call

```yaml
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata:
  name: default
  namespace: reports
spec:
  mtls:
    mode: STRICT
```

*Every call into the reports namespace must use mesh mTLS; plain text from outside the mesh is refused.*

#### Only patient-bff may call reports

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: reports-allow-bff
  namespace: reports
spec:
  selector:
    matchLabels:
      app: reports
  action: ALLOW
  rules:
    - from:
        - source:
            principals:
              - cluster.local/ns/patient-api/sa/patient-bff
      to:
        - operation:
            methods:
              - GET
            paths:
              - /v1/reports/*
```

*The principal is the caller's service account identity from its mTLS certificate, so it cannot be faked with a header.*

#### A network level backstop

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-from-patient-api
  namespace: reports
spec:
  podSelector:
    matchLabels:
      app: reports
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: patient-api
      ports:
        - protocol: TCP
          port: 8080
```

*Even a pod without a sidecar cannot reach the reports pods unless it runs in patient-api.*

A quick check shows the policy working. The `notifications` pod also runs in `patient-api`, so it passes the NetworkPolicy, but it uses a different service account, so the reports sidecar refuses it. A pod in any other namespace would not even get a connection.

```bash
oc exec -n patient-api deploy/notifications -c notifications -- curl -s -o /dev/null -w "%{http_code}\n" http://reports.reports.svc:8080/v1/reports/88412
```

```plaintext
403
```

---

## 6. Edge TLS and Forgotten APIs

The last two gaps were at the edge. First, Samar listed every Route in the cluster that had no TLS or still allowed plain HTTP.

```bash
oc get routes -A -o json | jq -r '.items[] | select(.spec.tls == null or .spec.tls.insecureEdgeTerminationPolicy == "Allow") | [.metadata.namespace, .metadata.name, .spec.host, (.spec.tls.termination // "none")] | @tsv'
```

*Needs a user who can list Routes in every namespace, and jq installed locally.*

On Samar's cluster it printed two Routes; your output will list your own.

```plaintext
reports       reports-legacy   api-old.labkart.in   none
patient-api   patient-bff      api.labkart.in       edge
```

The fix for the live Route is one field: redirect plain HTTP to HTTPS instead of allowing it.

```bash
oc patch route patient-bff -n patient-api --type=merge -p '{"spec":{"tls":{"insecureEdgeTerminationPolicy":"Redirect"}}}'
```

The `reports-legacy` Route on `api-old.labkart.in` was the forgotten v0 API. Nobody owned it. Its access logs showed only 14 calls a day, all from one partner lab that was moved to v1 within a week, and then the Route and its Deployment were deleted. From then on, every Route needed an `owner` label and an entry in the team's API catalogue before review.

---

## 7. Samar's Fix, Step by Step

1. **Thank the researcher and contain:** blocked the v0 Route within an hour and shipped the owner check the same night.
2. **Check the damage:** searched 90 days of access logs for one token reading many report IDs; only the researcher's test showed up.
3. **Fix the code:** owner check in every query that takes an ID from the URL, plus CI tests for cross account access.
4. **Lock the inside:** STRICT mTLS, an AuthorizationPolicy and a NetworkPolicy around reports.
5. **Clean the edge:** plain HTTP redirected, the legacy Route deleted, owners labelled on every Route.
6. **Keep checking:** the Route audit runs weekly in a pipeline and posts results to the team channel.

Six months later, a new intern's endpoint for prescriptions forgot the owner filter. The CI test failed on the pull request, and the bug never reached production. The weekly audit has found two stray Routes since, both removed the same day.

> 💡 **What changed**
> 
> The login system was fine all along. What changed was that every layer now asks its own question: the edge asks who, the mesh asks which service, the network asks which namespace, and the code asks whose data. A gap in one layer no longer means a breach.

---

## 8. Common Myths

**✅ Pros**

- Reality: a valid token only proves identity; each object still needs an ownership check.
- Reality: random IDs slow guessing down, but only an owner check stops BOLA.
- Reality: internal services still need mTLS and policies, because attackers move sideways.
- Reality: old versions and forgotten hosts are common entry points, so inventory is security work.

**❌ Cons**

- Myth: if the API needs a login token, the data is safe.
- Myth: using UUIDs instead of numbers fixes BOLA.
- Myth: traffic inside the cluster is trusted, so it needs no checks.
- Myth: an API nobody uses any more is harmless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking up objects by ID alone | Any logged in user can read any record | Filter by ID and owner in the same query |
| Returning 403 for other people's objects | Attackers learn which IDs exist | Return 404 for objects the caller does not own |
| Returning whole database documents | Extra fields like phone numbers leak | Return only the fields the client needs |
| Leaving insecureEdgeTerminationPolicy as Allow | Tokens can travel over plain HTTP | Set it to Redirect, or None for APIs |
| Trusting caller headers for service identity | Anyone can send a fake header | Use mesh principals from mTLS certificates |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is BOLA and how do you fix it? | Changing an object ID reaches others' data; owner check in the query, 404 for others, tests |
| Authentication vs authorisation? | Who you are versus what you may do, at function and object level |
| How do you secure service to service calls on OpenShift? | STRICT mTLS, AuthorizationPolicy by principal, NetworkPolicy as a backstop |
| What is improper inventory management? | Forgotten versions and hosts; fix with ownership labels, audits and deletion |
| Is a gateway enough for API security? | No; it filters early, but object checks need data only services have |

#### A weak answer and a strong one

> We secure our APIs with JWT tokens and HTTPS, so they are safe.

> Tokens and HTTPS answer who is calling and protect the channel, but most API breaches are authorisation bugs like BOLA. I check ownership inside the query and return 404 for other people's objects, lock service to service calls with STRICT mTLS and AuthorizationPolicy, and audit Routes so old versions do not linger. At my last company that combination closed a report enumeration bug and a forgotten v0 API in the same week.

The strong answer separates identity from permission, names concrete controls at each layer and ends with a real result.

---

## 11. Try This Today

Practise finding and fixing API bugs safely, for free, on your own machine. Allow about an hour.

- **Run a deliberately broken API:** clone OWASP crAPI from GitHub and start it with Docker Compose by following the README in its `deploy/docker` folder. The web app opens on `http://localhost:8888`.
- **Find a BOLA:** sign up two users, capture a request with your browser's developer tools, and change an ID to reach the other user's data.
- **Map it to OWASP:** for each bug you find, write which API Top 10 item it belongs to.
- **Audit a cluster:** on the free Red Hat Developer Sandbox, create a Route for a sample app and run the jq audit command from section 6 with `-n` and your project name instead of `-A`, since sandbox users cannot list every namespace.

---

## 12. Key Takeaways

- API security asks five questions: who is calling, what may they touch, how much, over what channel, and what is exposed.
- BOLA, changing an ID to reach someone else's data, is the top API risk; fix it with an owner check inside the query.
- Return 404 for objects the caller does not own, and return only the fields the client needs.
- Inside OpenShift, combine STRICT mTLS, AuthorizationPolicy by service account and NetworkPolicy.
- Audit Routes for plain HTTP and forgotten versions, and give every API an owner.
- Next up is **Authentication**, which shows how tokens, OAuth 2.0 and OpenID Connect prove who is calling your APIs on OpenShift.
