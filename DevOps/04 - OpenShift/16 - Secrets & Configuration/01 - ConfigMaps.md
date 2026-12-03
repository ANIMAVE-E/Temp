# ConfigMaps

*OpenShift › Secrets & Configuration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-configmaps-2

Parth worked on the platform team of a food delivery startup in Hyderabad. The menu service ran on OpenShift in three environments, dev, staging and prod, and each one had its own container image. The only difference between those images was a `config.properties` file copied in at build time. Changing a single number, like the delivery radius from 5 km to 7 km, meant a code change, a pipeline run and an 18 minute image build.

Then came a Saturday night when the prod image was accidentally built with the staging file. For 40 minutes the menu service pointed at the staging Redis, menus came back empty, and about 3,100 orders failed before someone rolled back. The founders asked Parth one question on Monday: how do we make sure a settings change never needs a new image again? The answer was ConfigMaps, and this lesson follows how Parth moved every setting out of the image.

![Map of this topic. A black header node reads ConfigMaps and points to a dashed box with six parts. What a ConfigMap is, settings outside the image. When values change, env, files and subPath. Four ways to create, literal, file, env file and YAML. OpenShift extras, CA bundle injection. Env vars and files, two ways into a pod. And Parth's fix, one image for three environments.](../images/openshift-configmaps-2/1796024020571-993338173.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ConfigMap Is

> 💡 **In one line**
> 
> A ConfigMap is a namespaced Kubernetes object that stores non secret settings as key and value pairs, so the same container image can run in any environment with different configuration injected at runtime.

A ConfigMap holds plain text data: feature flags, URLs, log levels, whole config files. Pods read it in two ways, as **environment variables** or as **files** in a mounted volume. OpenShift uses the standard Kubernetes ConfigMap with no changes, so everything here also works on any Kubernetes cluster, plus a few OpenShift extras covered later.

Three limits shape how you use them. A ConfigMap must be in the same namespace as the pod that uses it. Its total data must stay under 1 MiB. And it is not encrypted or hidden in any way, so passwords and API keys belong in Secrets, the next topic.

---

## 2. Four Ways to Create a ConfigMap

Parth started with the command line, then moved to YAML in Git once the team agreed on the keys.

```bash
oc create configmap menu-flags --from-literal=DELIVERY_RADIUS_KM=7 --from-literal=LOG_LEVEL=info
oc create configmap menu-props --from-file=application.properties=config/prod.properties
oc create configmap menu-env --from-env-file=config/prod.env
oc apply -f menu-config.yaml
```

*From literals, from a file with a chosen key name, from a KEY=value env file, and from a YAML manifest.*

- **--from-literal:** one key per flag. Good for two or three quick values.
- **--from-file:** the whole file becomes one value. The key is the file name unless you write `key=path`.
- **--from-env-file:** every `KEY=value` line becomes its own key.
- **YAML:** the version you keep in Git and review in pull requests.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: menu-config
  namespace: menu-prod
  labels:
    app: menu-api
data:
  DELIVERY_RADIUS_KM: "7"
  LOG_LEVEL: info
  REDIS_HOST: redis.menu-prod.svc.cluster.local
  application.properties: |
    server.port=8080
    menu.cache.ttl.seconds=300
    menu.max.items.per.page=50
```

*menu-config.yaml. Numbers are quoted because ConfigMap values must be strings.*

Check what you created. The output below is from an OpenShift 4.16 cluster; ages will differ.

```bash
oc get configmap menu-config -n menu-prod
oc extract configmap/menu-config -n menu-prod --keys=DELIVERY_RADIUS_KM --to=-
```

```plaintext
NAME          DATA   AGE
menu-config   4      2m10s
# DELIVERY_RADIUS_KM
7
```

The DATA column counts keys, and `oc extract` prints any key without digging through YAML.

---

## 3. Using a ConfigMap as Environment Variables

![How a ConfigMap reaches a pod. At the top, the ConfigMap menu-config, keys and values stored in etcd, highlighted in yellow. It splits into two paths: as environment variables through envFrom or configMapKeyRef, and as files in a volume with one file per key. Both paths end at the container in the pod, which reads env or the /etc/menu folder, shown in black.](../images/openshift-configmaps-2/1796024021367-450150864.png)

*One ConfigMap, two delivery routes. The app decides which one it reads.*

Here is Parth's Deployment. It uses all three styles so you can see them side by side.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: menu-api
  namespace: menu-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: menu-api
  template:
    metadata:
      labels:
        app: menu-api
    spec:
      containers:
        - name: menu-api
          image: image-registry.openshift-image-registry.svc:5000/menu-prod/menu-api:2.4.1
          ports:
            - containerPort: 8080
          env:
            - name: DELIVERY_RADIUS_KM
              valueFrom:
                configMapKeyRef:
                  name: menu-config
                  key: DELIVERY_RADIUS_KM
          envFrom:
            - configMapRef:
                name: menu-config
              prefix: MENU_
          volumeMounts:
            - name: app-config
              mountPath: /etc/menu
              readOnly: true
      volumes:
        - name: app-config
          configMap:
            name: menu-config
            items:
              - key: application.properties
                path: application.properties
```

*deployment.yaml for menu-api. The image is the same in dev, staging and prod; only menu-config changes.*

- **configMapKeyRef:** one variable from one key. Use it when the app expects a specific name.
- **envFrom with configMapRef:** every valid key becomes a variable. The `prefix` turns LOG_LEVEL into MENU_LOG_LEVEL.
- **volumes with items:** only the listed key becomes a file, here `/etc/menu/application.properties`.

You can do the same from the command line without editing YAML.

```bash
oc set env deployment/menu-api --from=configmap/menu-config -n menu-prod
oc set env deployment/menu-api --list -n menu-prod | head -4
```

*--from adds one env entry per key, each pointing back to the ConfigMap.*

```plaintext
deployment.apps/menu-api updated
# deployments/menu-api, container menu-api
# DELIVERY_RADIUS_KM from configmap menu-config, key DELIVERY_RADIUS_KM
# LOG_LEVEL from configmap menu-config, key LOG_LEVEL
# REDIS_HOST from configmap menu-config, key REDIS_HOST
```

> **Note**
> 
> envFrom pulls in every key, so this Deployment also gets a variable called `MENU_application.properties` holding the whole file. It is harmless but messy. Many teams keep flags and files in two separate ConfigMaps for exactly this reason.

---

## 4. Mounting a ConfigMap as Files

Apps like Spring Boot, nginx and Prometheus want real config files. A ConfigMap volume writes each key as a file in the mount folder.

```bash
oc set volume deployment/menu-api --add --name=all-config --type=configmap --configmap-name=menu-config --mount-path=/etc/menu-all -n menu-prod
oc exec deploy/menu-api -n menu-prod -- ls /etc/menu-all
```

*Mount the whole ConfigMap, with no items list, into a second folder and look inside.*

```plaintext
deployment.apps/menu-api volume updated
DELIVERY_RADIUS_KM
LOG_LEVEL
REDIS_HOST
application.properties
```

Without `items`, every key appears as a file. Hidden entries like `..data` are symlinks the kubelet uses to swap files atomically. The mount replaces the whole folder, so anything the image already had in `/etc/menu` is hidden. To drop one file into an existing folder you use `subPath`, which has a catch you will see next.

---

## 5. What Happens When You Change a ConfigMap

This is the part that surprises people in production. Editing a ConfigMap does not restart anything.

![What happens after you update a ConfigMap. From the update, highlighted in yellow, three paths: environment variables do not change until a restart, volume files refresh in a minute or two, and subPath files never refresh, shown in grey. The environment variable path and the subPath path both lead to oc rollout restart, shown in black, where new pods read the new values.](../images/openshift-configmaps-2/1796024022171-249201142.png)

*Only plain volume mounts update on their own. Everything else needs new pods.*

| How the pod reads it | Picks up changes | Typical use |
|---|---|---|
| env with configMapKeyRef or envFrom | Only when the container restarts | Flags and URLs read once at startup |
| Volume mount of the whole ConfigMap | Yes, usually within a minute or two | Apps that watch or reload config files |
| Volume mount with subPath | Never, until the pod is recreated | One file inside a folder the image already has |
| ConfigMap with immutable: true | Cannot be changed, only replaced | Large clusters, settings that must not drift |

```bash
oc patch configmap menu-config -n menu-prod --type merge -p '{"data":{"DELIVERY_RADIUS_KM":"8"}}'
oc rollout restart deployment/menu-api -n menu-prod
oc rollout status deployment/menu-api -n menu-prod
```

*Change one value, then roll the pods so env based settings are read again.*

```plaintext
configmap/menu-config patched
deployment.apps/menu-api restarted
Waiting for deployment "menu-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "menu-api" rollout to finish: 2 out of 3 new replicas have been updated...
deployment "menu-api" successfully rolled out
```

Even when files update in place, the app must reread them. Many apps only read config at startup, so a rolling restart is the safe default.

---

## 6. OpenShift Extras: CA Bundle Injection

OpenShift adds two handy tricks on top of plain ConfigMaps, both for certificates that apps need to trust.

```bash
oc create configmap service-ca -n menu-prod
oc annotate configmap service-ca service.beta.openshift.io/inject-cabundle=true -n menu-prod
oc create configmap trusted-ca -n menu-prod
oc label configmap trusted-ca config.openshift.io/inject-trusted-cabundle=true -n menu-prod
```

*The annotation fills the key service-ca.crt. The label fills the key ca-bundle.crt.*

- **Service CA annotation:** the service CA operator writes the cluster's internal service CA into `service-ca.crt`, so pods can trust other services that use OpenShift serving certificates.
- **Trusted CA label:** the cluster network operator writes the cluster wide trusted bundle, including any corporate proxy CA, into `ca-bundle.crt`.

Mount either one as a volume and point your app's trust store at the file. When the cluster rotates its CA, OpenShift updates the ConfigMap for you.

---

## 7. Parth's Fix, Step by Step

1. **List every setting** in the three old property files and mark which ones are secret.
2. **Remove config from the Dockerfile** so one image tag is built once and promoted.
3. **Create menu-config per namespace**: menu-dev, menu-staging and menu-prod each get their own values in Git.
4. **Wire the Deployment** with envFrom for flags and a volume for application.properties.
5. **Add a rollout restart** step to the pipeline after any ConfigMap change.
6. **Move passwords out** into Secrets, never into the ConfigMap.

> 💡 **What changed**
> 
> The Saturday mistake became impossible. There is one image, and prod can only ever see the ConfigMap in the menu-prod namespace. Raising the delivery radius from 7 to 8 km now takes a one line pull request and a two minute rollout instead of an 18 minute build.

---

## 8. Common Myths

**✅ Pros**

- Reality: environment variables are read once at container start, so pods need a restart.
- Reality: ConfigMap data is plain text that anyone with read access can see.
- Reality: a pod can only use ConfigMaps from its own namespace.
- Reality: one image with external config is safer than one image per environment.

**❌ Cons**

- Myth: editing a ConfigMap instantly changes the running app.
- Myth: a ConfigMap is a safe place for a database password.
- Myth: one shared ConfigMap in a common namespace can serve every project.
- Myth: separate images per environment make prod more stable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing numbers or true without quotes in data | oc apply fails because values must be strings | Quote values like "7" and "true" |
| Expecting env vars to update | The old value stays until the pod restarts | Run oc rollout restart after the change |
| Using subPath and waiting for updates | The file never changes in running pods | Mount the whole ConfigMap or restart |
| Mounting over a folder the image needs | Original files in that folder disappear | Use a new folder or items with subPath |
| Referencing a ConfigMap that does not exist | Pod stuck in CreateContainerConfigError or ContainerCreating | Create it first or mark the reference optional |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a ConfigMap? | Namespaced non secret key value config, injected as env or files, 1 MiB limit |
| ConfigMap vs Secret? | Secrets are for sensitive data with tighter RBAC and optional encryption at rest |
| You changed a ConfigMap and nothing happened. Why? | Env is read at start, subPath never updates, app may not reload, so restart |
| How do you add a CA to pods in OpenShift? | inject-cabundle annotation or inject-trusted-cabundle label, mount as volume |
| When would you use immutable ConfigMaps? | Prevent accidental edits, less API watch load, replace with a new name instead |

#### A weak answer and a strong one

> A ConfigMap stores configuration for the application, and when you change it the pods get the new config.

> A ConfigMap keeps non secret settings outside the image so one image runs in every environment. Pods read it as env vars, which only refresh on restart, or as volume files, which refresh within a minute or two unless mounted with subPath. At my last job we moved three per environment images to one image and per namespace ConfigMaps, and added oc rollout restart to the pipeline after every config change.

The strong answer gets the update behaviour right, which is the real test behind this question, and ties it to a change the candidate actually made.

---

## 11. Try This Today

The free Red Hat Developer Sandbox gives you a ready OpenShift project with the `oc` CLI, which is all this exercise needs.

- **Create:** `oc create configmap demo --from-literal=COLOR=blue`.
- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24` then `oc set env deployment/web --from=configmap/demo`.
- **Mount:** `oc set volume deployment/web --add --type=configmap --configmap-name=demo --mount-path=/etc/demo`.
- **Change:** patch COLOR to green, then compare `oc exec deploy/web -- printenv COLOR` with `cat /etc/demo/COLOR` after two minutes.
- **Finish:** run `oc rollout restart deployment/web` and check that both now say green.

---

## 12. Key Takeaways

- ConfigMaps keep non secret settings out of the image, so one image can run in every environment.
- Create them from literals, files, env files or YAML, and keep the YAML in Git.
- Pods read them as env vars or as files; env vars and subPath files need new pods to change.
- OpenShift can inject the service CA or the trusted CA bundle into a ConfigMap for you.
- ConfigMaps are plain text, so passwords and keys never go in them.
- Next up is **Secrets**, which shows how OpenShift stores passwords, tokens and keys and how to keep them safer than a ConfigMap.
