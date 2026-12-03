# API versioning

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-versioning

Advik worked on the platform team of an insurtech company in Gurugram that handled cashless hospital claims. About 1,200 hospitals sent claims through software from six vendors, and all of them called one claims API on OpenShift. The API returned the claim amount as a decimal number of rupees, like `45250.5`. Rounding in different languages kept causing one paisa mismatches, and finance found them in about 8% of settled claims.

The fix looked simple: return the amount as a whole number of paise inside an object. The team shipped it on the same `/claims` endpoint on a Wednesday at 11 AM. By 11:20, the software from two vendors was crashing on the new field shape. For three hours, 430 patients waited at discharge desks because their cashless claims could not be approved. The code change was correct. Shipping it to everyone at once, on the same URL, was the mistake. Advik was asked to make sure the API could change without breaking anyone ever again.

![Map of this topic. A black header node, API versioning, points to a dashed box with six parts in two rows. What versioning is, change without breaking, in yellow. Header versioning, one path where the header picks. Four styles, path, header, media type and query. Rolling out v2, pilot, GA and retiring v1, in yellow. Path versioning, an HTTPRoute rule per version. Interview questions, what they really ask, in grey.](../images/openshift-api-versioning/1796031550365-716843126.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What API Versioning Is

> 💡 **In one line**
> 
> API versioning is the practice of giving each incompatible shape of an API its own version identifier, so old clients keep working on the old version while new clients move to the new one at their own pace.

Most changes do not need a new version. Adding an optional field or a new endpoint is backward compatible, because old clients simply ignore what they do not know. A new version is needed only for **breaking changes**: renaming or removing a field, changing a type like rupees to paise, or making an optional input required.

Many teams follow semantic versioning for the contract itself. The OpenAPI document might say `2.3.1`, where 2 is the major version, 3 counts compatible feature additions and 1 counts fixes. Only the major number appears in the URL or header, so clients see `v2`, never `v2.3.1`.

---

## 2. Where the Version Lives: Four Styles

| Style | Example | Strengths | Weaknesses |
|---|---|---|---|
| Path | GET /v2/claims/CLM-88213 | Easy to see in logs, easy to route at the gateway, easy to test in a browser | The URL changes when the major version changes |
| Custom header | X-API-Version: 2 | URLs stay the same across versions | Hidden in logs and caches unless you add it; easy to forget |
| Media type | Accept: application/vnd.claimsetu.v2+json | Fits strict REST thinking about representations | Harder for clients and gateways to work with |
| Query parameter | GET /claims/CLM-88213?version=2 | Simple to add to any request | Mixes versioning with filters; often stripped or cached wrongly |

For public and partner APIs, path versioning is the most common choice because everyone can see which version a call used. Header versioning suits internal APIs and pilots. Whatever you pick, use one style across the whole company, so clients learn it once.

---

## 3. Path Versioning With an HTTPRoute

Advik's plan was to run the old and new code as two separate Deployments, `claims-v1` and `claims-v2`, and let the gateway pick one by path. The v2 service was written to serve `/claims`, so the route rewrites the prefix before forwarding.

![Routing by version from top to bottom. Hospital software from six vendors serving 1,200 hospitals, in black, calls the Gateway and HTTPRoute at api.claimsetu.in, in yellow. Requests on /v1/claims go to claims-v1, which returns the amount in rupees. Requests on /v2/claims go to claims-v2, where the path is rewritten and the amount is in paise. Both versions read and write the same claims database, the one source of truth.](../images/openshift-api-versioning/1796031551705-673106154.png)

*Two versions, two Deployments, one database. The gateway decides which version answers.*

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: claims-api
  namespace: claims
spec:
  parentRefs:
    - name: claims-gw
      namespace: openshift-ingress
  hostnames:
    - api.claimsetu.in
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /v1/claims
      backendRefs:
        - name: claims-v1
          port: 8080
    - matches:
        - path:
            type: PathPrefix
            value: /v2/claims
      filters:
        - type: URLRewrite
          urlRewrite:
            path:
              type: ReplacePrefixMatch
              replacePrefixMatch: /claims
      backendRefs:
        - name: claims-v2
          port: 8080
```

*claims-route.yaml: /v1/claims goes to the old pods unchanged; /v2/claims/CLM-88213 reaches the new pods as /claims/CLM-88213.*

```bash
oc apply -f claims-route.yaml
oc get deploy -n claims
oc get httproute claims-api -n claims -o jsonpath='{range .status.parents[*].conditions[*]}{.type}={.status}{"\n"}{end}'
```

On the team's OpenShift cluster the output looked like this; ages and counts will differ on yours.

```plaintext
httproute.gateway.networking.k8s.io/claims-api configured
NAME        READY   UP-TO-DATE   AVAILABLE   AGE
claims-v1   3/3     3            3           412d
claims-v2   3/3     3            3           6d
Accepted=True
ResolvedRefs=True
```

`ResolvedRefs=True` confirms that both Services exist and the ports are right. Now the same claim can be read through both versions.

```bash
curl -s https://api.claimsetu.in/v1/claims/CLM-88213 | jq -c .
curl -s https://api.claimsetu.in/v2/claims/CLM-88213 | jq -c .
```

```plaintext
{"claimId":"CLM-88213","amount":45250.5,"status":"APPROVED"}
{"claimId":"CLM-88213","amount":{"value":4525050,"currency":"INR"},"status":"APPROVED"}
```

---

## 4. Header Versioning for Early Access

Some internal teams prefer one URL and a header. Gateway API supports this with header matches. When two rules match the same path, the rule with more header matches wins, so requests carrying the header go to v2 and everything else stays on v1.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: claims-internal
  namespace: claims
spec:
  parentRefs:
    - name: claims-gw
      namespace: openshift-ingress
  hostnames:
    - claims.internal.claimsetu.in
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /claims
          headers:
            - name: X-API-Version
              value: "2"
      backendRefs:
        - name: claims-v2
          port: 8080
    - matches:
        - path:
            type: PathPrefix
            value: /claims
      backendRefs:
        - name: claims-v1
          port: 8080
```

*claims-internal-route.yaml: X-API-Version: 2 picks v2; no header means v1, so old callers are never surprised.*

```bash
curl -s -H "X-API-Version: 2" https://claims.internal.claimsetu.in/claims/CLM-88213 | jq -c .amount
curl -s https://claims.internal.claimsetu.in/claims/CLM-88213 | jq -c .amount
```

```plaintext
{"value":4525050,"currency":"INR"}
45250.5
```

> **Note**
> 
> Weighted backendRefs are for canary releases inside one version, such as moving 10% of v2 traffic to a new v2 build. Never split traffic between v1 and v2 by weight. They have different contracts, so a client would get a different response shape on every other call.

---

## 5. Rolling Out v2 and Retiring v1

![Version rollout in two rows. Top row: v2 pilot, two vendors opt in. v2 GA, open to every vendor, in yellow. v1 deprecated, with a Sunset date announced. Bottom row: usage per vendor, who still calls v1, in yellow. Brownout, one hour of 410, in grey. v1 retired, route and pods removed, in black.](../images/openshift-api-versioning/1796031552879-520946814.png)

*A new major version is a migration project with dates, not a single deploy.*

Running two versions costs real money and attention, so keep only two majors live at a time: the current one and the one before it. Every v1 request should be countable per vendor, through the API key or token identity in gateway logs, so you know who still needs help before the Sunset date.

OpenShift itself works the same way for its own APIs. Kubernetes promotes resources from `v1alpha1` to `v1beta1` to `v1`, marks old versions deprecated, and removes them in a later release. OpenShift records who still calls each deprecated version in `APIRequestCount` objects, so admins can find old clients before an upgrade.

```bash
oc get apirequestcounts -o jsonpath='{range .items[?(@.status.removedInRelease!="")]}{.status.removedInRelease}{"\t"}{.status.requestCount}{"\t"}{.metadata.name}{"\n"}{end}'
```

*Lists every API version that is due for removal, with its request count, the same question you ask about your own v1.*

On an OpenShift 4.18 cluster, the output can look like this:

```plaintext
1.32	14	flowschemas.v1beta3.flowcontrol.apiserver.k8s.io
1.32	3	prioritylevelconfigurations.v1beta3.flowcontrol.apiserver.k8s.io
```

| Phase | What clients see | What the platform team does |
|---|---|---|
| Pilot | v2 only for clients who opt in | Header route, close watch on errors |
| General availability | /v2 open to all, v1 unchanged | Docs, examples, catalog entry for v2 |
| Deprecation | Deprecation and Sunset headers on v1 | Email vendors, track v1 calls per vendor |
| Retirement | 410 Gone on v1, then nothing | Brownouts, then delete route and Deployment |

---

## 6. Advik's Fix, Step by Step

1. **Roll back:** restored the old response on `/claims` within the hour and named it v1.
2. **Two Deployments:** `claims-v1` kept the rupee format; `claims-v2` returned paise, both on the same database.
3. **Pilot by header:** two vendors tested v2 for three weeks using `X-API-Version: 2` on the internal host.
4. **Path versions:** published `/v1/claims` and `/v2/claims` on the public Gateway with one HTTPRoute.
5. **Deprecate with dates:** added Sunset headers on v1 with a six month window and tracked calls per vendor.
6. **Retire:** after the last vendor moved and a one hour brownout found no one, removed the v1 rule and Deployment.

Six months later, all six vendors were on v2, the one paisa mismatches had dropped to zero, and not a single patient had waited at a discharge desk because of the change. When finance later asked for a new `gst` field, it was added to v2 as an optional field with no new version at all.

> 💡 **What changed**
> 
> The new response format was exactly the same as on that Wednesday. What changed was how it reached clients: as a separate version, side by side with the old one, with a pilot, dates and usage data instead of a single surprise deploy.

---

## 7. Common Myths

**✅ Pros**

- Reality: only breaking changes need a new major version; additive changes do not.
- Reality: two live majors is a sensible limit; more becomes costly to run and patch.
- Reality: versions of one API can share a database if the data model supports both.
- Reality: the version in the URL is the major only; minor changes stay compatible.

**❌ Cons**

- Myth: every release of the API needs a new version number in the URL.
- Myth: you should keep every old version running forever to be safe.
- Myth: v2 must always have its own new database.
- Myth: clients should call paths like /v2.3.1/claims to be precise.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Breaking change on the same URL | Every client breaks at the same moment | Ship it as a new major version |
| Weight split between v1 and v2 | Clients get different shapes on each call | Route versions by path or header only |
| Mixing styles across APIs | Clients guess wrong and call the wrong version | Pick one style for the whole company |
| No usage data per version | Nobody knows when v1 can be removed | Count v1 calls per client at the gateway |
| Copying the whole codebase for v2 | Every fix must be made twice | Share the core logic and keep thin version adapters |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When do you need a new API version? | Only for breaking changes; additive changes stay in the same version |
| Path or header versioning? | Trade offs of visibility, caching and routing; one style company wide |
| How do you route versions on OpenShift? | HTTPRoute rules by path prefix or header, URLRewrite to strip the prefix |
| Can you canary v2 against v1? | No for different contracts; canary builds within one version instead |
| How do you retire an old version? | Deprecation and Sunset headers, usage per client, brownouts, then remove |

#### A weak answer and a strong one

> We put v1 or v2 in the URL so clients know which version they are using.

> We create a new major version only for breaking changes, like when our claims amount moved from decimal rupees to integer paise. Both versions ran as separate Deployments on one database, and one HTTPRoute sent /v1/claims and /v2/claims to the right pods with a URLRewrite. Two vendors piloted v2 through a header first. We tracked v1 calls per vendor, sent Sunset headers and retired v1 after six months without a single failed claim.

The strong answer explains when to version, how routing works on OpenShift, and how the old version was retired, with a clear business result.

---

## 10. Try This Today

This takes about an hour and is free, on the Red Hat Developer Sandbox or a local kind cluster with Gateway API installed.

- **Two versions:** deploy two small HTTP apps that return different JSON, named `hello-v1` and `hello-v2`, each with a Service.
- **Path routing:** write an HTTPRoute that sends `/v1/hello` and `/v2/hello` to each Service, with a URLRewrite on v2.
- **Header routing:** add a second rule on `/hello` that sends `X-API-Version: 2` to v2 and everything else to v1.
- **Check it:** call each path and header combination with curl and read the route status conditions with `-o jsonpath`.

---

## 11. Key Takeaways

- Version an API only for breaking changes; additive changes stay in the current version.
- Path versioning is the most visible and easiest to route; header versioning suits internal APIs and pilots.
- On OpenShift, one HTTPRoute can send each version to its own Deployment, with URLRewrite to strip the prefix.
- Never weight split traffic between major versions; canary only within one version.
- Keep two majors live at most, count old version calls per client, and retire with dates and brownouts.
- Next up is **OpenShift API integration**, which shows how your own tools and services talk to the OpenShift API itself, with tokens, service accounts and client libraries.
