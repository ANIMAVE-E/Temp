# values.yaml

*OpenShift › Helm*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-values-yaml

Kartik was an SRE at an edtech company in Noida that ran live evening classes. Between 7 PM and 9 PM, about 40,000 students joined at once, and the classroom API ran on an OpenShift production cluster through a Helm chart. Production used 8 replicas with a 1.5 GiB memory limit, all written in a file called `values-prod.yaml`.

One evening at 7:55 PM a developer pushed a small hotfix by hand: `helm upgrade classroom ./classroom-api --set image.tag=4.1.1`. No values file. Helm did exactly what it is designed to do. Because new values were passed, it did not reuse the old ones, so the release fell back to the chart defaults: 2 replicas and a 512 MiB limit. At 8 PM the pods were OOMKilled one after another. For 18 minutes classes froze, and about 9,000 students dropped out of their sessions. Kartik found the cause with one command, and then spent a week making sure values could never be lost like that again.

![Map of this topic. A black header node called values.yaml points to six parts. Default settings, one file with every knob. Values on upgrade, the reuse trap. Overrides, with -f files and --set. Schema checks, with values.schema.json. Which value wins, the precedence order. And interview questions, what they really ask.](../images/openshift-values-yaml/1796031312222-733167923.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What values.yaml Is

> 💡 **In one line**
> 
> values.yaml is the file of default settings inside a Helm chart; templates read it through .Values, and anyone installing the chart can override any part of it with their own values files or --set flags, without touching the templates.

Think of the templates as a form and values as what you write in the boxes. The form stays the same for dev, staging and production. Only the answers change: how many replicas, which image tag, which Route host, how much memory.

That split is the whole point of Helm. If you find yourself copying a template to change one number for production, the number belongs in values instead.

---

## 2. Writing and Reading Values

A good values.yaml is short, nested by topic and safe to install as it is in a dev project. This is the classroom chart's file:

```yaml
replicaCount: 2

image:
  repository: quay.io/example-edtech/classroom-api
  tag: ""
  pullPolicy: IfNotPresent

service:
  port: 8080

route:
  enabled: true
  host: ""

resources:
  requests:
    cpu: 250m
    memory: 256Mi
  limits:
    memory: 512Mi

env:
  LOG_LEVEL: info
  FEATURE_RECORDINGS: "false"

redis:
  enabled: false
```

*classroom-api/values.yaml. Defaults sized for dev. Production raises them in its own file.*

Templates read these with dot paths. The `default` function supplies a fallback, and `toYaml` copies a whole block:

```plaintext
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
        - name: classroom-api
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
          env:
            {{- range $name, $value := .Values.env }}
            - name: {{ $name }}
              value: {{ $value | quote }}
            {{- end }}
```

*Part of templates/deployment.yaml. Every number that differs between environments comes from .Values.*

- **Use camelCase keys:** such as `replicaCount`. Dashes in key names make template paths awkward.
- **Quote strings that look like other types:** `"false"`, `"4.1.0"` or `"0123"`, or YAML may turn them into a boolean or a number.
- **Keep secrets out:** real passwords do not belong in a values file in git. Reference an existing Secret by name instead.

To see a chart's defaults without opening it, run `helm show values ./classroom-api`. It prints the file exactly as written.

---

## 3. Overriding Values with -f and --set

Production does not edit the chart's values.yaml. It layers a small file on top that holds only the differences:

```yaml
replicaCount: 8

image:
  tag: "4.1.0"

route:
  host: classroom.example.in

resources:
  requests:
    cpu: 500m
    memory: 1Gi
  limits:
    memory: 1536Mi

env:
  LOG_LEVEL: warn
```

*values-prod.yaml. Maps are merged deeply, so `image.repository` and `env.FEATURE_RECORDINGS` still come from the defaults.*

```bash
helm upgrade --install classroom ./classroom-api \
  -n classes-prod \
  -f values-prod.yaml \
  --set image.tag=4.1.1
```

*`-f` (or `--values`) adds a file. `--set` sets one path on the command line and beats every file.*

You can check the merged result without a cluster:

```bash
helm template classroom ./classroom-api -f values-prod.yaml --set image.tag=4.1.1 | grep -E 'replicas|image:|memory'
```

```plaintext
  replicas: 8
          image: "quay.io/example-edtech/classroom-api:4.1.1"
              memory: 1536Mi
              memory: 1Gi
```

*Rendered on a laptop with Helm 3. Replicas and memory come from the prod file, the tag from --set.*

| Flag | Example | When to use it |
|---|---|---|
| -f, --values | -f values-prod.yaml | Everything that belongs in git; can repeat, later files win |
| --set | --set replicaCount=8 | One off values, usually from a pipeline variable |
| --set-string | --set-string build=0123 | Force a string when Helm would guess a number or boolean |
| --set-file | --set-file motd=banner.txt | Load a value from a file's contents |
| --set-json | --set-json 'tolerations=[]' | Set lists or objects in JSON form |

> **Note**
> 
> Lists are replaced, not merged. If the default `tolerations` list has two items and values-prod.yaml has one, the result has one.

---

## 4. Which Value Wins

Helm builds the final values in a fixed order. Each layer overrides the one before it.

![Value precedence from lowest to highest, top to bottom. The chart's own values.yaml with the lowest priority defaults. Then the parent chart's values, which apply only to subcharts. Then -f files such as values-prod.yaml, where later files win, highlighted in yellow. Then --set flags, the highest priority, highlighted in yellow. At the bottom, a black node: the final values, which are what templates see.](../images/openshift-values-yaml/1796031313049-496565534.png)

*Lower in the stack wins. --set beats files, and the last -f file beats earlier ones.*

#### Subcharts and global values

A parent chart sets values for a subchart under a key with the subchart's name, or its alias. The subchart only sees its own section, plus anything under `global`, which every chart in the tree can read as `.Values.global`.

```yaml
global:
  imageRegistry: image-registry.openshift-image-registry.svc:5000

redis:
  enabled: true
  architecture: standalone
```

*In the parent's values. `redis.*` reaches the Redis subchart; `global.imageRegistry`, here the OpenShift internal registry, reaches every chart.*

To delete a default key completely, set it to `null` in your override file. Helm then removes it from the merged values.

---

## 5. Values on Upgrade: The Reuse Trap

Every release stores the values that the user supplied. That is how Kartik found the problem in seconds:

```bash
helm get values classroom -n classes-prod
```

*Shows the user supplied values of the current release. Add `--revision 6` for an older one, or `--all` to include defaults.*

```plaintext
USER-SUPPLIED VALUES:
image:
  tag: 4.1.1
```

*Revision 7, after the hotfix. Nothing about replicas or memory.*

```plaintext
USER-SUPPLIED VALUES:
image:
  tag: 4.1.0
replicaCount: 8
resources:
  limits:
    memory: 1536Mi
  requests:
    cpu: 500m
    memory: 1Gi
route:
  host: classroom.example.in
```

*Revision 6, from helm get values classroom -n classes-prod --revision 6.*

The rule behind it: if you pass no values at all, `helm upgrade` reuses the last release's values. The moment you pass any `-f` or `--set`, only what you passed counts, on top of the chart defaults.

![How the hotfix went wrong, top to bottom. A black node: helm upgrade with only --set image.tag=4.1.1. New values were given, so the old ones are not reused. Chart defaults return, highlighted in yellow: 2 replicas and a 512Mi limit. A grey node: pods OOMKilled at the 8 PM class peak. A black node at the bottom: the fix, always pass the prod values file with -f.](../images/openshift-values-yaml/1796031313812-518945604.png)

*One flag on its own looked harmless. It quietly threw away every production setting.*

| Upgrade flag | What Helm uses | Watch out for |
|---|---|---|
| None, values passed | Chart defaults plus what you passed | Earlier user values are dropped |
| None, nothing passed | Last release's values | Easy to forget which values that was |
| --reuse-values | Last release's values plus your overrides | Can miss defaults added in a newer chart |
| --reset-then-reuse-values | New defaults, then last values, then overrides | Needs Helm 3.14 or later |
| --reset-values | Chart defaults plus what you passed | Same as the trap, but on purpose |

---

## 6. Checking Values with values.schema.json

A JSON Schema next to values.yaml makes Helm reject bad values before rendering, on `install`, `upgrade`, `lint` and `template`. The OpenShift web console also uses it to build the form view when someone installs the chart from the Helm catalog.

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["replicaCount", "image"],
  "properties": {
    "replicaCount": { "type": "integer", "minimum": 1 },
    "image": {
      "type": "object",
      "required": ["repository"],
      "properties": {
        "repository": { "type": "string" },
        "tag": { "type": "string" },
        "pullPolicy": { "type": "string", "enum": ["Always", "IfNotPresent", "Never"] }
      }
    }
  }
}
```

*classroom-api/values.schema.json*

When someone wrote `replicaCount: "8"` with quotes in a values file, the schema caught it. With Helm 3.17 the error looks like this; newer Helm versions word it a little differently:

```plaintext
Error: values don't meet the specifications of the schema(s) in the following chart(s):
classroom-api:
- replicaCount: Invalid type. Expected: integer, given: string
```

---

## 7. Kartik's Fix, Done Properly

The outage was not a Helm bug. It was a process gap. Kartik closed it in five steps:

1. **Restore first:** `helm rollback classroom 6 -n classes-prod` brought back 8 replicas and the right limits in about two minutes.
2. **One command shape:** every upgrade, manual or CI, is `helm upgrade --install classroom ./classroom-api -n classes-prod -f values-prod.yaml` plus at most `--set image.tag`.
3. **Values in git:** values-dev.yaml, values-staging.yaml and values-prod.yaml live next to the chart and change only through pull requests.
4. **Schema on:** values.schema.json requires `replicaCount` as an integer of at least 1, and CI runs `helm lint -f values-prod.yaml`.
5. **Remove hand upgrades:** developers lost the right to run helm against `classes-prod`; only the pipeline service account can.

> 💡 **What changed**
> 
> A month later another hotfix went out at 7:50 PM. This time it was a one line change to the image tag in a pull request, the pipeline passed values-prod.yaml as always, and all 8 replicas rolled over without a single dropped class.

---

## 8. Common Myths

**✅ Pros**

- Reality: passing any value on upgrade drops earlier user values unless you ask to reuse them.
- Reality: maps merge deeply, but lists are replaced as a whole.
- Reality: environment differences belong in small override files, not copied templates.
- Reality: values files in git are plain text, so real secrets stay out of them.

**❌ Cons**

- Myth: helm upgrade always remembers the values from last time.
- Myth: an override file merges every list item with the defaults.
- Myth: production needs its own copy of the chart.
- Myth: a values file is a safe place for database passwords.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Upgrading with only --set | Release falls back to chart defaults | Always pass the environment's -f file too |
| Copying the full values.yaml per environment | Defaults drift and nobody knows which file is right | Keep override files with only the differences |
| Unquoted values like 0123 or no | YAML turns them into a number or a boolean | Quote them or use --set-string |
| Expecting lists to merge | Default list items silently disappear | Repeat the full list in the override |
| No values.schema.json | Typos and wrong types reach the cluster | Add a schema and lint with each values file |

---

## 10. Interview Questions on This Topic

Values questions are where interviewers find out whether you have actually run upgrades in production.

| Question | What a strong answer includes |
|---|---|
| What is values.yaml for? | Defaults read by templates through .Values, overridable per install |
| What is the precedence order? | Chart values, parent values, -f files in order, then --set |
| How do you see a release's values? | helm get values, with --revision and --all |
| --reuse-values versus --reset-then-reuse-values? | Reuse can miss new chart defaults; reset then reuse applies them first |
| How do you validate values? | values.schema.json, checked on install, upgrade, lint and template |

#### A weak answer and a strong one

> values.yaml has the variables for the chart, and you can change them with --set.

> values.yaml holds a chart's defaults, and templates read them through .Values. I keep one small override file per environment in git and apply it with -f; --set beats files and the last file wins. On upgrade, passing any values drops the previous user values, so our pipeline always passes the environment file. I learnt that after a hotfix with only --set reset production to 2 replicas. A values.schema.json now rejects bad types before anything is rendered.

The strong answer covers precedence, the upgrade behaviour that causes real outages and a concrete safeguard.

---

## 11. Try This Today

About 30 minutes on the free Developer Sandbox for Red Hat OpenShift, or on any local cluster.

- **Create:** run `helm create demo-api` and read `helm show values ./demo-api`.
- **Override:** write a `values-prod.yaml` with `replicaCount: 3`, install with `-f`, and confirm with `helm get values`.
- **Spring the trap:** run `helm upgrade demo ./demo-api --set image.tag=1.27` with no file, then check `oc get deploy` and `helm get values` again.
- **Recover:** use `helm history demo` and `helm rollback demo 1`.
- **Add a schema:** write a values.schema.json that needs an integer `replicaCount` and test it with `--set-string replicaCount=3`.

---

## 12. Key Takeaways

- values.yaml holds a chart's defaults; templates read them through .Values.
- Override with small -f files per environment; --set beats files and later files beat earlier ones.
- Maps merge deeply, lists are replaced, and null removes a default key.
- Passing any values on upgrade drops earlier user values unless you reuse them on purpose.
- values.schema.json rejects bad values early and powers the OpenShift console's form view.
- Next up is **Templates**, which shows how Helm's template language turns these values into real Deployments, Services and Routes.
