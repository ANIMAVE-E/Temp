# VM to container

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-to-container

Navya was a platform engineer at a general insurance company in Pune. The claims API, the service that agents and hospitals used to file and track claims, ran on six RHEL 7 virtual machines in the company data centre. Each VM had 4 vCPUs and 8 GB of RAM and sat at about 15% CPU most of the day. Every release meant copying a jar file to six machines with scp and restarting a systemd service one by one. A normal deploy took 45 minutes, and the monthly patch window ate four hours of every second Sunday night.

Then two things landed in the same week. RHEL 7 was long past its maintenance end date, and the virtualisation licence renewal quote came in ₹38 lakh higher than last year. The company already ran newer apps on OpenShift, so moving the claims API became Navya's job. The first attempt went badly. Navya copied the jar into a random Java image, deployed it, and watched the pod crash in a loop because the app tried to write to `/opt/claims/logs` as root. Moving a VM to a container is not copying a file. It is understanding everything the VM was quietly doing.

![Map of this topic. A black header node reads VM to container and points to six parts. Pick the path, keep the VM or rebuild. Inventory the VM, its ports, cron and disks. Containerfile, with a UBI base running as non root. Deploy it as pods with a Service and a Route. Cut over safely, Navya's claims API move. And interview questions, what they really ask.](../images/openshift-vm-to-container/1796022590874-976454911.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM to Container Really Means

> 💡 **In one line**
> 
> VM to container is the process of taking an application that runs on a full virtual machine, finding every job that VM does for it, and rebuilding the application as a container image whose runtime needs (config, secrets, storage, networking, schedules) are described as OpenShift objects instead of living inside one long lived server.

A VM bundles a kernel, a full operating system, an init system, cron, local disks, a fixed IP and often a few things someone set up by hand years ago. A container carries only the app and its libraries, shares the node's kernel, starts in seconds and is replaced rather than patched in place.

So the move has two halves: the **image**, built on a supported base like Red Hat Universal Base Image (UBI), and the **platform wiring**, where everything the VM gave the app for free comes from OpenShift objects instead.

> The jar is the easy part. The hard part is the twenty things the VM was doing that nobody listed.

---

## 2. Rehost, Replatform or Rebuild: Picking the Path

Not every VM should become a container straight away. OpenShift gives you two landing spots, and the right one depends on whether the team can change the app.

![Decision flow from top to bottom. A black node, workload on a VM with its app, OS, disks and cron, leads to a yellow question: can the team change it, meaning code, build and config. If no, or not yet, the path goes to rehost as a VM with OpenShift Virtualization, and then to the Migration Toolkit for Virtualization, which imports disks from vSphere. If yes, the path goes to a yellow node, rebuild as a container with an image plus Kubernetes objects, and then to a black outcome node, pods behind a Route with rolling deploys and autoscaling. A dotted arrow from the Migration Toolkit node back to the rebuild node says later, piece by piece.](../images/openshift-vm-to-container/1796022591692-507809510.png)

*Rehosting buys time. Rebuilding as a container is where the real gains are.*

|  | Rehost with OpenShift Virtualization | Rebuild as a container |
|---|---|---|
| What runs | The same VM disk, as a KubeVirt VM inside a pod | A new image with only the app and its libraries |
| Tool that helps | Migration Toolkit for Virtualization (MTV) | Migration Toolkit for Applications (MTA) for code analysis |
| Code changes | None | Usually small: config paths, logging, health checks |
| Patching | Still patch the guest OS yourself | Rebuild the image on a new base and roll it out |
| Start time | Minutes, like any VM boot | Seconds |
| Good fit | Vendor apps, old Windows apps, no source code | Apps your team builds and owns |

Navya's claims API was a Spring Boot jar the team built every sprint, with full source code in Git. That made it a clear rebuild candidate. Two vendor VMs with no source code went to OpenShift Virtualization instead.

---

## 3. Step One: Inventory the VM

Before writing a Containerfile, write down what the VM actually does. The outputs below are from one of Navya's RHEL 7 claims VMs; yours will differ.

#### Which services are running?

```bash
systemctl list-units --type=service --state=running --no-pager | grep -v -E 'systemd|dbus|sshd'
```

*Hide the standard system services so the app specific ones stand out.*

```plaintext
  UNIT                 LOAD   ACTIVE SUB     DESCRIPTION
  chronyd.service      loaded active running NTP client/server
  claims-api.service   loaded active running Claims API
  crond.service        loaded active running Command Scheduler
  filebeat.service     loaded active running Filebeat ships logs to Elasticsearch
  rsyslog.service      loaded active running System Logging Service
```

#### How is the app started?

```bash
systemctl cat claims-api.service
```

```plaintext
# /etc/systemd/system/claims-api.service
[Unit]
Description=Claims API
After=network.target

[Service]
User=claims
EnvironmentFile=/etc/claims/claims.env
ExecStart=/usr/bin/java -Xmx2g -jar /opt/claims/claims-api.jar --spring.config.additional-location=/etc/claims/
Restart=always

[Install]
WantedBy=multi-user.target
```

This one file gives the start command, memory setting, user, config folder and secrets file. OpenShift restarts failed containers itself, so `Restart=always` comes for free.

#### Which ports does it listen on?

```bash
sudo ss -tlnp
```

```plaintext
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      128          0.0.0.0:22         0.0.0.0:*     users:(("sshd",pid=1104,fd=3))
LISTEN 0      100        127.0.0.1:25         0.0.0.0:*     users:(("master",pid=1387,fd=13))
LISTEN 0      100                *:8080             *:*     users:(("java",pid=2211,fd=41))
```

#### Scheduled jobs and disks

```bash
sudo crontab -l -u claims
df -h /opt/claims /data/uploads
```

```plaintext
30 1 * * * find /data/uploads/tmp -type f -mtime +2 -delete
Filesystem                 Size  Used Avail Use% Mounted on
/dev/mapper/rhel-root       40G  9.2G   31G  23% /
10.20.4.15:/exports/claims 200G   61G  140G  31% /data/uploads
```

The full list: one Java process on port 8080, a config folder, an env file with passwords, a nightly cleanup, a 61 GB NFS share of claim documents and Filebeat shipping logs. Postfix on port 25 only carried local cron mail and could go.

---

## 4. Mapping VM Pieces to OpenShift Objects

Every line of the inventory gets a new home. This table is the heart of the move.

| On the VM | On OpenShift | Why |
|---|---|---|
| systemd unit with Restart=always | Deployment with replicas and probes | OpenShift keeps the desired number of pods running |
| /etc/claims/application.yml | ConfigMap mounted at /config | Config changes without rebuilding the image |
| /etc/claims/claims.env with passwords | Secret loaded with envFrom | Passwords stay out of the image and Git |
| NFS mount at /data/uploads | PersistentVolumeClaim | Data outlives any single pod |
| Fixed IP 10.20.4.31 on port 8080 | Service plus Route | Stable name inside the cluster and a URL outside |
| crontab entry | CronJob | Runs on schedule as its own short lived pod |
| Log files plus Filebeat | Logs to stdout, cluster logging collects them | No log files filling a disk |
| Runs as user claims | Runs as a random UID under restricted-v2 SCC | OpenShift does not let normal pods pick their user |

> **Note**
> 
> That last row caused Navya's first crash. By default OpenShift runs every container with an arbitrary user ID from the project's range and group 0. Any folder the app writes to must be writable by group 0, and the app must never need root. Design for this from the start.

---

## 5. Writing the Containerfile

Navya picked the UBI OpenJDK 17 runtime image. It is freely redistributable, regularly patched and runs Java as a non root user. Its start script runs the jar it finds in `/deployments`.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-17-runtime:1.20
COPY --chown=185:0 target/claims-api.jar /deployments/claims-api.jar
ENV JAVA_OPTS_APPEND="-Dspring.config.additional-location=file:/config/"
EXPOSE 8080
USER 185
```

*Pin the base tag, copy only the jar, point Spring at the mounted config folder and stay non root.*

- **FROM with a pinned tag:** a fixed version, bumped on purpose when a new UBI release ships.
- **COPY --chown=185:0:** user 185 owns the file and group 0 can read it, which keeps it working under the random UID.
- **JAVA_OPTS_APPEND:** adds options to the JVM the start script launches. The old `-Xmx2g` is gone because the image sizes the heap from the container memory limit.
- **No log folder:** the app now logs to the console only, so nothing needs to be writable.

The build ran inside OpenShift with a binary BuildConfig, so no one needed Docker on a laptop.

```bash
oc new-project claims
oc new-build --name=claims-api --binary --strategy=docker
oc start-build claims-api --from-dir=. --follow
```

*Create a Docker strategy build that takes the local folder as input, then stream the build log.*

```plaintext
Uploading directory "." as binary input for the build ...
build.build.openshift.io/claims-api-1 started
STEP 1/7: FROM registry.access.redhat.com/ubi9/openjdk-17-runtime:1.20
STEP 2/7: COPY --chown=185:0 target/claims-api.jar /deployments/claims-api.jar
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/claims/claims-api@sha256:4be1c0a9...
Push successful
```

OpenShift adds its own env and label steps, so the count is higher than the five lines in the file. Navya then ran `oc tag claims-api:latest claims-api:1.4.0` so the Deployment points at a fixed version.

---

## 6. Deploying on OpenShift

The Deployment, Service and Route replace the systemd unit, the fixed IP and the hardware load balancer entry.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  labels:
    app: claims-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: image-registry.openshift-image-registry.svc:5000/claims/claims-api:1.4.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: claims-db
          resources:
            requests:
              cpu: 250m
              memory: 768Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /actuator/health/liveness
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 20
          volumeMounts:
            - name: config
              mountPath: /config
            - name: uploads
              mountPath: /data/uploads
      volumes:
        - name: config
          configMap:
            name: claims-config
        - name: uploads
          persistentVolumeClaim:
            claimName: claims-uploads
---
apiVersion: v1
kind: Service
metadata:
  name: claims-api
spec:
  selector:
    app: claims-api
  ports:
    - port: 8080
      targetPort: 8080
---
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: claims-api
spec:
  to:
    kind: Service
    name: claims-api
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*The readiness probe keeps traffic away from a pod until Spring Boot is ready. The memory limit replaces -Xmx2g.*

The NFS export became a PersistentVolume, claimed as `claims-uploads` with `ReadWriteMany` so all three pods can use it. The cron entry became a CronJob on the same claim.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: purge-temp-uploads
spec:
  schedule: "30 1 * * *"
  timeZone: Asia/Kolkata
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: purge
              image: registry.access.redhat.com/ubi9/ubi-minimal:9.5
              command: ["find", "/data/uploads/tmp", "-type", "f", "-mtime", "+2", "-delete"]
              volumeMounts:
                - name: uploads
                  mountPath: /data/uploads
          volumes:
            - name: uploads
              persistentVolumeClaim:
                claimName: claims-uploads
```

*The same find command as the old crontab, now in its own pod at 1:30 AM India time.*

```bash
oc create configmap claims-config --from-file=application.yml
oc create secret generic claims-db --from-env-file=claims.env
oc apply -f claims-api.yaml -f purge-cron.yaml
oc get pods,route
```

```plaintext
NAME                              READY   STATUS      RESTARTS   AGE
pod/claims-api-1-build            0/1     Completed   0          9m
pod/claims-api-7d9f8c6b54-4kxqz   1/1     Running     0          71s
pod/claims-api-7d9f8c6b54-gp2wt   1/1     Running     0          71s
pod/claims-api-7d9f8c6b54-vn8hd   1/1     Running     0          71s

NAME                                  HOST/PORT                                    PATH   SERVICES     PORT   TERMINATION     WILDCARD
route.route.openshift.io/claims-api   claims-api-claims.apps.ocp.insure.internal          claims-api   8080   edge/Redirect   None
```

---

## 7. The Cutover Plan

Navya did not switch everything in one night. The old VMs kept running while the pods proved themselves.

![Migration flow in two rows. Top row from left to right: inventory the VM with ss, systemctl and crontab. Map each piece to an OpenShift object, highlighted in yellow. Write the Containerfile with a UBI base running as non root. An arrow leads down to the second row: build and deploy next to the old VM. Shift traffic at 10, 50, then 100 percent, highlighted in yellow. Finally a black node, switch the VM off and delete it after two weeks.](../images/openshift-vm-to-container/1796022592373-213877953.png)

*Run old and new side by side, move traffic in steps and keep a way back.*

1. **Deploy beside the VMs:** same database and NFS share, so both sides see the same data.
2. **Test through the Route:** QA runs the claims regression suite on the new URL.
3. **Shift 10% of traffic:** the F5 load balancer gets the Route as a new pool member with a low weight.
4. **Watch for a day:** error rate, p95 latency and pod restarts.
5. **Go to 50%, then 100%:** one step per day, VMs still in the pool.
6. **Switch the VMs off:** shut them down but keep the disks for two weeks before deleting them.

> 💡 **What changed**
> 
> The code barely changed: a logging setting and a config path. Restarts, addresses, config, secrets, schedules and storage moved out of a hand built server into objects anyone can read in Git.

The payoff came in the first month. Six VMs with 48 GB of RAM between them became three pods requesting 768 MiB each. A release became a four minute rolling update with zero downtime. The Sunday patch window disappeared, because patching now meant rebuilding on a newer UBI tag on a Tuesday afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: most VM apps need small changes like console logging, config paths and health checks, not a rewrite.
- Reality: OpenShift Virtualization lets apps that cannot change yet run on the same platform as VMs.
- Reality: containers share the node kernel, so you patch by rebuilding images on a fresh base.
- Reality: state can stay, on a PersistentVolumeClaim or an external database.

**❌ Cons**

- Myth: moving to containers means rewriting the app as microservices.
- Myth: if an app cannot be containerised, it cannot move to OpenShift at all.
- Myth: you SSH into containers and run yum update like on a VM.
- Myth: only stateless apps can leave their VMs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming the app runs as root | Pod crashes with permission denied under restricted-v2 | Use a non root base and make writable paths group 0 |
| Writing logs to files inside the container | Logs vanish with the pod or fill ephemeral storage | Log to stdout and let cluster logging collect it |
| Baking passwords into the image | Anyone who pulls the image sees them | Use a Secret and load it as env or a file |
| Keeping the old -Xmx2g with a 1 GiB limit | The JVM grows past the limit and gets OOMKilled | Let the image size the heap from the limit |
| Forgetting the cron jobs | Temp files pile up for weeks before anyone notices | Read every crontab and turn each line into a CronJob |
| Deleting the VM on cutover night | No way back if a hidden dependency breaks | Shift traffic in steps and keep the VM for a while |

---

## 10. Interview Questions on This Topic

This comes up often in platform roles at banks, insurers and telecoms with big VM estates.

| Question | What a strong answer includes |
|---|---|
| How do you move a VM app to a container? | Inventory, map to objects, Containerfile, deploy beside, shift traffic, keep a rollback |
| What do you check on the VM first? | systemd units, listening ports, cron, mounts, config and secret files, run as user |
| When would you not containerise? | No source code, vendor support limits, use OpenShift Virtualization with MTV |
| Why does a container crash on OpenShift but run on Docker? | Random UID under restricted-v2 SCC, paths not writable by group 0, or ports below 1024 |
| Where does VM state go? | PersistentVolumeClaim, external database or object storage, never the container filesystem |

#### A weak answer and a strong one

> I would put the jar in a Docker image and deploy it on OpenShift.

> I start with an inventory of the VM: systemctl cat for the start command, ss for ports, crontab and df for jobs and mounts. Each item maps to an object: Deployment, ConfigMap, Secret, PVC, CronJob, Service and Route. I build on a UBI base as non root because restricted-v2 assigns a random UID. Then I deploy next to the VM and move traffic in steps. On our claims API that took deploys from 45 minutes to 4.

---

## 11. Try This Today

You can practise the whole move for free in about an hour.

- **Get a VM:** on a Mac run `multipass launch --name oldvm` (WSL on Windows) and run a small Flask app there as a systemd service on port 8080.
- **Inventory it:** run `systemctl cat`, `ss -tlnp`, `crontab -l` and `df -h` and fill in the mapping table from section 4.
- **Containerise:** write a Containerfile on `registry.access.redhat.com/ubi9/python-312` and build it with `podman build`.
- **Deploy:** sign up for the free Developer Sandbox for Red Hat OpenShift, push your code to GitHub and run `oc new-app` on the repo, then add a ConfigMap and a Route.
- **Break it on purpose:** write to a root owned folder, watch the permission error, then fix it with group 0 permissions.

---

## 12. Key Takeaways

- VM to container means rebuilding the app as an image and moving every job the VM did into OpenShift objects.
- Rebuild apps you own as containers; rehost the rest with OpenShift Virtualization and the Migration Toolkit for Virtualization.
- Inventory first: systemd units, ports, cron, mounts, config and secrets.
- Design for the random UID under restricted-v2: non root, group 0 writable paths, logs to stdout.
- Cut over in steps with the VM still available, then retire it.
- Next up is **Application assessment**, which shows how to score a whole portfolio of apps and decide which ones to move first.
