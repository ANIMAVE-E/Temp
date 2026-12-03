# Templates

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-templates-2

Charvi was the only platform engineer at an insurance startup in Pune that ran its claims portal on OpenShift. Four microservices, three environments (dev, UAT and prod), and one folder of plain YAML per service per environment. That was 12 folders and 46 files that were 90% identical. Every release meant copying a file, changing a few lines by hand and hoping nothing was missed.

One Thursday evening something was missed. Charvi copied the UAT Route for `claims-api` into the prod folder and forgot to change the host. Prod traffic for `claims.insurely.example.com` stopped reaching the new pods, and for 25 minutes about 1,800 customers saw an error page while filing claims. The fix took one line. In the review the team lead asked a simple question: why are we copying YAML at all? The answer was Helm templates.

![Map of this topic. A black header node, Helm Templates, points to a dashed box with six parts. Built-in objects, Values, Release and Chart, and named templates, _helpers.tpl and include, are yellow. Functions and pipelines, quote, default and nindent, OpenShift fit, Routes and checks, and control flow, if, with and range, are white. Interview questions, what they really ask, is grey.](../images/openshift-templates-2/1796030562723-451932557.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Helm Templates Are

> 💡 **In one line**
> 
> A Helm template is a Kubernetes or OpenShift YAML file with placeholders written in the Go template language, which Helm fills in from values to produce the final manifests it sends to the cluster.

Every file inside a chart's `templates/` folder is a template. Helm combines them with your values and renders plain YAML. The OpenShift API server never sees the curly braces, only the finished Deployment, Service and Route objects.

This is the difference between copying YAML and generating it. With templates, Charvi keeps one `route.yaml` for all three environments. What changes per environment, such as the host, the replica count or the image tag, lives in small values files.

---

## 2. How Rendering Works

When you run `helm install`, `helm upgrade` or `helm template`, the same rendering step happens first.

![Rendering flow from top to bottom. A dashed box holds three inputs side by side: the templates folder with YAML placeholders, values.yaml with the chart defaults, and overrides from -f values-prod.yaml and --set. All three feed the template engine, Go templates plus Sprig functions, highlighted in yellow. The engine produces rendered manifests, plain Kubernetes YAML, which go to the OpenShift API server in black, which stores and runs the objects.](../images/openshift-templates-2/1796030568309-740759380.png)

*Helm merges values, renders every template, and only then talks to the cluster.*

- **Values are merged first:** the chart's `values.yaml` is the base, then each `-f` file in order, then `--set` flags. Later sources win.
- **Every file is rendered:** files starting with an underscore, such as `_helpers.tpl`, hold shared snippets and produce no manifest of their own.
- **Output must be valid YAML:** if a template renders broken YAML or an unknown field, the install fails before anything is created.

The fastest way to see this is `helm template`, which renders locally and prints the result without touching any cluster.

```bash
helm template claims-prod ./claims-api -f values-prod.yaml --api-versions route.openshift.io/v1/Route
```

*Render the chart locally as release claims-prod with the prod values. The --api-versions flag tells Helm to pretend the cluster serves OpenShift Routes.*

---

## 3. Built-in Objects You Will Use Every Day

Inside a template, the dot (`.`) is the current scope. At the top level it holds a few objects Helm gives you.

| Object | What it holds | Example use |
|---|---|---|
| .Values | Merged values from values.yaml, -f files and --set | {{ .Values.replicaCount }} |
| .Release | Name, Namespace, Revision, IsInstall, IsUpgrade, Service | Resource names and labels per release |
| .Chart | Fields from Chart.yaml such as Name, Version, AppVersion | Default image tag from AppVersion |
| .Capabilities | Kubernetes version and API versions the cluster serves | Render a Route only on OpenShift |
| .Files | Non template files inside the chart | Load a config file into a ConfigMap |
| .Template | Name and BasePath of the current template | Debugging and error messages |

---

## 4. Values, Functions and Pipelines

Here is the start of the values file Charvi wrote for `claims-api`. Every key is something that differs between environments or that a team might want to tune.

```yaml
replicaCount: 2

image:
  repository: quay.io/insurely/claims-api
  tag: ""
  pullPolicy: IfNotPresent

service:
  port: 8080

route:
  enabled: true
  host: ""
  tls: edge

env:
  LOG_LEVEL: info
  DB_POOL_SIZE: 10

resources:
  requests:
    cpu: 200m
    memory: 256Mi
  limits:
    memory: 512Mi
```

*claims-api/values.yaml: the defaults every environment starts from.*

Templates read these with `{{ .Values.image.repository }}`. To change a value on the way out, you call a function. Helm ships the Go template built ins plus the Sprig library of more than 100 functions, and a typical chart uses about a dozen of them. A pipe (`|`) passes the result of one step as the last argument of the next, just like in a Linux shell.

| Function | What it does | Example |
|---|---|---|
| quote | Wraps the value in double quotes | {{ .Values.env.DB_POOL_SIZE \| quote }} gives "10" |
| default | Uses a fallback when the value is empty | {{ .Values.image.tag \| default .Chart.AppVersion }} |
| required | Stops rendering with your message if the value is empty | {{ required "route.host is required" .Values.route.host }} |
| toYaml | Turns a map or list from values into YAML text | {{ toYaml .Values.resources }} |
| nindent | Adds a new line, then indents every line by N spaces | {{ toYaml .Values.resources \| nindent 12 }} |
| include | Renders a named template so you can pipe it | {{ include "claims-api.labels" . \| nindent 4 }} |

> **Note**
> 
> Environment variable values in Kubernetes must be strings. `DB_POOL_SIZE: 10` is a number in YAML, so without `quote` the Deployment would be rejected. This one function prevents a very common install failure.

---

## 5. Control Flow and Whitespace

Templates have three control structures, and each one ends with `{{ end }}`.

- **if / else if / else:** renders a block only when a condition is true. Empty strings, zero, false, nil and empty lists all count as false.
- **with:** changes the dot to a value for the block, and skips the block if that value is empty.
- **range:** loops over a list or a map. For a map, you get the key and value in sorted key order.

Here is the Deployment template. Look at how `with` and `range` build the env list only when `.Values.env` has entries.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "claims-api.fullname" . }}
  labels:
    {{- include "claims-api.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "claims-api.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "claims-api.selectorLabels" . | nindent 8 }}
    spec:
      containers:
        - name: {{ .Chart.Name }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
          {{- with .Values.env }}
          env:
            {{- range $key, $value := . }}
            - name: {{ $key }}
              value: {{ $value | quote }}
            {{- end }}
          {{- end }}
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
```

*claims-api/templates/deployment.yaml*

The dash inside `{{-` trims all whitespace and new lines to its left, and `-}}` trims to its right. Without the dashes, every `with`, `range` and `end` line would leave a blank line in the output. A dash on the wrong side can glue two lines together and break the YAML, so always render and look.

---

## 6. Named Templates in _helpers.tpl

Labels and names appear in every resource, so define them once in `templates/_helpers.tpl`.

```plaintext
{{- define "claims-api.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "claims-api.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "claims-api.labels" -}}
{{ include "claims-api.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}
```

*claims-api/templates/_helpers.tpl: three named templates. Names are trimmed to 63 characters because Kubernetes label values and many names cannot be longer.*

- **define:** creates a named template. Template names are global across the chart and its subcharts, so prefix them with the chart name.
- **include:** renders a named template and returns a string, so you can pipe it into `nindent`. Always pass the dot (`.`) as the second argument, or the helper sees nothing.
- **template:** the older Go action that also renders a named template, but its output cannot be piped. In Helm charts, prefer `include`.

---

## 7. Templates That Fit OpenShift

Charvi's chart also needs to install on a plain Kubernetes cluster used by the data team, where Routes do not exist. `.Capabilities.APIVersions.Has` asks whether the cluster serves an API, so the same chart works in both places.

```yaml
{{- if and .Values.route.enabled (.Capabilities.APIVersions.Has "route.openshift.io/v1/Route") }}
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: {{ include "claims-api.fullname" . }}
  labels:
    {{- include "claims-api.labels" . | nindent 4 }}
spec:
  host: {{ required "route.host is required, for example claims.example.com" .Values.route.host }}
  to:
    kind: Service
    name: {{ include "claims-api.fullname" . }}
  port:
    targetPort: http
  tls:
    termination: {{ .Values.route.tls }}
    insecureEdgeTerminationPolicy: Redirect
{{- end }}
```

*claims-api/templates/route.yaml: rendered only on clusters that serve Routes, and only with a host.*

![Decision flow for the Route template, top to bottom. route.yaml is rendered during install, upgrade or template. First question: is route.enabled true? If no, the Route is skipped and the file produces no output, shown in grey. If yes, second question in yellow: does the cluster serve route.openshift.io/v1? If no, the Route is skipped because it is a plain Kubernetes cluster, in grey. If yes, third question in yellow: does route.host have a value? If no, rendering fails and required prints the message. If yes, the Route is rendered with the right host, shown in black.](../images/openshift-templates-2/1796030569648-682468459.png)

*Two guards decide whether a Route appears, and required makes sure it never appears with an empty host.*

Two more OpenShift habits matter. Do not hard code `runAsUser`: the default `restricted-v2` SCC gives each project its own UID range and rejects a fixed UID outside it. And since `helm template` has no cluster to ask, pass `--api-versions route.openshift.io/v1/Route` to see the Route locally.

---

## 8. Render, Lint and Dry Run Before You Install

Charvi now follows the same routine before every change reaches prod.

1. **Lint the chart:** `helm lint ./claims-api -f values-prod.yaml` catches template syntax errors, broken YAML and missing chart fields.
2. **Render locally:** `helm template claims-prod ./claims-api -f values-prod.yaml --api-versions route.openshift.io/v1/Route` and read the output.
3. **Check against the cluster:** `helm upgrade --install claims-prod ./claims-api -n claims-prod -f values-prod.yaml --dry-run=server` renders with the real cluster's capabilities without changing anything.
4. **Install for real:** run the same command without `--dry-run`.
5. **Confirm what was applied:** `helm get manifest claims-prod -n claims-prod` prints exactly what Helm sent.

The prod values file is now tiny, and the host can never be forgotten silently.

```yaml
replicaCount: 3
route:
  host: claims.insurely.example.com
```

*values-prod.yaml: only what is different in prod.*

If someone forgets the host, rendering stops before anything reaches the cluster. On a laptop with Helm installed the error looks like this; the line and column point at the `required` call.

```plaintext
Error: execution error at (claims-api/templates/route.yaml:9:11): route.host is required, for example claims.example.com
```

With the prod values in place, `helm template` prints the finished manifests. Helm sorts them by kind, so the Service comes before the Deployment and the Route comes last. Trimmed to the Route, the output looks like this.

```plaintext
---
# Source: claims-api/templates/route.yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-prod
  labels:
    app.kubernetes.io/name: claims-api
    app.kubernetes.io/instance: claims-prod
    app.kubernetes.io/version: "2.7.1"
    app.kubernetes.io/managed-by: Helm
    helm.sh/chart: claims-api-1.4.0
spec:
  host: claims.insurely.example.com
  to:
    kind: Service
    name: claims-prod
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

> 💡 **What changed for Charvi**
> 
> The 46 copied files became one chart with 4 templates and three small values files. The next release took 6 minutes instead of an hour, and the bug that caused the 25 minute outage is now impossible: a missing host fails the render, and a wrong host shows up in one short diff of values-prod.yaml.

---

## 9. Myths and Beginner Mistakes

#### Myth vs Reality

**✅ Pros**

- Reality: templates are normal YAML with a few placeholders, and most charts use the same 10 or 12 functions.
- Reality: Helm renders everything on your machine or in the client first, so you can see the exact YAML before it is applied.
- Reality: Helm charts install on OpenShift like on any Kubernetes cluster, and the Developer console can install them from the Helm catalog.
- Reality: required, quote and Capabilities checks make templates safer than hand edited copies.

**❌ Cons**

- Myth: Helm templates are a programming language you must master first.
- Myth: Helm is a black box and you cannot know what it will create.
- Myth: Helm is for vanilla Kubernetes and does not suit OpenShift.
- Myth: templates add risk because logic can go wrong.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using toYaml without nindent | Nested YAML lands at the wrong indent and the install fails | Pipe into nindent with the right number of spaces |
| Forgetting quote on env values | Numbers and true or false are rejected where strings are needed | Quote every env value and annotation |
| Calling include without the dot | The helper renders empty names and labels | Always write include "name" . |
| Using template instead of include | Output cannot be piped, so indentation breaks | Use include for anything you indent |
| Hard coding runAsUser: 1000 | Pods are rejected by the restricted-v2 SCC on OpenShift | Leave the UID out and let OpenShift assign it |
| Installing without rendering first | Surprises appear in prod, not on your laptop | Run helm lint, helm template and --dry-run=server |

---

## 10. Interview Questions on This Topic

These questions often come with a small chart on screen.

| Question | What a strong answer includes |
|---|---|
| What does Helm do with the templates folder? | Merges values, renders every file with Go templates and Sprig, sends plain YAML to the API |
| include vs template? | include returns a string you can pipe into nindent; template writes output directly |
| Why use nindent with toYaml? | toYaml has no indent of its own; nindent adds a new line and the right indent |
| How do you make a value mandatory? | The required function with a clear message, so rendering fails early |
| One chart for OpenShift and plain Kubernetes? | Capabilities.APIVersions.Has to render a Route or an Ingress, no fixed UIDs |

#### A weak answer and a strong one

> Helm templates are YAML files where you put variables in curly braces, and Helm replaces them with values.

> Helm templates are manifests written in Go templates with the Sprig functions. Helm merges values.yaml, any -f files and --set flags, renders every file in templates, and only then sends plain YAML to the API server. I keep labels and names in _helpers.tpl with define and include, use required for values like the Route host, and check Capabilities.APIVersions.Has so the same chart renders a Route on OpenShift. Before any prod install I run helm template and a server side dry run.

The second answer explains the order of operations and shows a real safety habit.

---

## 11. Try This Today

You only need Helm on your laptop. The free Developer Sandbox for Red Hat OpenShift covers the last step.

- **Create a chart:** run `helm create claims-api` and open `templates/_helpers.tpl` and `templates/deployment.yaml`.
- **Render it:** run `helm template demo ./claims-api` and find where each value from `values.yaml` ends up.
- **Add a Route:** create `templates/route.yaml` from section 7, then render with and without `--api-versions route.openshift.io/v1/Route`.
- **Break it on purpose:** leave `route.host` empty and render with `--api-versions route.openshift.io/v1/Route` to see the required message.
- **Install it:** on the Developer Sandbox, run `helm install demo ./claims-api --set route.host=demo.example.com --dry-run=server`, then without the dry run. Use a host under your sandbox's apps domain if you want it to be reachable.

---

## 12. Key Takeaways

- Helm templates are YAML files with Go template placeholders that Helm fills from merged values.
- Values merge in order: values.yaml, then each -f file, then --set flags.
- quote, default, required, toYaml, nindent and include cover most real charts.
- Keep names and labels in _helpers.tpl and render them with include and the dot.
- Use Capabilities.APIVersions.Has for Routes and never hard code a UID for OpenShift.
- Always run helm lint, helm template and a server side dry run before a real install.
- Next up is **Helm releases**, which explains what Helm records each time it installs a chart and how revisions let you see and undo changes.
