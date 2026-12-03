# Parameterization

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-parameterization

Yuvan was a DevOps engineer at an edtech company in Noida that ran online exams and results for coaching institutes. Their results API ran on OpenShift in four projects: dev, qa, staging and prod. Each project had its own folder of YAML, and each folder was a full copy, about 1,100 lines in total. A change to a health check meant editing four files and hoping nobody missed one.

On the morning results were published for a state level mock test, about 2.3 lakh students logged in within ten minutes. The new release had been prepared by copying the staging folder to prod and changing the image tag. Nobody noticed that the copy still pointed `DB_HOST` at the staging database. For 25 minutes students saw last week's practice scores. The fix took one line; finding it took most of those 25 minutes, because four almost identical folders all looked right.

The real problem was not one wrong line. It was having four copies of the truth. This lesson is about parameterization, the habit that removes those copies.

![Map of this topic. A black header node, Parameterization, points to six parts. What it means, one source with many values. What to vary, and what to keep fixed. Template parameters, with oc process and param files. Helm and Kustomize, with values and patches. Picking an approach, by who consumes it. And interview questions, what they really ask.](../images/openshift-parameterization/1796030677193-933845498.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Parameterization Means

> 💡 **In one line**
> 
> Parameterization means writing an app's manifests once, marking the few values that differ between environments, and supplying those values separately for each environment, so dev, staging and prod are built from the same source.

The manifest becomes a shape, and each environment fills in its own numbers and names. On OpenShift you have three common ways to do this: **OpenShift Template parameters**, **Helm values** and **Kustomize overlays**. They look different, but they answer the same question: *which values change, and where do they live?*

Done well, a prod release differs from staging only in a short file of values that anyone can read in a minute. Yuvan's wrong `DB_HOST` would have stood out on a ten line file in a way it never could inside 1,100 lines.

---

## 2. What to Vary and What to Keep Fixed

Beginners often turn everything into a parameter. That makes manifests hard to read and lets environments drift apart. Vary only what truly differs.

| Usually a parameter | Usually fixed in the manifest | Never a plain parameter |
|---|---|---|
| Image tag or digest | Container port and probe paths | Database passwords |
| Replica count | Labels and selectors | API tokens and private keys |
| Database host, external URLs | Security context | TLS private keys |
| CPU and memory requests | Volume mount paths | Cloud access keys |
| Log level, feature flags | Service and Route structure | Anything you would not paste in Slack |

The last column still varies per environment, but it should come from Secrets created separately or synced from a vault, never from a values file in Git.

---

## 3. OpenShift Template Parameters

An OpenShift Template is an object of kind `Template` that holds a list of objects and a list of parameters. Here is the one Yuvan wrote for the results API.

```yaml
apiVersion: template.openshift.io/v1
kind: Template
metadata:
  name: results-api
  annotations:
    description: Exam results API with a Deployment and a Service
labels:
  app.kubernetes.io/part-of: results
parameters:
  - name: APP_NAME
    description: Name used for every object
    value: results-api
    required: true
  - name: IMAGE_TAG
    description: Image tag to deploy
    required: true
  - name: REPLICAS
    description: Number of pods
    value: "2"
  - name: DB_HOST
    description: PostgreSQL host for this environment
    required: true
  - name: LOG_LEVEL
    description: Log level for the app
    value: info
  - name: GRADER_TOKEN
    description: Token for the internal grading service
    generate: expression
    from: "[a-zA-Z0-9]{24}"
objects:
  - apiVersion: v1
    kind: Secret
    metadata:
      name: ${APP_NAME}-grader
    stringData:
      GRADER_TOKEN: ${GRADER_TOKEN}
  - apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: ${APP_NAME}
    spec:
      replicas: ${{REPLICAS}}
      selector:
        matchLabels:
          app.kubernetes.io/name: ${APP_NAME}
      template:
        metadata:
          labels:
            app.kubernetes.io/name: ${APP_NAME}
        spec:
          containers:
            - name: ${APP_NAME}
              image: quay.io/edu-results/results-api:${IMAGE_TAG}
              ports:
                - containerPort: 8080
                  name: http
              env:
                - name: DB_HOST
                  value: ${DB_HOST}
                - name: LOG_LEVEL
                  value: ${LOG_LEVEL}
              envFrom:
                - secretRef:
                    name: ${APP_NAME}-grader
  - apiVersion: v1
    kind: Service
    metadata:
      name: ${APP_NAME}
    spec:
      selector:
        app.kubernetes.io/name: ${APP_NAME}
      ports:
        - name: http
          port: 8080
          targetPort: http
```

*results-template.yaml. Six parameters, three objects.*

- **value:** a default used when nobody passes the parameter. `LOG_LEVEL` defaults to info.
- **required: true:** processing fails if the final value is empty. `IMAGE_TAG` and `DB_HOST` have no default, so every environment must state them.
- **generate: expression:** creates a random value from the `from` pattern, here 24 letters and digits.
- **${NAME}:** substitutes the value as a string, anywhere inside a field.
- **${{NAME}}:** substitutes a non string value. `replicas` must be an integer, so it uses the double brace form; with single braces the Deployment would get the string "6" and be rejected.
- **labels:** at the top level are added to every object the template creates.

---

## 4. Processing a Template

`oc process` turns the template and its values into a plain list of objects. Nothing is created until you pipe that list to `oc apply`.

![Flow in two rows. First row: the Template, objects with placeholders. Then prod.env, the values for one environment. Then oc process, highlighted, which checks required parameters and fills in values. Second row: a plain object list with no placeholders left. Then oc apply into the results-prod project, shown as the black outcome node.](../images/openshift-parameterization/1796030678935-753957685.png)

*The template never changes per environment. Only the small values file does.*

#### See the parameters first

```bash
oc process --parameters -f results-template.yaml
```

*Lists every parameter, its description, any generator and its default.*

```plaintext
NAME           DESCRIPTION                              GENERATOR    VALUE
APP_NAME       Name used for every object                            results-api
IMAGE_TAG      Image tag to deploy
REPLICAS       Number of pods                                        2
DB_HOST        PostgreSQL host for this environment
LOG_LEVEL      Log level for the app                                 info
GRADER_TOKEN   Token for the internal grading service   expression   [a-zA-Z0-9]{24}
```

*Output from oc 4.18 on a laptop. For a generated parameter the VALUE column shows the pattern.*

#### Supply one environment's values

```plaintext
IMAGE_TAG=3.4.0
REPLICAS=6
DB_HOST=pg-prod.results.internal
LOG_LEVEL=warn
```

*prod.env. One KEY=value per line. This is the entire difference between staging and prod.*

```bash
oc process -f results-template.yaml --param-file=prod.env --local -o yaml > /tmp/results-prod.yaml
oc process -f results-template.yaml --param-file=prod.env | oc apply -n results-prod -f -
```

*The first line renders offline with --local so you can review the result. The second renders and applies in one step.*

```plaintext
secret/results-api-grader created
deployment.apps/results-api created
service/results-api created
```

*From an OpenShift 4.18 cluster on the first apply.*

If someone forgets `DB_HOST`, processing stops before anything reaches the cluster. The wording differs a little between oc versions, but it names the missing parameter:

```plaintext
error: unable to process template
  parameter DB_HOST is required and must be specified
```

> **Note**
> 
> A generated value is generated again on every `oc process` run. Pipe the template to `oc apply` twice and the grader token changes twice. Generate secrets once, or keep them out of templates entirely.

---

## 5. Helm Values and Kustomize Patches

#### Helm: values files

In a Helm chart, templates read from `.Values`, and each environment passes its own values file. Values merge in order: the chart's `values.yaml`, then each `-f` file, then `--set`.

```yaml
replicaCount: 2
image:
  repository: quay.io/edu-results/results-api
  tag: ""
db:
  host: pg-dev.results.internal
logLevel: debug
```

*values.yaml, the chart's defaults.*

```yaml
replicaCount: 6
db:
  host: pg-prod.results.internal
logLevel: warn
```

*values-prod.yaml, only what differs in prod.*

```yaml
spec:
  replicas: {{ .Values.replicaCount }}
  template:
    spec:
      containers:
        - name: results-api
          image: "{{ .Values.image.repository }}:{{ required "image.tag is required" .Values.image.tag }}"
          env:
            - name: DB_HOST
              value: {{ .Values.db.host | quote }}
```

*Part of templates/deployment.yaml. The required function fails the render when the tag is empty.*

```bash
helm template results ./results-chart -f values-prod.yaml --set image.tag=3.4.0
```

*Renders locally for review. The same flags work with helm upgrade --install.*

#### Kustomize: patches instead of placeholders

Kustomize has no placeholders at all. The base is plain, valid YAML, and the overlay patches specific fields.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: results-prod
resources:
  - ../../base
images:
  - name: quay.io/edu-results/results-api
    newTag: 3.4.0
replicas:
  - name: results-api
    count: 6
configMapGenerator:
  - name: results-api-config
    behavior: merge
    literals:
      - DB_HOST=pg-prod.results.internal
      - LOG_LEVEL=warn
```

*overlays/prod/kustomization.yaml. Image tag, replicas and config values, each in its own transformer.*

Render it with `oc kustomize overlays/prod`. The generated ConfigMap gets a hash suffix such as `results-api-config-g54f26k47m`, and the Deployment reference is updated to match, so a config change rolls the pods automatically. A CI job bumps the tag with `kustomize edit set image quay.io/edu-results/results-api:3.4.1`.

---

## 6. Choosing the Right Approach

|  | OpenShift Template | Helm | Kustomize |
|---|---|---|---|
| How values are marked | ${PARAM} placeholders | Go template expressions | No placeholders; patches |
| Where values live | Param file or -p flags | values files and --set | Overlay kustomization.yaml |
| Required values | required: true | required function, values.schema.json | Base must already be valid |
| Logic like if and loops | None | Yes | None |
| Built into oc | Yes, oc process | No, separate helm CLI | Yes, oc apply -k |
| Works outside OpenShift | No | Yes | Yes |
| Best for | Self service in the console catalogue | Apps shared with other teams | Your own apps under GitOps |

![Decision flow. A black header asks who installs this app. A yellow decision asks: is it your own team, deploying through GitOps? If yes, use Kustomize, plain YAML plus overlays. If no, a second yellow decision asks: is it shared with other teams or customers? If yes, use a Helm chart with a values file, versioned. If no, and it is a self service console form, use an OpenShift Template with parameters in a form.](../images/openshift-parameterization/1796030680202-856853241.png)

*Pick the tool by who will fill in the values, not by habit.*

Many teams combine them. Argo CD in OpenShift GitOps can render Helm charts and Kustomize overlays directly, so the Git repo holds only values files and overlays.

---

## 7. Yuvan's Release, Replayed Properly

Yuvan replaced the four folders with one template and four short param files, then wired it into the pipeline. The next results day went like this.

1. **One source:** `results-template.yaml` plus `dev.env`, `qa.env`, `staging.env` and `prod.env`, each under 10 lines.
2. **Pull request:** the release changed one line in `prod.env`, `IMAGE_TAG=3.4.0`, and the reviewer saw `DB_HOST=pg-prod.results.internal` right next to it.
3. **Render and check:** the pipeline ran `oc process --local` with `prod.env` and validated the output with kubeconform.
4. **Dry run:** `oc apply --dry-run=server` against `results-prod` passed.
5. **Apply and watch:** the pipeline applied and waited on `oc rollout status deployment/results-api`.
6. **Prove it:** `oc set env deployment/results-api --list -n results-prod` showed the prod database host before traffic peaked.

About 2.4 lakh students checked results that day without a single wrong score. The YAML in the repo shrank from about 1,100 lines to about 120.

> 💡 **What changed**
> 
> The app and the cluster were the same. What changed was that the differences between environments were moved out of copied files into a few named values. A mistake now sits on a short line where a reviewer can see it, instead of hiding in hundreds of identical lines.

---

## 8. Common Myths

**✅ Pros**

- Reality: parameterize only what differs; keep ports, labels and probes fixed.
- Reality: Kustomize parameterizes through patches without any placeholders.
- Reality: Templates are still supported and useful for console self service.
- Reality: secrets belong in Secrets from a vault, not in values files.

**❌ Cons**

- Myth: the more parameters a manifest has, the more reusable it is.
- Myth: you need placeholders to have different values per environment.
- Myth: OpenShift Templates were removed when Helm arrived.
- Myth: a values file is a fine place for the prod database password.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying whole folders per environment | Copies drift and a stale value reaches prod | One template or base, small per environment values |
| Using ${REPLICAS} for a number | replicas becomes a string and the object is rejected | Use ${{REPLICAS}} for non string values |
| Default values for prod only settings | A forgotten value silently falls back to dev | Mark them required with no default |
| Generated secrets in a re-applied template | The token rotates on every run and clients break | Create the Secret once or sync it from a vault |
| Turning every field into a parameter | Nobody can read the template and envs drift | Vary only what truly differs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is parameterization in OpenShift? | One source of manifests, values per environment, via Templates, Helm or Kustomize |
| Difference between ${X} and ${{X}}? | String substitution versus non string values such as integers and booleans |
| How do you make a value mandatory? | required: true in a Template, required or a values schema in Helm |
| Helm or Kustomize for your own app? | Kustomize for plain YAML under GitOps; Helm when others install it |
| Where do secrets go? | Secrets from a vault or Sealed Secrets, never plain values files |

#### A weak answer and a strong one

> We keep separate YAML for each environment and change the values when needed.

> We keep one template with parameters like IMAGE_TAG, REPLICAS and DB_HOST, and each environment has a short param file. Values that must never default, like the database host, are required, and replicas use the double brace form so they stay integers. Secrets come from a vault, not the param files. After a staging database host leaked into prod once, moving to this setup cut our YAML from about 1,100 lines to 120 and made every prod change a one line review.

The strong answer names real fields, shows awareness of the classic mistakes and ties it to a measured result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or just your laptop with the oc client.

- **Write:** a Template with a Deployment and Service and three parameters: `APP_NAME`, `IMAGE_TAG` (required) and `REPLICAS` using `${{REPLICAS}}`.
- **Inspect:** it with `oc process --parameters -f template.yaml`.
- **Render:** with `oc process -f template.yaml --local -p IMAGE_TAG=1.0 -o yaml`, then leave out IMAGE_TAG and read the error.
- **Compare:** by changing `${{REPLICAS}}` to `${REPLICAS}` and checking the type of replicas in the rendered output.
- **Repeat:** the same app as a Kustomize base and overlay, and render it with `oc kustomize`.

---

## 12. Key Takeaways

- Parameterization means one source of manifests and a small set of values per environment.
- Vary image tags, replicas, hosts and sizes; keep ports, labels and probes fixed; keep secrets out of values.
- OpenShift Templates use ${PARAM} for strings, ${{PARAM}} for non strings, and required: true for mandatory values.
- Helm uses values files and the required function; Kustomize uses patches with no placeholders.
- Choose by who fills in the values: Kustomize for your own GitOps apps, Helm for shared charts, Templates for console self service.
- Next up is **Cluster Operators**, which moves from your apps to the platform itself and shows how the operators that run OpenShift are checked and managed.
