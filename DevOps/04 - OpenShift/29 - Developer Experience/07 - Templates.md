# Templates

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-templates

Aarav was a backend developer at a logistics startup in Hyderabad that tracked about 40,000 shipments a day. The QA team had six testers, and each one wanted a private copy of the tracking API with its own database, so one tester's test data never broke another tester's run. The cluster was OpenShift, and Aarav was the person everyone asked to create these copies.

Each copy meant six objects: a Secret, a database Deployment and Service, the API Deployment and Service, and a Route. Aarav created them by editing YAML files and running `oc apply` one by one. It took about 40 minutes per tester. Twice in one sprint a copied Secret still had the old database password, the API pods went into `CrashLoopBackOff`, and a tester lost half a day. When the QA lead asked for three more testers next quarter, Aarav knew the copying had to stop. The fix was already built into OpenShift: **Templates**.

![Map of this topic. A black header node, OpenShift Templates, points to a dashed box with six parts in two rows of three. Top row: what a Template is, many objects in one file, in yellow; parameters, plain, typed and generated; and writing one, Aarav's QA environment. Bottom row: oc process, render then create, in yellow; in the catalog, the openshift project and the console; and interview questions, what they really ask, in grey.](../images/openshift-templates/1796030812490-487783588.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an OpenShift Template Is

> 💡 **In one line**
> 
> An OpenShift Template is an API object of kind Template that holds a list of other objects plus named parameters, so one command can fill in the parameters and create the whole set of objects together.

Templates live in the `template.openshift.io/v1` API group and are stored in a project like any other object. You can also keep them as files in Git and never upload them. Either way, the idea is the same: write the YAML for an application once, mark the parts that change with placeholders such as `${NAME}`, and let OpenShift fill them in.

Templates are an OpenShift feature, not part of upstream Kubernetes. Many Red Hat sample applications and databases still ship as templates in the `openshift` project, which is why they appear in the Developer Catalog.

---

## 2. The Anatomy of a Template

Every template has the same few top level fields. Once you know them, any template you open will make sense.

![Parts of a Template from top to bottom. A dashed box holds two parts side by side: metadata, the name and catalog annotations, in white, and parameters such as NAME, REPLICAS and passwords, in yellow. A second dashed box below holds objects, such as the Secret, Deployment and Route, in yellow, and labels and message, added to every object and shown after creation, in white. Both boxes lead to one Template object in black, API group template.openshift.io/v1.](../images/openshift-templates/1796030814051-355515481.png)

*Four sections, one object. Parameters and objects do the real work.*

- **metadata:** the template name plus annotations such as `openshift.io/display-name`, `description`, `iconClass` and `tags`. The console reads these to show a card in the catalog.
- **parameters:** the values a user can set or OpenShift can generate. Each one has a `name` and may have a default `value`, a `displayName`, a `description` and a `required` flag.
- **objects:** the list of resources to create. Any object the API accepts can go here: Secrets, Deployments, Services, Routes, PersistentVolumeClaims, BuildConfigs.
- **labels:** labels added to every object the template creates, which makes it easy to find or delete them later.
- **message:** text shown after the template is processed, useful for telling the user where to find a URL or a generated password.

---

## 3. Parameters: Plain, Typed and Generated

Parameters are what turn a fixed YAML file into something reusable. There are three things to know.

| Feature | How you write it | What it does |
|---|---|---|
| String substitution | ${NAME} | Replaced by the value as a string, inside any field or part of a field |
| Typed substitution | ${{REPLICAS}} | Replaced by the raw value, so 2 stays a number and true stays a boolean |
| Default value | value: "1" | Used when the user does not pass the parameter |
| Required | required: true | Processing fails if no value is given |
| Generated | generate: expression, from: "[a-zA-Z0-9]{20}" | OpenShift creates a random value matching the pattern |

The typed form matters more than it looks. A Deployment's `replicas` field must be an integer. If you write `replicas: ${REPLICAS}`, the processed output holds the string `"2"` and the API rejects it. Write `replicas: ${{REPLICAS}}` and the output holds the number 2.

Generated parameters solve the exact problem that bit Aarav. Instead of copying a password from an old file, the template creates a fresh random one for every environment. The pattern is a character class such as `[a-zA-Z0-9]` or `[\w]`, followed by a length in braces.

---

## 4. Writing Aarav's QA Environment Template

Aarav split the template into two parts in the file for readability. The first part names the template and lists the parameters.

```yaml
apiVersion: template.openshift.io/v1
kind: Template
metadata:
  name: track-qa
  annotations:
    openshift.io/display-name: Track API QA environment
    description: Track API with its own PostgreSQL database and Route, for one QA tester.
    iconClass: icon-nodejs
    tags: shiplane,qa,nodejs,postgresql
    openshift.io/provider-display-name: Shiplane Platform Team
message: |-
  Environment ${NAME} is being created.
  Database user: track, password stored in Secret ${NAME}-secrets.
  Run oc get route ${NAME} to see the URL.
labels:
  app.kubernetes.io/part-of: track
  template: track-qa
parameters:
  - name: NAME
    displayName: Environment name
    description: Unique name for this QA environment
    required: true
  - name: APP_IMAGE
    displayName: API image
    description: Full image reference for the API
    value: quay.io/shiplane/track-api:2.3.0
  - name: REPLICAS
    displayName: API pods
    description: Number of API pods
    value: "1"
  - name: DB_PASSWORD
    displayName: Database password
    description: Password for the database user
    generate: expression
    from: "[a-zA-Z0-9]{20}"
  - name: JWT_SECRET
    displayName: JWT signing key
    description: Signing key for login tokens
    generate: expression
    from: "[a-zA-Z0-9]{32}"
```

*track-qa.yaml, part 1: metadata, message, labels and parameters. Parameter values are always written as strings, even numbers.*

The second part lists the six objects. Each one uses `${NAME}` in its name, so two testers can never collide, and each carries an `app.kubernetes.io/instance` label for easy cleanup.

```yaml
objects:
  - apiVersion: v1
    kind: Secret
    metadata:
      name: ${NAME}-secrets
      labels:
        app.kubernetes.io/instance: ${NAME}
    stringData:
      DB_PASSWORD: ${DB_PASSWORD}
      JWT_SECRET: ${JWT_SECRET}
  - apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: ${NAME}-db
      labels:
        app.kubernetes.io/instance: ${NAME}
    spec:
      replicas: 1
      selector:
        matchLabels:
          app: ${NAME}-db
      template:
        metadata:
          labels:
            app: ${NAME}-db
        spec:
          containers:
            - name: postgresql
              image: registry.redhat.io/rhel9/postgresql-16
              ports:
                - containerPort: 5432
              env:
                - name: POSTGRESQL_USER
                  value: track
                - name: POSTGRESQL_DATABASE
                  value: track
                - name: POSTGRESQL_PASSWORD
                  valueFrom:
                    secretKeyRef:
                      name: ${NAME}-secrets
                      key: DB_PASSWORD
              volumeMounts:
                - name: data
                  mountPath: /var/lib/pgsql/data
          volumes:
            - name: data
              emptyDir: {}
  - apiVersion: v1
    kind: Service
    metadata:
      name: ${NAME}-db
      labels:
        app.kubernetes.io/instance: ${NAME}
    spec:
      selector:
        app: ${NAME}-db
      ports:
        - port: 5432
          targetPort: 5432
  - apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: ${NAME}
      labels:
        app.kubernetes.io/instance: ${NAME}
    spec:
      replicas: ${{REPLICAS}}
      selector:
        matchLabels:
          app: ${NAME}
      template:
        metadata:
          labels:
            app: ${NAME}
        spec:
          containers:
            - name: api
              image: ${APP_IMAGE}
              ports:
                - containerPort: 8080
              env:
                - name: DB_HOST
                  value: ${NAME}-db
                - name: DB_USER
                  value: track
                - name: DB_PASSWORD
                  valueFrom:
                    secretKeyRef:
                      name: ${NAME}-secrets
                      key: DB_PASSWORD
                - name: JWT_SECRET
                  valueFrom:
                    secretKeyRef:
                      name: ${NAME}-secrets
                      key: JWT_SECRET
  - apiVersion: v1
    kind: Service
    metadata:
      name: ${NAME}
      labels:
        app.kubernetes.io/instance: ${NAME}
    spec:
      selector:
        app: ${NAME}
      ports:
        - port: 8080
          targetPort: 8080
  - apiVersion: route.openshift.io/v1
    kind: Route
    metadata:
      name: ${NAME}
      labels:
        app.kubernetes.io/instance: ${NAME}
    spec:
      to:
        kind: Service
        name: ${NAME}
      port:
        targetPort: 8080
      tls:
        termination: edge
        insecureEdgeTerminationPolicy: Redirect
```

*track-qa.yaml, part 2: the objects. The Route has no host, so OpenShift generates one from the Route name and project.*

A few choices are worth noticing. Both Deployments read the password from the same Secret, so the API and the database can never disagree. The database uses an `emptyDir` volume because QA data is disposable; a real database would use a PersistentVolumeClaim. And the template uses `Deployment`, not `DeploymentConfig`, which has been deprecated since OpenShift 4.14 even though many older templates still use it.

---

## 5. Processing a Template With oc process

Processing is the step that turns a template into real objects. `oc process` reads the template, applies your parameter values, generates the random ones and prints a plain `List` of objects. It does not create anything by itself, so you pipe the output into `oc apply`.

![Processing flow in two rows. First row, left to right: the template plus values, such as -p NAME=track-qa-riya, goes into oc process in yellow, which fills in and generates values, and produces a plain List of six ready objects. Second row: oc apply -f - sends them to the API, which results in a running environment in black with pods, a Service and a Route.](../images/openshift-templates/1796030815660-156654007.png)

*oc process only renders. oc apply is the step that creates.*

#### See which parameters a template takes

```bash
oc process -f track-qa.yaml --parameters
```

*Lists every parameter with its description, generator and default value.*

```plaintext
NAME          DESCRIPTION                          GENERATOR           VALUE
NAME          Unique name for this QA environment                      
APP_IMAGE     Full image reference for the API                         quay.io/shiplane/track-api:2.3.0
REPLICAS      Number of API pods                                       1
DB_PASSWORD   Password for the database user       expression          [a-zA-Z0-9]{20}
JWT_SECRET    Signing key for login tokens         expression          [a-zA-Z0-9]{32}
```

#### Preview without creating anything

```bash
oc process -f track-qa.yaml -p NAME=track-qa-riya --local -o yaml | head -14
```

*`--local` processes the file on your machine without contacting the cluster. `-o yaml` prints YAML instead of the default JSON.*

```plaintext
apiVersion: v1
items:
- apiVersion: v1
  kind: Secret
  metadata:
    labels:
      app.kubernetes.io/instance: track-qa-riya
      app.kubernetes.io/part-of: track
      template: track-qa
    name: track-qa-riya-secrets
  stringData:
    DB_PASSWORD: q7Hc2LmX9pTa4RwZ1kVs
    JWT_SECRET: Rk3vN8wQz1Lp6Ty0Bh5Jc9Xa2Mf7Ue4D
kind: List
```

Notice that the template's own labels were merged into every object, and the two secrets were generated. Run the same command again and you get different random values, which is exactly the point.

#### Create the environment

```bash
oc process -f track-qa.yaml -p NAME=track-qa-riya -p REPLICAS=2 | oc apply -f -
```

*The dash after `-f` tells `oc apply` to read the objects from the pipe.*

```plaintext
secret/track-qa-riya-secrets created
deployment.apps/track-qa-riya-db created
service/track-qa-riya-db created
deployment.apps/track-qa-riya created
service/track-qa-riya created
route.route.openshift.io/track-qa-riya created
```

With many parameters, put them in a file of `KEY=value` lines and pass `--param-file=qa-riya.env`. The older `oc new-app -f track-qa.yaml -p NAME=track-qa-riya` also processes and creates in one step, and prints the template's message at the end.

> **Note**
> 
> Generated values are fixed at processing time. If you process the template again for an environment that already exists and apply it, the Secret gets new passwords while the database keeps the old one. Process each environment once, and change existing ones with `oc set env` or by editing objects.

---

## 6. Templates in the Project and in the Catalog

A template file in Git is enough for one person. To let the whole QA team use it without the file, upload it into a project.

```bash
oc create -f track-qa.yaml -n shiplane-qa
oc process track-qa -n shiplane-qa -p NAME=track-qa-meera | oc apply -n shiplane-qa -f -
```

*Store the template as an object in the shiplane-qa project, then process it by name.*

Templates stored in the shared `openshift` project are visible to every user, and the console shows them in the Developer Catalog under the Templates type, using the display name, icon and tags from the annotations. Only cluster administrators should write to that project. Red Hat's sample templates arrive there through the Cluster Samples Operator.

```bash
oc get templates -n openshift -o custom-columns=NAME:.metadata.name,DISPLAY:.metadata.annotations.openshift\.io/display-name
```

*List shared templates with their catalog names.*

```plaintext
NAME                    DISPLAY
httpd-example           Apache HTTP Server
mariadb-persistent      MariaDB
mysql-persistent        MySQL
nginx-example           Nginx HTTP server and a reverse proxy
postgresql-persistent   PostgreSQL
redis-persistent        Redis
```

That output is trimmed from an OpenShift 4.x cluster with the Samples Operator enabled; the exact list depends on your version and on whether the operator is set to Managed or Removed. When someone fills in the form in the console and clicks Create, OpenShift stores the chosen values in a Secret and creates a `TemplateInstance` object, and a controller processes the template from there.

---

## 7. Templates Compared With Helm and Kustomize

|  | OpenShift Template | Helm chart | Kustomize |
|---|---|---|---|
| Where it works | OpenShift only | Any Kubernetes, including OpenShift | Any Kubernetes, built into oc and kubectl |
| How values are set | Named parameters with -p | values.yaml, -f files and --set | Overlays and patches, no parameters |
| Logic | None, only substitution | Conditions, loops and functions | None, only patching |
| Random secrets | Built in with generate | Possible with functions, but regenerates on upgrade unless handled | Not built in |
| Upgrade and rollback | No, objects are on their own after creation | Yes, releases with history | Through Git and reapply |
| Best fit | Simple, repeatable sets of objects on OpenShift | Shareable apps with versions and upgrades | One base with small per environment changes |

Templates are deliberately simple: once processed, the objects stand alone with no release history. For an app that changes every week across many clusters, Helm is usually the better fit. For short lived, self contained environments like Aarav's, a template is hard to beat.

---

## 8. Aarav's QA Setup, Done Properly

Here is how Aarav now creates and removes a tester's environment.

1. **Store once:** `oc create -f track-qa.yaml -n shiplane-qa` puts the template in the QA project.
2. **Check the inputs:** `oc process track-qa -n shiplane-qa --parameters` shows what can be set.
3. **Create:** `oc process track-qa -n shiplane-qa -p NAME=track-qa-riya | oc apply -n shiplane-qa -f -`.
4. **Wait for it:** `oc rollout status deployment/track-qa-riya -n shiplane-qa` returns when the API pods are ready.
5. **Share the URL:** `oc get route track-qa-riya -n shiplane-qa -o jsonpath='{.spec.host}'`.
6. **Clean up at sprint end:** `oc delete deployment,service,route,secret -l app.kubernetes.io/instance=track-qa-riya -n shiplane-qa`.

```bash
oc get pods -n shiplane-qa
```

*Two minutes after the create command, Riya's environment is up. The output is from the QA project; pod name suffixes will differ.*

```plaintext
NAME                                READY   STATUS    RESTARTS   AGE
track-qa-riya-6d9c7b5f8d-4kqzp      1/1     Running   0          2m11s
track-qa-riya-6d9c7b5f8d-t8wnx      1/1     Running   0          2m11s
track-qa-riya-db-7f5b8c9d6-hx2lm    1/1     Running   0          2m12s
```

> 💡 **What changed for Aarav**
> 
> A tester's environment now takes under two minutes instead of 40, with fresh passwords every time and no copied Secrets. When the three new testers joined, Aarav ran the same command three times and went back to backend work.

---

## 9. Myths and Beginner Mistakes

#### Myth vs Reality

**✅ Pros**

- Reality: templates are a supported OpenShift API and still power many catalog items.
- Reality: oc process only renders, so you can always see the YAML before anything is created.
- Reality: templates can create any object, including Deployments, Routes and PVCs.
- Reality: one template can serve many teams once it is stored in a shared project.

**❌ Cons**

- Myth: templates are an old feature that OpenShift 4 removed.
- Myth: processing a template changes the cluster straight away.
- Myth: templates only work with DeploymentConfigs.
- Myth: every team needs its own copy of the template file.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using ${REPLICAS} for a number | The API rejects the string "2" in an integer field | Use ${{REPLICAS}} for numbers and booleans |
| Hard coding passwords in objects | Every environment shares one secret | Use generate: expression parameters |
| Reprocessing an existing environment | New generated passwords no longer match the database | Process once, then change objects directly |
| Forgetting required: true on NAME | Objects get names like -secrets and collide | Mark naming parameters as required |
| Expecting oc delete all to clean up | Secrets and some other kinds are left behind | Delete by label and list the kinds you created |

---

## 10. Interview Questions on This Topic

Templates come up in OpenShift interviews, often as a comparison with Helm.

| Question | What a strong answer includes |
|---|---|
| What is an OpenShift Template? | A Template object with parameters and a list of objects, processed into real resources |
| What does oc process do? | Renders the template with values and prints a List, without creating anything |
| ${PARAM} versus ${{PARAM}}? | String substitution versus raw value for numbers and booleans |
| How do you avoid fixed passwords? | Parameters with generate: expression and a from pattern |
| Template or Helm? | No release history in templates; Helm for upgrades, rollbacks and portability |

#### A weak answer and a strong one

> A template is a YAML file that you can reuse to create apps in OpenShift.

> An OpenShift Template is a template.openshift.io object that holds parameters and a list of objects. oc process fills the parameters, generates things like random passwords, and outputs a List that I pipe to oc apply. I use ${{ }} for numbers. I built one for per tester QA environments that cut setup from 40 minutes to two, but for apps that need upgrades and rollbacks I would pick Helm because templates keep no release history.

The strong answer explains how processing works, mentions a detail only hands on users know, and shows judgement about when not to use the tool.

---

## 11. Try This Today

You can practise this for free in about 30 minutes.

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on a laptop with at least 16 GB of RAM.
- **Write a small template:** one Deployment using `registry.access.redhat.com/ubi9/httpd-24`, a Service on port 8080 and a Route, with parameters NAME and REPLICAS.
- **Preview it:** run `oc process -f web.yaml -p NAME=web1 --local -o yaml` and check that replicas is a number.
- **Create two copies:** process it with NAME=web1 and NAME=web2, pipe to `oc apply -f -`, and open both Routes.
- **Clean up:** delete both by label, then upload the template with `oc create -f` and find it in the console catalog.

---

## 12. Key Takeaways

- An OpenShift Template bundles parameters and a list of objects into one template.openshift.io/v1 object.
- oc process renders the template into a List; oc apply -f - is what creates the objects.
- Use ${PARAM} for strings, ${{PARAM}} for numbers and booleans, and generate: expression for secrets.
- Templates in the openshift project appear in the Developer Catalog for every user.
- Templates have no upgrade or rollback, so pick Helm when an app needs release history.
- Next up is **Application deployment**, which brings the catalog, Git imports, Helm and templates together to ship an app end to end on OpenShift.
