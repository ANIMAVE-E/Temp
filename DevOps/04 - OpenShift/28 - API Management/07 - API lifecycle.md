# API lifecycle

*OpenShift › API Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-api-lifecycle

Saanvi was a senior DevOps engineer at a logistics startup in Hyderabad. Its shipment tracking API ran on OpenShift and was used by 340 merchant integrations, from small Shopify stores to a large electronics seller. On a Tuesday afternoon, a developer renamed the response field `awb_no` to `awbNumber` because it "looked cleaner". The change passed every unit test and went live at 3 PM.

By 4 PM, the order systems of 57 merchants could not read the airway bill number, so they stopped printing shipping labels. About 12,000 orders sat in warehouses for five hours until the field was renamed back. While digging through the routes that night, Saanvi found something worse: a `/v0` endpoint from 2023 that still took 3% of traffic, ran an old image with known CVEs and had no owner, because the engineer who built it had left. The company had a process for building APIs, but nothing for changing or ending them.

![Map of this topic. A black header node, API lifecycle, points to a dashed box with six parts in two rows. The six stages, design to retirement, in yellow. Publish and run, catalog, gateway and metrics. Design first, OpenAPI and Spectral. Deprecate and retire, Sunset headers then 410, in yellow. Contract checks in CI, oasdiff blocks breaks. Interview questions, what they really ask, in grey.](../images/openshift-api-lifecycle/1796031398913-380759598.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the API Lifecycle Is

> 💡 **In one line**
> 
> The API lifecycle is the planned path every API follows, from design and build through publishing and daily operation to deprecation and retirement, with a clear owner, a written contract and agreed dates at each stage.

Code has a lifecycle too, but APIs are different in one important way: other people's code depends on them. You can refactor a private class any time. You cannot quietly change a field that 340 merchants parse. The lifecycle exists to protect those consumers while still letting the API evolve.

The **contract** sits at the centre. For REST APIs it is usually an OpenAPI document in Git. Every stage reads it, checks against it or publishes it.

---

## 2. The Six Stages

![API lifecycle in two rows. Top row: Design, the spec is reviewed, in yellow. Build and test, the code fits the spec. Publish, the route and the catalog entry. Bottom row: Operate, watch the metrics. Deprecate, with dates and headers, in yellow. Retire, answer 410 and then delete, in black.](../images/openshift-api-lifecycle/1796031404429-54745298.png)

*Every API passes through all six stages. Most incidents come from skipping the first or the last two.*

| Stage | What happens | Typical tools on OpenShift |
|---|---|---|
| Design | Write and review the OpenAPI contract before code | OpenAPI 3.1, Spectral, pull request review |
| Build and test | Implement and test against the contract | OpenShift Pipelines or GitHub Actions, contract tests |
| Publish | Expose through the gateway with policies, list in a catalog | HTTPRoute, Connectivity Link policies, Red Hat Developer Hub or 3scale portal |
| Operate | Watch traffic, errors and latency per version and per consumer | OpenShift monitoring, gateway access logs |
| Deprecate | Announce the end date and point to the replacement | Deprecation and Sunset response headers, catalog status |
| Retire | Remove the route and the workload | 410 Gone for a while, then delete the route and Deployment |

---

## 3. Design First With OpenAPI

In a design first flow, the contract is written and reviewed before anyone writes a handler. Consumers can comment on field names while changing them is still free. Here is a trimmed part of the tracking contract.

```yaml
openapi: 3.1.0
info:
  title: Shipment Tracking API
  version: 1.4.0
paths:
  /v1/shipments/{awb}:
    get:
      operationId: getShipment
      summary: Get one shipment by airway bill number
      description: Returns the current status and last scan of a shipment.
      parameters:
        - name: awb
          in: path
          required: true
          schema:
            type: string
      responses:
        "200":
          description: Shipment found
          content:
            application/json:
              schema:
                type: object
                required: [awb_no, status]
                properties:
                  awb_no:
                    type: string
                  status:
                    type: string
                    enum: [BOOKED, IN_TRANSIT, DELIVERED, RTO]
        "404":
          description: No shipment with this number
```

*api/openapi.yaml: the contract lives in the same repo as the service.*

A linter keeps every contract in the same shape. Spectral is a common open source choice. A small ruleset extends the built in OpenAPI rules and makes some of them errors.

```yaml
extends: ["spectral:oas"]
rules:
  operation-description: error
  operation-operationId: error
  oas3-unused-component: warn
```

*.spectral.yaml: missing descriptions and operation IDs now fail the build.*

```bash
npx --yes @stoplight/spectral-cli@6 lint api/openapi.yaml --fail-severity=error
```

If someone adds an operation without a description, the output looks similar to this:

```plaintext
/workspace/api/openapi.yaml
 31:9  error  operation-description  Operation "description" must be present and non-empty string.  paths./v1/shipments.get

✖ 1 problem (1 error, 0 warnings, 0 infos, 0 hints)
```

---

## 4. Guarding the Contract in CI

Linting catches style problems. It cannot tell you that a change will break consumers. For that, compare the new contract with the one on the main branch. **oasdiff** is an open source tool that does exactly this and exits with an error when it finds a breaking change.

![Contract checks in the pipeline. Top row: a pull request changes openapi.yaml. Spectral lints style and required fields. oasdiff breaking compares the change with main, in yellow. Below it, two outcomes: a breaking change blocks the pull request and the team plans a v2, in grey. No breaks means the pull request is merged, and below that Argo CD syncs the route and catalog, in black.](../images/openshift-api-lifecycle/1796031405482-453380955.png)

*A breaking change can still ship, but only as a new version, never as a silent edit.*

```yaml
name: api-contract
on:
  pull_request:
    paths:
      - "api/openapi.yaml"
jobs:
  contract:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: actions/setup-node@v4
        with:
          node-version: 22
      - name: Lint the contract
        run: npx --yes @stoplight/spectral-cli@6 lint api/openapi.yaml --fail-severity=error
      - name: Block breaking changes
        env:
          BASE_REF: ${{ github.base_ref }}
        run: |
          mkdir -p base
          git show "origin/$BASE_REF:api/openapi.yaml" > base/openapi.yaml
          docker run --rm -v "$PWD":/work -w /work tufin/oasdiff breaking base/openapi.yaml api/openapi.yaml --fail-on ERR
```

*.github/workflows/api-contract.yml: runs on every pull request that touches the contract. The same two steps work as tasks in OpenShift Pipelines.*

Had this check existed in Tuesday's release, the rename would have failed in CI. The report looks similar to this:

```plaintext
1 changes: 1 error, 0 warning, 0 info
error	[response-required-property-removed] at api/openapi.yaml
	in API GET /v1/shipments/{awb}
		removed the required property 'awb_no' from the response with the '200' status
```

| Change | Breaking? | Why |
|---|---|---|
| Add an optional response field | No | Old clients ignore fields they do not know |
| Add an optional query parameter | No | Old requests still work without it |
| Rename or remove a response field | Yes | Clients reading the old name get nothing |
| Make an optional request field required | Yes | Old requests now fail validation |
| Add a new value to a response enum | Often | Strict clients may crash on an unknown value |

---

## 5. Publish and Run It

Publishing means three things: the route on the Gateway, the policies on that route, and a catalog entry so people can find the API and its owner. Red Hat Developer Hub, Red Hat's build of Backstage, reads a `catalog-info.yaml` from the repo.

```yaml
apiVersion: backstage.io/v1alpha1
kind: API
metadata:
  name: shipments-api-v1
  description: Track shipments by airway bill number, version 1
spec:
  type: openapi
  lifecycle: production
  owner: group:default/tracking-team
  system: tracking
  definition:
    $text: ./api/openapi.yaml
```

*catalog-info.yaml: the owner field means an API can never become an orphan like the old /v0 did.*

While the API is in production, watch requests, errors and latency per version and, through the API key or token identity, per consumer. The question "who still calls v1?" must be answerable in one query, because you will need it at deprecation time.

> **Note**
> 
> The lifecycle field is a status for humans. Change it from production to deprecated in the same pull request that adds the deprecation headers, so the catalog and the gateway never disagree.

---

## 6. Deprecate, Then Retire

Deprecation is a promise with a date. Tell consumers in three places: an email or changelog, the catalog status, and the API responses themselves. Two standard headers carry the message: `Deprecation` (RFC 9745) says when the API was deprecated, and `Sunset` (RFC 8594) says when it will stop working. Gateway API can add them without touching the service.

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shipments-v0
  namespace: tracking
spec:
  parentRefs:
    - name: tracking-gw
      namespace: openshift-ingress
  hostnames:
    - api.dakroute.in
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /v0/shipments
      filters:
        - type: ResponseHeaderModifier
          responseHeaderModifier:
            add:
              - name: Deprecation
                value: "@1796083200"
              - name: Sunset
                value: "Wed, 30 Jun 2027 23:59:59 GMT"
              - name: Link
                value: '<https://developers.dakroute.in/migrate-v0>; rel="deprecation"'
      backendRefs:
        - name: shipments-v0
          port: 8080
```

*The Deprecation value is a Unix timestamp for 1 December 2026; the Sunset date is the last day v0 will answer.*

```bash
oc apply -f shipments-v0-route.yaml
curl -sI https://api.dakroute.in/v0/shipments/DR1029384756 | grep -iE "^(http|deprecation|sunset|link)"
```

```plaintext
httproute.gateway.networking.k8s.io/shipments-v0 configured
HTTP/2 200
deprecation: @1796083200
sunset: Wed, 30 Jun 2027 23:59:59 GMT
link: <https://developers.dakroute.in/migrate-v0>; rel="deprecation"
```

Retirement follows a fixed order. Contact the last consumers by name, run one or two short planned *brownouts* where v0 returns errors for an hour so forgotten callers notice, then switch the route to a tiny service that answers `410 Gone` with a link to the new version. After a few quiet weeks, delete the route and the old Deployment.

```bash
oc scale deployment/shipments-v0 -n tracking --replicas=0
oc delete httproute/shipments-v0 -n tracking
oc delete deployment/shipments-v0 service/shipments-v0 -n tracking
```

*The final cleanup, run only after the 410 period ends and traffic is zero.*

---

## 7. Saanvi's Fix, Step by Step

1. **Contract in Git:** wrote `api/openapi.yaml` from the live API and made it the source of truth.
2. **Lint and diff in CI:** added Spectral and oasdiff to every pull request that touches the contract.
3. **Owners in the catalog:** registered every API in Developer Hub with an owner team and a lifecycle status.
4. **Deprecate v0:** added Deprecation, Sunset and Link headers and emailed the 11 merchants still calling it.
5. **Brownouts:** two one hour brownouts in May found three more forgotten callers.
6. **Retire:** 410 Gone from 1 July, then the route, image and Deployment were deleted in August.

In October, the same developer wanted the cleaner field name again. This time the pull request failed with a clear oasdiff error, the team added `awbNumber` as a new field next to `awb_no`, and planned the removal for v2. No merchant noticed anything, and the old CVE ridden v0 image was gone from the cluster.

> 💡 **What changed**
> 
> The developers were just as careful as before. What changed was that the contract became a checked artefact with an owner, and every API now had a known beginning, middle and end instead of an open ended life.

---

## 8. Common Myths

**✅ Pros**

- Reality: additive changes are safe; renames and removals need a new version.
- Reality: deprecation needs a date, headers and direct contact with consumers.
- Reality: retiring APIs is a security task, because old versions keep old CVEs.
- Reality: a design review takes an hour; a broken integration takes days.

**❌ Cons**

- Myth: if the unit tests pass, the API change is safe for consumers.
- Myth: a line in the changelog is enough to deprecate an API.
- Myth: old API versions are harmless if nobody complains about them.
- Myth: design first slows teams down too much to be worth it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Contract written after the code | Docs drift and nobody trusts them | Write the OpenAPI file first and review it |
| No breaking change check | A rename breaks clients in production | Run oasdiff against main in CI |
| Deprecating without a date | Consumers never plan the move | Send Deprecation and Sunset headers with real dates |
| Retiring without usage data | Silent callers break on the last day | Check calls per consumer and run brownouts |
| No owner in the catalog | Orphan APIs run old images for years | Require an owner field for every API |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the stages of an API lifecycle? | Design, build and test, publish, operate, deprecate, retire, with an owner throughout |
| What is design first? | OpenAPI contract written and reviewed before code |
| How do you stop breaking changes reaching production? | Contract diff against main in CI, such as oasdiff, failing on errors |
| How do you deprecate an API? | Dates, Deprecation and Sunset headers, catalog status, direct contact, usage tracking |
| How do you know it is safe to retire? | Zero traffic per consumer, brownouts done, 410 period passed |

#### A weak answer and a strong one

> The API lifecycle is when we create the API, then maintain it and then delete it when it is old.

> Every API goes through design, build and test, publish, operate, deprecate and retire. We wrote OpenAPI contracts first, linted them with Spectral and ran oasdiff in CI so a rename failed the pull request. APIs were listed in Developer Hub with an owner. To retire our v0 tracking API we sent Deprecation and Sunset headers from the HTTPRoute, emailed the remaining merchants, ran two brownouts and then served 410 before deleting it.

The strong answer covers both ends of the lifecycle, names real checks and shows a retirement done with care, which is the part most candidates skip.

---

## 11. Try This Today

This takes about 45 minutes on a laptop with Node.js and Docker, and costs nothing.

- **Write a contract:** create a small `openapi.yaml` with one GET endpoint and a response with two required fields.
- **Lint it:** add the `.spectral.yaml` above and run the Spectral command; fix every error.
- **Break it on purpose:** copy the file, rename one response field, and run `oasdiff breaking` through the `tufin/oasdiff` image to see the error.
- **Add headers:** in the free Developer Sandbox or a kind cluster with Gateway API, add the Deprecation and Sunset headers to an HTTPRoute and check them with `curl -sI`.

---

## 12. Key Takeaways

- The API lifecycle runs from design to retirement, and every stage needs an owner and a written contract.
- Design first with OpenAPI lets consumers review names while changes are still free.
- Spectral checks style; oasdiff in CI blocks breaking changes before they reach users.
- Deprecate with real dates using Deprecation and Sunset headers, catalog status and direct contact.
- Retire with usage data, brownouts and a 410 period, then delete the route and the old workload.
- Next up is **API versioning**, which shows how to run v1 and v2 side by side on OpenShift and move consumers between them safely.
