# Environment-specific configurations

*OpenShift › Configuration & Deployment Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-environment-specific-configurations

Charvi was the SRE at a healthtech startup in Chennai whose app let patients book appointments at about 1,200 clinics. The booking service ran on OpenShift in three projects: `clinic-dev`, `clinic-staging` and `clinic-prod`. To keep things simple, the team had put the SMS provider URL and API key inside `application.properties`, and that file was baked into the container image at build time.

One Thursday the QA team ran a load test in staging with a copy of last month's appointment data. The staging image had been built from the same branch as prod, with the same properties file. In 40 minutes it sent 12,000 real reminder SMS to real patients, about ₹3,600 in SMS charges, and the clinics spent the next morning answering calls from confused people about appointments that did not exist.

Nobody had changed any code. The problem was that one image carried one fixed set of settings into every environment. Charvi's fix was to build the image once and give each environment its own configuration from outside the image. This lesson shows how that is done on OpenShift.

![Map of this topic. A black header node labelled Environment-specific configurations points to six parts. Build once, config per environment. Config in Git, one folder each. What really differs, hosts, sizes and secrets. Secrets and promotion, the same image moves up. Where config lives, ConfigMaps and Secrets. Interview questions, what they really ask.](../images/openshift-environment-specific-configurations/1796030678235-170892281.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment-Specific Configuration Means

> 💡 **In one line**
> 
> Environment-specific configuration is every setting that changes between dev, staging and prod, kept outside the container image and supplied by each environment, so the exact same image can run anywhere with the right settings.

This idea comes from the Twelve-Factor App method: *store config in the environment*. A good test is simple. If you could publish your source code today without leaking any password or pointing anyone at your prod database, your config is properly separated.

On OpenShift, an environment is usually a project (namespace) or a whole cluster. Each one holds its own ConfigMaps, Secrets, quotas and Routes, while the Deployment points at the same image digest everywhere.

---

## 2. What Really Differs Between Environments

Charvi started by listing every value that was different. The list was shorter than anyone expected.

| Setting | Dev | Staging | Prod | Where it lives |
|---|---|---|---|---|
| Database host | booking-db.clinic-dev.svc | booking-db.clinic-staging.svc | booking-db.clinic-prod.svc | ConfigMap |
| SMS sending | Off | Off, sandbox URL | On, live URL | ConfigMap |
| Passwords and API keys | Dev keys | Staging keys | Prod keys | Secret |
| Replicas and resources | 1 small pod | 2 pods | 4 larger pods | Deployment fields |
| Feature flags | All on | New features on | Only released ones | Mounted ConfigMap file |
| Public hostname | booking-dev.apps.lab.example | booking-staging.apps.example | booking.clinicly.example | Route |
| Log level | debug | info | warn | ConfigMap |

Everything else, including the application code, libraries, base image and start command, must be identical. If it is not, staging is testing a different thing from what prod will run.

---

## 3. Where Config Lives on OpenShift

The Deployment says what to read, not what the values are. Each project supplies a ConfigMap and a Secret with the same names but different contents.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking
spec:
  replicas: 1
  selector:
    matchLabels:
      app: booking
  template:
    metadata:
      labels:
        app: booking
    spec:
      containers:
        - name: booking
          image: quay.io/clinicly/booking@sha256:4f9c2a7e1b3d5c8a9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: booking-config
            - secretRef:
                name: booking-secrets
          volumeMounts:
            - name: flags
              mountPath: /etc/booking
              readOnly: true
      volumes:
        - name: flags
          configMap:
            name: booking-flags
```

*The same Deployment in every environment. Note the image is pinned by digest, not by a moving tag.*

- **envFrom configMapRef:** turns every key in the ConfigMap into an environment variable. Good for plain settings such as hosts, URLs and log level.
- **envFrom secretRef:** does the same for a Secret. Use it for passwords and API keys, which then stay out of the ConfigMap and out of Git.
- **volumeMounts:** mounts a ConfigMap as files. Good for whole config files like feature flags. Mounted files update in the running pod after a short delay; environment variables only change when the pod restarts.

![One image, three environments. A black node at the top shows one image digest, booking at sha256 4f9c and so on. It feeds a dashed group of three projects side by side: clinic-dev with its own dev ConfigMap and Secret, clinic-staging where SMS sending is off, and clinic-prod, highlighted in yellow, with real SMS and 4 replicas.](../images/openshift-environment-specific-configurations/1796030679891-899128090.png)

*The image is identical everywhere. Only the ConfigMaps, Secrets and sizes change.*

To check what a running pod actually received, ask the pod itself. The output below is from Charvi's prod project after the fix.

```bash
oc exec deploy/booking -n clinic-prod -- printenv APP_ENV SMS_API_URL SMS_SEND_ENABLED
oc extract configmap/booking-flags-9fb46t248h -n clinic-prod --to=-
```

```plaintext
prod
https://api.sms-provider.example/v2
true
# flags.json
{"newSlotPicker": false, "videoConsults": true}
```

---

## 4. Keeping Each Environment in Git

Values typed by hand with `oc create configmap` are lost the day a project is recreated. Charvi moved every environment into Git, one folder each, built with Kustomize from the previous lesson.

```plaintext
booking/
  base/
    deployment.yaml
    kustomization.yaml
  envs/
    dev/
      same four files
    staging/
      kustomization.yaml
      app.env
      flags.json
      external-secret.yaml
    prod/
      kustomization.yaml
      app.env
      flags.json
      external-secret.yaml
```

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: clinic-prod
resources:
  - ../../base
  - external-secret.yaml
replicas:
  - name: booking
    count: 4
configMapGenerator:
  - name: booking-config
    envs:
      - app.env
  - name: booking-flags
    files:
      - flags.json
```

*envs/prod/kustomization.yaml. The generators build the two ConfigMaps from files that sit next to it.*

```plaintext
APP_ENV=prod
DB_HOST=booking-db.clinic-prod.svc
SMS_API_URL=https://api.sms-provider.example/v2
SMS_SEND_ENABLED=true
LOG_LEVEL=warn
```

*envs/prod/app.env*

```plaintext
APP_ENV=staging
DB_HOST=booking-db.clinic-staging.svc
SMS_API_URL=https://sandbox.sms-provider.example/v2
SMS_SEND_ENABLED=false
LOG_LEVEL=info
```

*envs/staging/app.env. Sending is off, and the URL points at the provider's sandbox.*

Because the folders are plain files, you can compare two environments before anything reaches the cluster. The output below is from Charvi's repository, trimmed with `...`.

```bash
diff <(oc kustomize envs/staging) <(oc kustomize envs/prod)
```

```plaintext
3,7c3,7
<   APP_ENV: staging
<   DB_HOST: booking-db.clinic-staging.svc
<   LOG_LEVEL: info
<   SMS_API_URL: https://sandbox.sms-provider.example/v2
<   SMS_SEND_ENABLED: "false"
---
>   APP_ENV: prod
>   DB_HOST: booking-db.clinic-prod.svc
>   LOG_LEVEL: warn
>   SMS_API_URL: https://api.sms-provider.example/v2
>   SMS_SEND_ENABLED: "true"
...
28c28
<   replicas: 2
---
>   replicas: 4
...
64c64
<       key: clinic/staging/booking
---
>       key: clinic/prod/booking
```

Every line of that diff is an intended difference. If the diff ever shows a different image, a different command or a missing environment variable, something has drifted and should be fixed before release. The next lesson, Overlays, goes deeper into structuring these folders.

---

## 5. Secrets Per Environment

Secrets need the most care, because a staging key in prod or a prod key in staging is exactly what hurt Charvi's team. Plain Kubernetes Secrets are only base64 encoded, so they must never be committed to Git as they are.

Charvi used the External Secrets Operator, which is available on OperatorHub. Git holds only a pointer; the real values stay in AWS Secrets Manager, under a different path for each environment.

```yaml
apiVersion: external-secrets.io/v1
kind: ExternalSecret
metadata:
  name: booking-secrets
spec:
  refreshInterval: 1h
  secretStoreRef:
    kind: ClusterSecretStore
    name: aws-secrets-manager
  target:
    name: booking-secrets
  data:
    - secretKey: DB_PASSWORD
      remoteRef:
        key: clinic/prod/booking
        property: db_password
    - secretKey: SMS_API_KEY
      remoteRef:
        key: clinic/prod/booking
        property: sms_api_key
```

*envs/prod/external-secret.yaml. The staging copy is the same except the key path is clinic/staging/booking.*

- **ClusterSecretStore:** tells the operator how to reach AWS Secrets Manager. Admins set it up once per cluster.
- **remoteRef key:** the path in the secret manager. Separate paths per environment mean a staging project can never read prod values when access is scoped by path.
- **refreshInterval:** how often the operator re-reads the source, so a rotated key reaches the cluster within an hour.

> **Note**
> 
> Other good options are Sealed Secrets, which stores encrypted Secrets in Git, and HashiCorp Vault with its own injector. The rule is the same for all of them: one set of secret values per environment, never shared.

---

## 6. Promoting the Same Image Through Environments

With config outside the image, promotion becomes simple. The pipeline builds once and records the image digest. Moving to the next environment means copying that digest into the next folder, usually through a pull request that someone reviews.

![Promotion flow in two rows. First row: build once and push a digest, then dev with dev config, then staging, highlighted in yellow, with staging config. Second row: a pull request, also yellow, copies the digest to the prod folder, then prod, shown in black, with prod config. The same digest runs in every box.](../images/openshift-environment-specific-configurations/1796030683161-914069551.png)

*Only the config folder changes between environments. The digest travels unchanged.*

```bash
for env in dev staging prod; do
  oc get deploy booking -n "clinic-$env" -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
done
```

*A quick check that every environment runs the image you think it runs.*

```plaintext
quay.io/clinicly/booking@sha256:7d21e0c4a9b8f6e5d4c3b2a1f0e9d8c7b6a5f4e3d2c1b0a9f8e7d6c5b4a3f2e1
quay.io/clinicly/booking@sha256:4f9c2a7e1b3d5c8a9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d
quay.io/clinicly/booking@sha256:4f9c2a7e1b3d5c8a9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d
```

Here dev is already on a newer build, while staging and prod run the identical digest. Tags like `latest` or `prod` can be moved to point at a new image, but a digest always means the same bytes.

---

## 7. Charvi's Fix, Step by Step

1. **Empty the image:** remove `application.properties` values from the build and read every setting from environment variables instead.
2. **List the differences:** write the table of what really differs, which came to 11 values plus 2 secrets.
3. **Create the folders:** one Kustomize folder per environment with `app.env`, `flags.json` and an ExternalSecret.
4. **Set safe defaults:** make `SMS_SEND_ENABLED` default to false in the code, so a missing value can never send real messages.
5. **Diff before every release:** the pipeline compares staging and prod output and fails if the image or anything outside the allowed keys differs.
6. **Promote by digest:** prod changes only through a reviewed pull request that copies the tested digest.

> 💡 **What changed**
> 
> The code and the cluster stayed the same. What changed was where settings came from. The next QA load test in staging sent zero real SMS, because staging's own ConfigMap said sending was off and pointed at the sandbox, and the image no longer carried any opinion about where it was running.

---

## 8. Common Myths

**✅ Pros**

- Reality: one image with external config is what makes staging a true test of prod.
- Reality: Secrets are only base64 encoded and need an operator or encryption before they go near Git.
- Reality: most apps need only a handful of differences between environments.
- Reality: mounted ConfigMap files refresh in running pods, but environment variables need a restart or rollout.

**❌ Cons**

- Myth: building a separate image per environment is safer.
- Myth: a Kubernetes Secret is encrypted, so committing it to Git is fine.
- Myth: every environment needs its own full copy of every YAML file.
- Myth: editing a ConfigMap changes environment variables in running pods straight away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking config into the image | Staging and prod behave the same in dangerous ways | Read settings from env vars and mounted files |
| Deploying by tag such as latest | Different environments silently run different code | Pin and promote by digest |
| Sharing one secret across environments | A staging leak exposes prod | Separate secret paths and keys per environment |
| Risky defaults in code | A missing value sends real SMS or payments | Default to the safe, off setting |
| Editing ConfigMaps by hand with oc edit | Changes vanish and nobody knows why prod differs | Change the env folder in Git and apply |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you manage config across dev, staging and prod? | Build once, config outside the image, ConfigMaps and Secrets per project, kept in Git |
| Why not one image per environment? | Staging would test different bytes; promotion by digest needs one image |
| How do you handle secrets per environment? | External Secrets, Sealed Secrets or Vault, separate paths per environment, nothing plain in Git |
| A ConfigMap changed but the app still uses old values. Why? | Env vars are read at start; restart, or use a generator hash so a rollout happens |
| How do you catch config drift before release? | Render each environment and diff them, and compare running digests |

#### A weak answer and a strong one

> We keep different YAML files for each environment and change the values in them.

> We build one image per commit and promote it by digest. Each OpenShift project gets its own ConfigMaps from a Kustomize folder in Git, and secrets come from AWS Secrets Manager through the External Secrets Operator with a separate path per environment. Before each release the pipeline diffs the rendered staging and prod output, and risky settings like SMS sending default to off in code.

The strong answer covers images, plain config, secrets and drift checks, and shows a safety habit learned from real incidents. That is what separates a candidate who has run production from one who has read about it.

---

## 11. Try This Today

This runs on a laptop with `oc` or `kubectl`, and on the free Developer Sandbox for Red Hat OpenShift if you want a real cluster.

- **Make two env files:** write `dev/app.env` and `prod/app.env` with APP_ENV, LOG_LEVEL and a fake API URL.
- **Generate ConfigMaps:** add a kustomization.yaml in each folder with a configMapGenerator and render both with `oc kustomize`.
- **Diff them:** run `diff <(oc kustomize dev) <(oc kustomize prod)` and check that only intended lines differ.
- **Run it:** apply the dev folder to a Developer Sandbox project with `oc apply -k`, then confirm the values with `oc exec` and `printenv`.

---

## 12. Key Takeaways

- Build the image once and give each environment its own configuration from outside it.
- Plain settings go in ConfigMaps, sensitive ones in Secrets, and whole files in mounted ConfigMaps.
- Keep each environment's config in Git and diff the rendered output before every release.
- Keep secrets per environment in a secret manager, with nothing plain in Git.
- Promote by image digest, and make risky settings default to off.
- Next up is **Overlays**, which shows how to structure base and environment folders so each environment holds only its differences.
