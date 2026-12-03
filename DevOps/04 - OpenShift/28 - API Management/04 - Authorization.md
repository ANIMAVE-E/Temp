# Authorization

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-authorization

Kartik was a backend engineer at an insurance startup in Gurugram that sold health policies to about 2 lakh families through a mobile app. The claims API ran on OpenShift behind a gateway, and every request needed a valid Keycloak token. The team felt safe. Logging in was required everywhere, so surely nobody could do anything they should not.

Then a routine security test before a funding round came back with two findings marked critical. First, any logged in customer could call `POST /v1/claims/{id}/approve` with their own app token, and the tester approved a test claim of ₹48,000. Second, changing the claim id in `GET /v1/claims/{id}` returned other people's claims, hospital names and diagnoses included. In one hour the tester's script read 1,200 claims that did not belong to the test account. Every request had been perfectly authenticated. None of them had been properly authorized.

![Map of this topic. A black header node, Authorization, points to a dashed box with six parts in two rows. What authorization is, what you may do, in yellow. Mesh policies, which service calls which, in yellow. Models and layers, roles, scopes and ownership. Ownership checks inside the service. Gateway rules, roles from the token. Interview questions, what they really ask, in grey.](../images/openshift-authorization/1796031575402-832148432.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Authorization Is

> 💡 **In one line**
> 
> Authorization decides what an already identified caller is allowed to do, on which resource, and it answers with allow or deny, usually HTTP 403 Forbidden when the answer is no.

Authentication, the previous topic, answers **who are you**. Authorization answers **are you allowed to do this**. They are separate steps, and passing the first never implies passing the second. Kartik's API had a perfect lock on the front door and no locks on any room inside.

|  | Authentication | Authorization |
|---|---|---|
| Question | Who is calling? | May this caller do this action on this resource? |
| Input | Password, API key, token, client certificate | Identity plus roles, scopes, attributes and the resource |
| Failure code | 401 Unauthorized | 403 Forbidden (or 404 to hide the resource) |
| Typical tool on OpenShift | Keycloak tokens checked by AuthPolicy | AuthPolicy rules, mesh AuthorizationPolicy, service code |

---

## 2. Models and Layers

Most real APIs mix a few authorization models. Knowing their names helps in design reviews and interviews.

| Model | Rule looks like | Good for | Where it usually lives |
|---|---|---|---|
| Role based (RBAC) | Only claims-approver may approve | Coarse actions per job role | Gateway or service |
| Scope based | Token must carry claims:write | What a client app was granted | Gateway |
| Attribute based (ABAC) | Approve only if amount is under ₹1 lakh | Rules on data and context | Service or a policy engine |
| Ownership or relationship | Customer may read only their own claims | Per record access | Service code, always |

Kartik's team ended up with three layers, each doing the part it is good at. The gateway knows the route and the token but not the database. The mesh knows which workload is calling. Only the service knows who owns a claim.

![Three authorization layers from top to bottom. A valid token, identity proven, in black. The gateway AuthPolicy asks whether the role is allowed on the route, in yellow. The mesh AuthorizationPolicy asks whether the caller service is allowed, in yellow. The service code asks whether the user owns this record, in yellow. Finally the data is returned, only what the caller may see.](../images/openshift-authorization/1796031576307-170610201.png)

*Each layer answers a different question. Skipping any one leaves a gap the others cannot fill.*

---

## 3. Role Rules at the Gateway

Keycloak puts realm roles inside the access token. Before writing a rule, Kartik looked at what a real token carried. The token was copied from a test login into the `TOKEN` variable.

```bash
jq -R 'split(".")[1] | gsub("-";"+") | gsub("_";"/") | @base64d | fromjson
  | {iss, azp, preferred_username, roles: .realm_access.roles, scope}' <<< "$TOKEN"
```

*Decodes the middle part of the JWT, the payload, and keeps only the fields that matter for authorization.*

```plaintext
{
  "iss": "https://sso.bimasetu.in/realms/bimasetu",
  "azp": "claims-mobile",
  "preferred_username": "ravi.k",
  "roles": [
    "customer",
    "default-roles-bimasetu",
    "offline_access"
  ],
  "scope": "openid profile email"
}
```

A customer token carries the `customer` role. Claims officers have `claims-approver`. With Red Hat Connectivity Link on the gateway, the AuthPolicy that already checked tokens gets an authorization section.

```yaml
apiVersion: kuadrant.io/v1
kind: AuthPolicy
metadata:
  name: claims-authz
  namespace: claims
spec:
  targetRef:
    group: gateway.networking.k8s.io
    kind: HTTPRoute
    name: claims-route
  rules:
    authentication:
      keycloak-users:
        jwt:
          issuerUrl: https://sso.bimasetu.in/realms/bimasetu
    authorization:
      approvers-only:
        when:
          - predicate: "request.method == 'POST' && request.path.endsWith('/approve')"
        patternMatching:
          patterns:
            - selector: auth.identity.realm_access.roles
              operator: incl
              value: claims-approver
```

*The rule runs only for approve calls, and passes only if the roles list includes claims-approver.*

- **authentication:** proves the token is real, signed by the realm and not expired.
- **authorization:** a map of named rules. Every rule that applies must pass.
- **when:** a CEL predicate that limits the rule to POST requests ending in /approve.
- **patternMatching:** compares a value from the identity with an operator such as `eq`, `neq`, `incl`, `excl` or `matches`.

Now the tester's call with a customer token:

```bash
curl -s -i -X POST -H "Authorization: Bearer $TOKEN" \
  https://api.bimasetu.in/v1/claims/C-88213/approve | head -3
```

```plaintext
HTTP/1.1 403 Forbidden
x-ext-auth-reason: Unauthorized
content-length: 0
```

> **Note**
> 
> The token was valid, so the answer is 403 and not 401. If you ever see 401 for a permission problem, the client cannot tell whether to log in again or give up.

---

## 4. Service to Service Rules in the Mesh

The approve endpoint called an internal `payouts` service that sent money to hospitals. Inside the cluster, any pod could reach it. With OpenShift Service Mesh and mutual TLS on, each workload has an identity based on its service account, and an Istio `AuthorizationPolicy` can allow only the right caller.

```yaml
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata:
  name: payouts-allow-claims
  namespace: payouts
spec:
  selector:
    matchLabels:
      app: payouts
  action: ALLOW
  rules:
    - from:
        - source:
            principals: ["cluster.local/ns/claims/sa/claims-api"]
      to:
        - operation:
            methods: ["POST"]
            paths: ["/v1/payouts"]
```

*Once an ALLOW policy selects a workload, any request that matches no rule is denied.*

A debug pod in another namespace trying the same call now gets a 403 with the body `RBAC: access denied`. This catches a whole class of problems, such as a compromised reporting job or a test script pointed at production by mistake.

---

## 5. Ownership Checks Inside the Service

The second finding is the most common API security bug in the world. OWASP lists it first in its API Security Top 10 as **Broken Object Level Authorization**. The gateway cannot fix it, because only the service knows that claim C-88213 belongs to Ravi.

![Decision flow for one request. A black node shows GET /v1/claims/C-88213 with a token for customer Ravi. First check: is the role allowed here, customer or claims-agent? If no, 403 Forbidden, stopped at the gateway, in grey. If yes, the yellow check asks: owner or agent, does the claim belong to Ravi? If no, 404 Not Found with no hint the claim exists, in grey. If yes, 200 OK and the claim details are returned, in black.](../images/openshift-authorization/1796031577082-115596996.png)

*The gateway handles the role. The service handles the record.*

```python
def get_claim(claim_id, token_claims, db):
    claim = db.find_claim(claim_id)
    if claim is None:
        return 404, {"error": "claim not found"}
    roles = token_claims.get("realm_access", {}).get("roles", [])
    is_owner = claim["customer_id"] == token_claims["sub"]
    if not is_owner and "claims-agent" not in roles:
        return 404, {"error": "claim not found"}
    return 200, claim
```

*The check uses sub from the verified token, never a customer id sent in the request body or query string.*

Returning 404 for someone else's claim, instead of 403, means an attacker cannot even learn which claim ids exist. Use the same shape for every read and write endpoint that takes an id, and add a test for each one that calls it with a second user's token.

---

## 6. Kartik's Fix, Step by Step

1. **List every endpoint:** 31 routes, each with the roles allowed and whether it takes a record id.
2. **Clean up roles in Keycloak:** `customer`, `claims-agent` and `claims-approver`, assigned through groups instead of by hand.
3. **Gateway rules:** add authorization rules to the AuthPolicy for approve, refund and admin routes.
4. **Mesh rules:** ALLOW policies on `payouts` and `documents` so only the claims API can call them.
5. **Ownership checks:** one shared helper used by all 14 endpoints that take a claim or policy id.
6. **Tests:** a CI job that calls every id based endpoint with a second customer's token and expects 404.
7. **Retest:** the security firm ran the same script again. Zero foreign claims read, and approve returned 403 for every customer token.

The funding round closed on time. More useful, six months later a new developer added an endpoint for claim documents and forgot the ownership check. The CI test failed on the pull request before it ever reached production.

> 💡 **What changed**
> 
> Login was never the problem. Kartik stopped treating a valid token as permission, put role checks where routes are known, service checks where workloads are known, and record checks where the data is known.

---

## 7. Common Myths

**✅ Pros**

- Reality: a valid token only proves identity; every action still needs its own permission check.
- Reality: gateways check roles per route, but only the service can check who owns a record.
- Reality: internal services need rules too, because one compromised pod can reach everything.
- Reality: hiding a button in the app stops nobody; anyone can call the API directly.

**❌ Cons**

- Myth: if users must log in, the API is secure.
- Myth: the gateway can handle all authorization alone.
- Myth: traffic inside the cluster is trusted by default.
- Myth: the mobile app does not show the approve button, so customers cannot approve.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting an id from the request body | Callers change the id and act as someone else | Take the user id from the verified token's sub |
| Returning 401 for missing permissions | Clients loop on login instead of stopping | 401 for bad identity, 403 or 404 for no permission |
| Checking roles only in the frontend | Direct API calls skip every check | Enforce on the server, at the gateway and in code |
| One giant admin role | Every support agent can do everything | Small roles per action, assigned through groups |
| No tests with a second user | Ownership bugs ship silently | Test every id based endpoint with another user's token |

---

## 9. Interview Questions on This Topic

Authorization questions show up in API, security and platform interviews, often right after a question on tokens.

| Question | What a strong answer includes |
|---|---|
| Authentication vs authorization? | Who you are vs what you may do; 401 vs 403; separate checks |
| What is BOLA? | OWASP API1, changing an object id to reach other users' data; fix with ownership checks in the service |
| Where would you enforce authorization on OpenShift? | AuthPolicy at the gateway, AuthorizationPolicy in the mesh, ownership in code |
| RBAC vs ABAC? | Roles per job vs rules on attributes such as amount, region or time |
| Why 404 instead of 403 for another user's record? | Avoids revealing which ids exist |

#### A weak answer and a strong one

> Authorization means the user has logged in with a JWT, so the API knows they are allowed.

> Authentication proves who the caller is; authorization decides what they may do. I enforce it in layers: role rules in a Connectivity Link AuthPolicy at the gateway, Istio AuthorizationPolicy so only the claims API can call payouts, and ownership checks in the service using the token's sub. In my last project a test found customers reading other customers' claims; after adding ownership checks and a CI test with a second user, the retest found zero leaks.

The strong answer separates the two ideas, names a layer for each kind of rule and ends with a measured result.

---

## 10. Try This Today

You can practise role based checks on your laptop in about 40 minutes, for free.

- **Run Keycloak:** `podman run -p 8080:8080 -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak:26.0 start-dev`, or use docker instead of podman.
- **Create a realm:** add two users, give one the `customer` role and the other `claims-approver`.
- **Get tokens:** log in as each user through a test client and decode both tokens with the jq command from section 3.
- **Write the check:** copy the `get_claim` function, feed it each token's claims and a fake claim, and confirm the right answers: 200, 404 and 404.

---

## 11. Key Takeaways

- Authorization decides what an identified caller may do; a valid token is not permission.
- Use 401 for unknown identity and 403 or 404 for missing permission.
- Role rules fit the gateway, service to service rules fit the mesh, and ownership rules must live in the service.
- Broken Object Level Authorization is OWASP API1; take user ids from the token and test with a second user.
- Keep roles small and assigned through groups, and check them on the server, never only in the app.
- Next up is **Rate limiting**, which controls how much an allowed caller may do, so one client cannot overload the API for everyone else.
