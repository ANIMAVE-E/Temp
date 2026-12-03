# oc explain

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-explain

Nitya was a platform engineer at a general insurance company in Pune. The team was moving 40 internal apps from old virtual machines onto an OpenShift cluster, and Nitya owned the networking part. On a Tuesday evening the claims API needed a secure Route before the 9 AM demo. Nitya copied a Route from a blog post, changed the names and ran `oc apply`. The cluster rejected it with an `unknown field` error.

Nitya opened four browser tabs of documentation. One page was for OpenShift 3.11, one was for a different product, and two disagreed about a field name. Ninety minutes later the Route still did not exist and the demo was looking shaky. A senior colleague walked past, typed one command into Nitya's terminal and had the answer in under a minute. That command was `oc explain`, and it is the reference manual that lives inside every cluster.

![Map of this topic. A black header node reads oc explain and points to a dashed box with six parts. What it does, field docs from the cluster. Recursive and versions, the --recursive and --api-version flags. Where data comes from, the OpenAPI schema. Fixing real YAML, Nitya's Route error. Reading the output, the KIND, FIELD and FIELDS sections. Interview questions, what they really ask.](../images/openshift-oc-explain/1796026896721-934627538.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc explain Actually Does

> 💡 **In one line**
> 
> `oc explain` prints the documentation for any resource type or field that your OpenShift cluster knows about, including its type, description, required flag, allowed values and child fields, read straight from the cluster's own API schema.

Every object you create in OpenShift, a Pod, a Deployment, a Route, an ImageStream, a Subscription for an Operator, has a schema. The schema says which fields exist, what type each one is, which are required and what they mean. `oc explain` reads that schema and shows it in your terminal.

The big win is that the answer always matches *your* cluster. A blog post might describe an older version. The documentation site might be for a newer one. The schema on your API server is the exact truth for the cluster you are about to apply YAML to.

`oc` is built on top of `kubectl`, so `oc explain` and `kubectl explain` behave the same way. The difference is that on OpenShift the schema also includes OpenShift API groups such as `route.openshift.io`, `image.openshift.io` and `build.openshift.io`.

---

## 2. Where the Answers Come From

When you run `oc explain`, nothing is hard coded inside the `oc` binary. It asks the API server for the OpenAPI description of all the types it serves, then walks down the path you typed.

![Flow from top to bottom. You run oc explain route.spec.tls. The API server serves its schema at /openapi/v3. The schemas it knows, highlighted in yellow, cover Kubernetes types, OpenShift types and CRDs. oc walks the path route, then spec, then tls. The result, in black, is printed docs with the type, description and child fields.](../images/openshift-oc-explain/1796026897571-338597618.png)

*oc explain reads the live schema from your API server, then walks the field path you typed.*

- **Built in Kubernetes types:** Pod, Service, Deployment, ConfigMap, Secret and the rest of the core and apps groups.
- **OpenShift types:** Route, BuildConfig, ImageStream, Project, SecurityContextConstraints and others that OpenShift adds.
- **Custom resources:** anything an Operator installs through a CustomResourceDefinition, as long as the CRD publishes a structural schema. Most modern Operators do.

Since Kubernetes 1.27, which OpenShift 4.14 is built on, `explain` uses the richer OpenAPI v3 schema by default. That is why you now see allowed values listed as `enum` lines. If you ever need the older output, `--output=plaintext-openapiv2` still exists.

---

## 3. Reading the Output

Start with the top of a resource. The output below is from an OpenShift 4.18 cluster, trimmed for space; descriptions vary slightly between versions.

```bash
oc explain route
```

*Ask for the top level of the Route type. Singular, plural and short names all work.*

```plaintext
GROUP:      route.openshift.io
KIND:       Route
VERSION:    v1

DESCRIPTION:
    A route allows developers to expose services through an HTTP(S) aware load
    balancing and proxy layer via a public DNS entry.

FIELDS:
  apiVersion	<string>
  kind	<string>
  metadata	<ObjectMeta>
  spec	<RouteSpec> -required-
  status	<RouteStatus>
```

- **GROUP, KIND, VERSION:** together they give you the exact `apiVersion` and `kind` to write at the top of your YAML: `route.openshift.io/v1` and `Route`. Core types like Pod show no GROUP line because they live in the core group, written simply as `v1`.
- **DESCRIPTION:** what the object or field is for, taken from the Go source comments.
- **FIELDS:** the children of this level, each with its type in angle brackets.
- **-required-:** the API server will reject the object if this field is missing.

#### Drilling into a field

Use dots to walk down. This is the command Nitya's colleague typed.

```bash
oc explain route.spec.tls
```

```plaintext
GROUP:      route.openshift.io
KIND:       Route
VERSION:    v1

FIELD: tls <TLSConfig>

DESCRIPTION:
    tls provides the ability to configure certificates and termination for the
    route.

FIELDS:
  caCertificate	<string>
  certificate	<string>
  destinationCACertificate	<string>
  insecureEdgeTerminationPolicy	<string>
  enum: Allow, None, Redirect, ""
  key	<string>
  termination	<string> -required-
  enum: edge, reencrypt, passthrough
```

Two facts jump out. The field is called `termination`, not `terminate`, and it accepts only `edge`, `reencrypt` or `passthrough`. That was the whole bug.

---

## 4. The Flags Worth Knowing

#### See the whole tree with --recursive

```bash
oc explain deployment.spec.strategy --recursive
```

*`--recursive` prints every nested field name and type without the long descriptions.*

```plaintext
GROUP:      apps
KIND:       Deployment
VERSION:    v1

FIELD: strategy <DeploymentStrategy>

DESCRIPTION:
    The deployment strategy to use to replace existing pods with new ones.

FIELDS:
  rollingUpdate	<RollingUpdateDeployment>
    maxSurge	<IntOrString>
    maxUnavailable	<IntOrString>
  type	<string>
  enum: Recreate, RollingUpdate
```

Indentation shows nesting. Here `maxSurge` sits under `rollingUpdate`, so in YAML you write `spec.strategy.rollingUpdate.maxSurge`. On big types like `pod.spec` the recursive tree runs to hundreds of lines, so pipe it to `less` or `grep`.

#### Pick a version with --api-version

```bash
oc explain hpa.spec --api-version=autoscaling/v2
oc explain subscription.spec --api-version=operators.coreos.com/v1alpha1
```

*When a kind exists in more than one group or version, name the one you want.*

#### Find the right name first

```bash
oc api-resources --api-group=route.openshift.io
```

*If you are not sure what a resource is called, list it before explaining it.*

```plaintext
NAME     SHORTNAMES   APIVERSION              NAMESPACED   KIND
routes                route.openshift.io/v1   true         Route
```

| Command | What it shows | When to use it |
|---|---|---|
| oc explain pod | Top level fields of Pod | Starting a new manifest |
| oc explain pod.spec.containers.resources | One nested field with docs | Checking a single field name or type |
| oc explain deploy.spec --recursive | Full field tree, no descriptions | Finding where a field lives |
| oc explain hpa --api-version=autoscaling/v2 | A specific group and version | Kinds served in several versions |
| oc explain pod --output=plaintext-openapiv2 | Older v2 style output | Comparing with old notes or scripts |
| oc api-resources | Every type the cluster serves | Finding names, short names and groups |

---

## 5. Fixing Nitya's Route, Step by Step

Here is the original failure. Notice that the error names the exact path of the bad field.

```plaintext
Error from server (BadRequest): error when creating "route.yaml": Route in version "v1" cannot be handled as a Route: strict decoding error: unknown field "spec.tls.terminate"
```

![Workflow in two rows. First row: apply fails with an unknown field error, then find the kind with oc api-resources, then explain the path with oc explain kind.spec, highlighted in yellow. Second row: fix the field using the exact name and enum, highlighted in yellow, then run a server dry run with oc apply --dry-run=server, then apply for real and the resource is created, shown in black.](../images/openshift-oc-explain/1796026898393-329814902.png)

*The loop for any rejected manifest: read the error, explain the path, fix, dry run, apply.*

1. **Read the path in the error:** `spec.tls.terminate` tells you exactly where to look.
2. **Explain the parent:** `oc explain route.spec.tls` lists the real field names.
3. **Fix the field and value:** change `terminate` to `termination` and pick a value from the enum.
4. **Check the rest of the tree:** `oc explain route.spec --recursive | less` confirms `to`, `port.targetPort` and `host` are spelled right.
5. **Dry run on the server:** `oc apply -f route.yaml --dry-run=server` runs full validation without saving anything.
6. **Apply for real** and test the URL with `curl -I`.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-api
  namespace: claims
spec:
  host: claims.apps.ocp.example.in
  to:
    kind: Service
    name: claims-api
    weight: 100
  port:
    targetPort: 8080-tcp
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect

```

*The corrected Route. Edge termination at the router, and plain HTTP requests get redirected to HTTPS.*

```bash
oc apply -f route.yaml --dry-run=server
oc apply -f route.yaml
oc get route claims-api -n claims
```

```plaintext
route.route.openshift.io/claims-api created (server dry run)
route.route.openshift.io/claims-api created
NAME         HOST/PORT                    PATH   SERVICES     PORT       TERMINATION     WILDCARD
claims-api   claims.apps.ocp.example.in          claims-api   8080-tcp   edge/Redirect   None
```

> **Note**
> 
> `oc explain` documents fields. It does not check your file. For checking, use `oc apply --dry-run=server`, which sends the object through the real admission chain, including OpenShift's security checks, without creating it.

---

## 6. Explaining Operator Resources

Operators add new kinds through CRDs, and those are often the least documented part of a cluster. `oc explain` works on them too. For example, before writing an Operator Subscription you can check every field the Operator Lifecycle Manager accepts.

```bash
oc explain subscription.spec
```

```plaintext
GROUP:      operators.coreos.com
KIND:       Subscription
VERSION:    v1alpha1

FIELD: spec <Object>

FIELDS:
  channel	<string>
  config	<Object>
  installPlanApproval	<string>
  name	<string> -required-
  source	<string> -required-
  sourceNamespace	<string> -required-
  startingCSV	<string>
```

Output trimmed. If a CRD shows only `<Object>` with no child fields, its author did not publish a detailed schema. Then the Operator's own documentation is your only guide.

> 💡 **Why seniors reach for it first**
> 
> Documentation answers the question for some version of the product. `oc explain` answers it for the cluster in front of you, in seconds, with no browser and no guessing about which page matches your version.

---

## 7. Common Myths

**✅ Pros**

- Reality: it reads the live schema, so it covers OpenShift types and installed Operator CRDs too.
- Reality: it shows what your cluster serves, which is more reliable than any web page for that cluster.
- Reality: it only documents fields; server side dry run is what validates a file.
- Reality: it works offline from the internet as long as you can reach the API server.

**❌ Cons**

- Myth: oc explain only knows about basic Kubernetes objects like Pods.
- Myth: the docs website is always more accurate than oc explain.
- Myth: if oc explain shows the field, your YAML will definitely apply.
- Myth: oc explain needs internet access to fetch documentation.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing field case, like spec.Containers | error: field "Containers" does not exist | Field names are case sensitive; copy them exactly |
| Reading only the top level | Nested fields stay a mystery | Add --recursive and pipe to less or grep |
| Ignoring the enum line | A value like Edge is rejected | Use one of the listed values in the exact case |
| Treating explain as a validator | Typos slip past until apply time | Run oc apply --dry-run=server before applying |
| Copying DeploymentConfig examples | Deprecated since OpenShift 4.14 | Check oc explain deployment and use Deployments |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does oc explain do? | Shows schema docs for kinds and fields from the cluster's OpenAPI data |
| Where does it get its information? | The API server's OpenAPI v3 endpoint, so it matches the cluster version |
| How do you see nested fields quickly? | --recursive, with dots to walk paths like pod.spec.containers |
| Does it work for custom resources? | Yes, when the CRD publishes a structural schema |
| explain vs dry run? | explain documents fields; --dry-run=server validates a real object |

#### A weak answer and a strong one

> oc explain explains what a resource is, like a help command.

> oc explain reads the OpenAPI schema from the API server and prints the type, description, required flag and allowed values for any field path, like route.spec.tls. Because it is live, it covers OpenShift types and Operator CRDs and always matches the cluster version. I use it with --recursive to find fields, then validate with oc apply --dry-run=server. It once turned a 90 minute docs hunt over a Route field into a one minute fix.

The strong answer explains where the data comes from, names the flags and connects explain to validation, which shows real working habits.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. Any Kubernetes cluster works for the non OpenShift parts with `kubectl explain`.

- **Step 1:** run `oc explain pod.spec.containers.livenessProbe` and list the three probe handlers you find.
- **Step 2:** run `oc explain route.spec --recursive` and find where `insecureEdgeTerminationPolicy` lives.
- **Step 3:** write a Route with a deliberate typo, apply it with `--dry-run=server` and read the error.
- **Step 4:** fix it using only `oc explain`, with no browser open.

---

## 11. Key Takeaways

- oc explain prints field documentation straight from your cluster's OpenAPI schema.
- It covers Kubernetes types, OpenShift types like Route and BuildConfig, and Operator CRDs.
- Walk paths with dots, use --recursive for the tree and --api-version to pick a version.
- Read the enum and -required- markers; they explain most rejected manifests.
- Pair it with oc apply --dry-run=server, because explain documents and dry run validates.
- Next up is **oc adm**, which covers the administrator commands for nodes, permissions, upgrades and cluster diagnostics.
