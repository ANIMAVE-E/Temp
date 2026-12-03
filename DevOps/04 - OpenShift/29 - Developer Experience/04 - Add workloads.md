# Add workloads

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-add-workloads

Vanya was a platform engineer at a hospital chain in Chennai with 14 hospitals and about 9,000 outpatient appointments a day. A vendor had built a new appointment booking system and delivered it in four pieces: an API as a private image on quay.io, a web frontend image, a nightly report job as a YAML file, and an old billing export tool as a single JAR file. Vanya's job was to get all four running on the hospital's OpenShift cluster before a go live on Monday.

A colleague had tried the week before and given up. The frontend pod restarted 140 times overnight with a `Permission denied` error, the API never started because the image could not be pulled, and the report YAML had been copied out of a chat message with broken indentation. The vendor charged ₹18,000 for every extra day of on site support, and three days had already slipped. Vanya opened the console and started with the page that lists every way to put something into a project.

![Map of this topic. A black header node says Add workloads and points to six parts. The +Add page, every way in, one place. Deploy Image, run a ready container. Pull secrets for private registries. Root images and SCCs, Permission denied fixed. Import YAML, paste manifests safely. And interview questions, what they really ask.](../images/openshift-add-workloads/1796031311943-58709249.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Adding a Workload Means

> 💡 **In one line**
> 
> Adding a workload means creating the objects that run your software in an OpenShift project, and the console's +Add page gathers every route to do it: building from Git, deploying a ready container image, importing YAML, uploading a JAR, or picking a packaged service from the Developer Catalog.

A **workload** is anything that runs pods: a Deployment, a StatefulSet, a DaemonSet, a Job or CronJob, or a Knative Service. Whatever route you take, the end result is ordinary Kubernetes objects in the project you have selected, and they show up in Topology straight away.

On consoles before OpenShift 4.19, +Add sits in the Developer perspective menu. From 4.19 the Developer perspective is off by default, and the same flows are reached from the plus (quick create) menu in the top bar, which offers Import YAML, Import from Git and Container images. A cluster admin can switch the Developer perspective back on, so check both places on your cluster.

---

## 2. Every Way In, Side by Side

The first decision is simple: what has the team actually handed you?

![Decision flow from top to bottom. Start with what do you have. Check 1, highlighted in yellow: source code in Git? If yes, use Import from Git, which builds in the cluster. If no, check 2: a built image? If yes, use Deploy Image, the container images option, shown in black. If no, check 3: YAML manifests? If yes, use Import YAML to paste or drag files. If no, use the Developer Catalog, shown in grey, for Helm charts, templates and operators.](../images/openshift-add-workloads/1796031312697-189676357.png)

*Pick the option that matches what you were given, not the one you know best.*

| Option | What you give it | What it creates | CLI equivalent |
|---|---|---|---|
| Import from Git | A repository URL | ImageStream, BuildConfig, Deployment, Service, Route | oc new-app builder~repo |
| Container images | An image reference | Deployment, Service, optional Route | oc create deployment, oc expose |
| Import YAML | One or more manifests | Exactly what the YAML says | oc apply -f file.yaml |
| Upload JAR file | A Java JAR from your laptop | Binary BuildConfig on a Java builder, Deployment, Service | oc start-build --from-file |
| Developer Catalog | A choice from a list | Helm releases, template objects or operator resources | helm install, oc process |
| Samples | Nothing, just a click | A small demo app in a chosen language | oc new-app with a sample repo |

Vanya mapped the vendor's four pieces onto this table: two images for **Container images**, one manifest for **Import YAML**, and the billing tool for **Upload JAR file**.

---

## 3. Deploying a Ready Container Image

The **Container images** form, also called Deploy Image, takes an image from an external registry or an ImageStream tag from the internal registry. You set the application group, the name, the resource type, and under advanced options the target port, a Route, health checks, environment variables, replicas, resource limits and labels.

![Deploy Image flow in two rows. First row: the image reference from quay.io with a pinned tag. The registry pull, highlighted in yellow, which needs a linked pull secret. Objects created: Deployment, Service and Route. Second row: the pod starts with a random UID under the restricted-v2 SCC, highlighted in yellow. It ends Running and serving on port 8080, shown in black.](../images/openshift-add-workloads/1796031313556-260919152.png)

*Two things decide whether a deployed image works: can the node pull it, and can it run as a random non root user.*

The same thing from the terminal, step by step. On an OpenShift 4.18 cluster the output looks like this.

```bash
oc project appointments-prod
oc create deployment appointments-api \
  --image=quay.io/medline/appointments-api:3.2.0 \
  --port=8080 --replicas=2
oc expose deployment/appointments-api --port=8080
oc expose service/appointments-api
```

*Create the Deployment, a Service in front of it, then a Route for outside traffic.*

```plaintext
Now using project "appointments-prod" on server "https://api.ocp.medline-hospitals.in:6443".
deployment.apps/appointments-api created
service/appointments-api exposed
route.route.openshift.io/appointments-api exposed
```

For a public image, `oc new-app --image=quay.io/org/app:1.0 --name=app` does the Deployment, Service and an ImageStream in one go, just like the form. Always pin a version tag such as `3.2.0` instead of `latest`, so a restart never pulls something you did not test.

---

## 4. Private Registries and Pull Secrets

The API image lived in a private quay.io repository, which is why the earlier attempt failed. The pods sat in `ImagePullBackOff`, and the events said so clearly.

```bash
oc get events -n appointments-prod --field-selector reason=Failed | tail -2
```

```plaintext
LAST SEEN   TYPE      REASON   OBJECT                                  MESSAGE
38s         Warning   Failed   pod/appointments-api-7c9d6b8f4-x2lqm    Failed to pull image "quay.io/medline/appointments-api:3.2.0": unauthorized: access to the requested resource is not authorized
```

The fix is a pull secret, linked to the service account the pods run as. Use a robot account with read only access, not a person's password.

```bash
oc create secret docker-registry quay-medline \
  --docker-server=quay.io \
  --docker-username='medline+hospital_pull' \
  --docker-password="$QUAY_ROBOT_TOKEN" \
  -n appointments-prod

oc secrets link default quay-medline --for=pull -n appointments-prod
oc rollout restart deployment/appointments-api -n appointments-prod
```

*Pods use the default service account unless the Deployment names another one.*

```plaintext
secret/quay-medline created
deployment.apps/appointments-api restarted
```

> **Note**
> 
> In the console you can create the same secret under Secrets, then Create, then Image pull secret. Linking it to a service account is still needed, or you can set imagePullSecrets on the Deployment itself.

---

## 5. Images That Expect to Run as Root

The frontend image was built on the standard `nginx` image from Docker Hub. On OpenShift, pods normally run under the **restricted-v2** security context constraint, which gives each container a random high user ID from the project's range and blocks running as root. The official nginx image wants to write to folders owned by root, so it crashed.

```bash
oc logs deployment/patient-web -n appointments-prod --tail=2
```

```plaintext
/docker-entrypoint.sh: Configuration complete; ready for start up
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

> 💡 **Fix the image, not the security**
> 
> Granting the anyuid SCC makes the error go away, but it lets that container run as root on a shared node. The better fix is an image that runs as any user: give the root group write access to the folders it needs and listen on a port above 1024, such as 8080.

Vanya asked the vendor to rebuild the frontend on an unprivileged base and shared this pattern for their Java images. The UBI OpenJDK runtime image already runs as user 185 and starts any JAR it finds in `/deployments`.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.20
USER 0
COPY --chown=185:0 target/appointments-api.jar /deployments/appointments-api.jar
RUN mkdir -p /deployments/data && chgrp -R 0 /deployments && chmod -R g=u /deployments
USER 185
EXPOSE 8080
```

*Group 0 ownership plus g=u permissions let OpenShift's random user write where the app needs to.*

For the nginx frontend, the vendor switched to the `nginxinc/nginx-unprivileged` base, which listens on 8080 and writes only to paths any user can use. The restart loop stopped on the first rollout.

---

## 6. Import YAML Without Breaking It

**Import YAML** opens an editor where you paste or drag in manifests. Several documents separated by `---` are created in one go, in the project selected at the top. The editor highlights syntax errors before you press Create, which is exactly what the chat copied file needed.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: report-settings
  labels:
    app.kubernetes.io/part-of: appointments
data:
  REPORT_BUCKET: medline-reports
  REPORT_HOSPITALS: "14"
---
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-report
  labels:
    app.kubernetes.io/part-of: appointments
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: report
              image: quay.io/medline/report-job:1.4.1
              envFrom:
                - configMapRef:
                    name: report-settings
              resources:
                requests:
                  cpu: 100m
                  memory: 256Mi
                limits:
                  memory: 512Mi
```

*A ConfigMap and a CronJob that runs at 1:30 AM India time, never overlapping itself.*

The terminal path is `oc apply -f nightly-report.yaml`. Prefer `apply` over `create` for anything you will change later, and run `oc apply -f nightly-report.yaml --dry-run=server` first to let the API server check the objects without saving them.

```plaintext
configmap/report-settings created (server dry run)
cronjob.batch/nightly-report created (server dry run)
```

---

## 7. Vanya's Go Live, Done Properly

1. **Pull secret first:** create the quay.io robot secret and link it to the default service account.
2. **API image:** Container images form, pinned tag 3.2.0, application group `appointments`, target port 8080, Route ticked, readiness probe on `/health`.
3. **Frontend image:** the vendor's new unprivileged build, same group, Route ticked.
4. **Report job:** Import YAML with the ConfigMap and CronJob, checked with a server dry run first.
5. **Billing tool:** Upload JAR file with the Java builder, which creates a binary build and a Deployment.
6. **Verify in Topology:** one `appointments` group, every ring fully running, and a test booking through the Route.

All four pieces were running by 4 PM on Friday, the vendor's extra support days stopped, and Monday's go live handled 9,300 bookings without a single pod restart. Vanya then exported every object to the team's Git repository so the next cluster could be built from files.

---

## 8. Common Myths

**✅ Pros**

- Reality: every +Add option creates normal objects you can export with oc get -o yaml.
- Reality: most images run fine once they allow a random user and use a high port.
- Reality: pull failures are almost always a missing or unlinked pull secret.
- Reality: Import YAML is a good editor with validation, but Git is still the source of truth.

**❌ Cons**

- Myth: workloads added from the console are special and cannot be managed with oc.
- Myth: any Docker Hub image will run on OpenShift exactly as it does on a laptop.
- Myth: ImagePullBackOff means the registry is down and you should just wait.
- Myth: once YAML is imported through the console, there is no need to keep the file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting anyuid to fix Permission denied | Containers run as root on shared nodes | Use an image that works with a random UID |
| Using the latest tag | A restart silently pulls a new, untested image | Pin a version tag or a digest |
| Creating the pull secret but not linking it | Pods still fail with ImagePullBackOff | oc secrets link default NAME --for=pull |
| Importing YAML into the wrong project | Objects land next to another team's apps | Check the project selector before Create |
| Listening on port 80 inside the container | Bind fails without root | Listen on 8080 and set the target port |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it mixes console knowledge with the two most common real failures: image pulls and security constraints.

| Question | What a strong answer includes |
|---|---|
| What can you add from the +Add page? | Git import, container images, YAML, JAR upload, catalog items, samples |
| A deployed image shows ImagePullBackOff. Why? | Private registry, missing or unlinked pull secret, wrong tag; check events |
| Why does a Docker Hub image fail on OpenShift? | restricted-v2 SCC, random UID, root owned paths, ports below 1024 |
| How do you fix it properly? | Group 0 permissions with g=u, high port, unprivileged base, not anyuid |
| oc create or oc apply? | apply for anything you will change; server dry run first |

#### A weak answer and a strong one

> If an image does not run on OpenShift, I give the service account the anyuid SCC so it works.

> OpenShift runs pods under restricted-v2 with a random UID, so images that write to root owned paths or bind to port 80 fail. I check the logs for Permission denied, then fix the image: group 0 ownership with g=u permissions and a port like 8080, or an unprivileged base such as nginx-unprivileged. anyuid is a last resort with a written reason. That is how I got a vendor frontend from 140 restarts to zero.

The strong answer explains the cause, gives the secure fix first and shows a real result.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 25 minutes.

- **See the failure:** deploy `docker.io/library/nginx:1.27` with the Container images form and read the pod logs.
- **Fix it:** deploy `docker.io/nginxinc/nginx-unprivileged:1.27` instead, with target port 8080 and a Route, and open the URL.
- **Import YAML:** paste the ConfigMap and CronJob from this lesson with any small public image, then run `oc get cronjob`.
- **Compare with the CLI:** repeat the image deploy with `oc create deployment`, `oc expose deployment` and `oc expose service`.
- **Export:** run `oc get deploy,svc,route -o yaml` and save the output as the start of a Git repo.

---

## 12. Key Takeaways

- The +Add page gathers every way to put a workload into a project, and each creates ordinary objects.
- Pick the option that matches what you were given: Git, an image, YAML, a JAR or a catalog item.
- Private images need a pull secret linked to the pod's service account.
- OpenShift runs containers as a random non root user, so images must allow that and use high ports.
- Use Import YAML or oc apply with a server dry run, and keep the files in Git.
- Next up is **Developer Catalog**, which shows how teams pick ready made services such as databases, Helm charts and operator backed apps from one searchable list.
