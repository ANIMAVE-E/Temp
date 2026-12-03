# Legacy application migration

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-legacy-application-migration

Shaurya was a platform lead at a non banking finance company in Chennai that gave gold loans and two wheeler loans through 600 branches. Its applications lived in a rented data centre: 42 of them, built over fifteen years. There were WebLogic 12c EAR files, a few JBoss EAP 6 apps, many plain Tomcat WAR apps, some .NET Framework services on Windows Server, and a reporting tool nobody fully understood. The data centre lease ended in nine months, and the WebLogic licence renewal alone was quoted at about ₹1.8 crore.

Management had already bought an OpenShift cluster and wanted everything on it before the lease ended. The first plan on the whiteboard said "containerise all 42 apps". Within a week Shaurya found apps with hard coded IP addresses, a loan calculator that wrote PDFs to a Windows share, and one app whose source code was lost. Treating all 42 the same way would fail. What Shaurya needed was a way to decide, app by app, what to do, and that is what this lesson is about.

![Map of this topic. At the top is Legacy application migration in a black box. Below it, inside a dashed box, are six parts: pick a strategy, rehost, replatform or refactor. Move a Tomcat app as a container on OpenShift. Inventory and assess, what you really have. Shaurya's data centre, 42 apps in 9 months. Analyse with MTA to find blockers early. And interview questions, what they really ask.](../images/openshift-legacy-application-migration/1796022864532-54666376.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Legacy Application Migration Means

> 💡 **In one line**
> 
> Legacy application migration is the planned move of older applications, often Java EE, Tomcat or Windows apps running on VMs or physical servers, onto a modern platform like OpenShift, choosing for each app whether to move it as is, change its runtime, rewrite parts of it, keep it as a VM or switch it off.

"Legacy" does not mean bad. These apps usually earn the money. What makes them legacy is that they depend on things that are expensive or hard to keep: an old app server, a fixed server, a manual release process, or knowledge in one person's head.

The most useful idea here is that migration is a portfolio decision, not one technical task. A good team spends real time on assessment before moving anything.

---

## 2. The Migration Strategies

The cloud industry describes the options as the "R" strategies. Teams differ on the exact list, but these six cover almost every case you will meet on OpenShift.

| Strategy | What you do | Typical legacy example |
|---|---|---|
| Rehost | Move the app as it is into a container or a VM | A Tomcat 9 WAR packaged on a Tomcat image |
| Replatform | Change the runtime, keep the code mostly the same | WebLogic EAR moved to JBoss EAP |
| Refactor | Change code to suit the cloud, often a new framework | Old Java EE service rewritten on Quarkus or Spring Boot |
| Repurchase | Replace with a SaaS or bought product | Home made HR tool replaced by a SaaS HRMS |
| Retain | Keep it where it is for now, revisit later | Mainframe batch jobs |
| Retire | Switch it off after archiving its data | Reports that nobody has opened in a year |

For apps that must move but cannot be containerised yet, OpenShift offers a middle path: **OpenShift Virtualization** runs VMs as Kubernetes objects on the same cluster, and the **Migration Toolkit for Virtualization** moves VMs in from platforms such as VMware vSphere.

---

## 3. Inventory and Assessment

Before any tool runs, write down what you have. Shaurya's team built a sheet with one row per app and these columns, and spent two weeks filling it with app owners.

- **Business owner and users:** who complains if it breaks, and how many people use it daily.
- **Stack:** language, framework, app server and version, OS.
- **State:** databases, file shares, local files, sessions, queues.
- **Integrations:** hard coded IPs, SFTP drops, LDAP, SMTP, licence servers.
- **Source and build:** is the source in Git, can it still be built, who knows it.
- **Business value:** revenue critical, internal only, or unused.

![Decision flow for each app, from top to bottom. App inventory with owner, stack, users and data. Then MTA analysis giving issues and effort. Then decide per app by value, effort and risk, highlighted in yellow. Three outcomes: if it fits a container, a container on OpenShift by rehost or replatform, shown in black. If it cannot be containerised yet, a VM on OpenShift using OpenShift Virtualization. If nobody uses it, retire it by archiving the data and switching it off, shown in grey.](../images/openshift-legacy-application-migration/1796022865472-508895652.png)

*Every app gets its own decision. Containers are the goal, not a rule.*

That sheet alone found six apps with almost no users. Retiring them removed 14% of the work before migration started.

---

## 4. Analysing Java Apps with MTA

For Java apps, Red Hat's **Migration Toolkit for Applications** (MTA, based on the open source Konveyor project) scans source code or binaries such as WAR and EAR files. It uses rules to flag things that will block a move to a target, such as vendor specific APIs, hard coded file paths, or a missing `javax` to `jakarta` change. It has a web UI for many apps, an IDE plugin and a CLI.

```bash
mta-cli analyze --input ./apps/loanportal.war --output ./reports/loanportal --target cloud-readiness --target openjdk17
ls ./reports/loanportal
```

*`--target cloud-readiness` checks for things that break in containers. You can add more targets, such as a JBoss EAP or Quarkus version. Flags can change between MTA releases, so check `mta-cli analyze --help` on your version.*

The output folder looks similar to this. Open `static-report/index.html` in a browser.

```plaintext
analysis.log  dependencies.yaml  output.yaml  static-report
```

The report groups issues as mandatory, optional or potential and gives each an effort estimate. For the loan portal, the mandatory items were a log file written to `C:\loanportal\logs`, a JDBC URL in a properties file inside the WAR, and session data stored in memory. None of them needed a rewrite.

> **Note**
> 
> MTA finds code level problems. It cannot tell you that an app sends a file to a partner's SFTP server every night at 2 AM from a fixed IP that the partner has whitelisted. Only the inventory and the app owners can. Ask about network allow lists early, because changing them can take weeks.

---

## 5. Rehosting a Tomcat App on OpenShift

The loan portal was a Tomcat 9 WAR, so Shaurya chose rehost. Tomcat 10 and later moved to the `jakarta` package names, so a WAR built for Tomcat 9 should stay on a Tomcat 9 image until the code is updated.

```dockerfile
FROM docker.io/library/tomcat:9.0-jre17
RUN chgrp -R 0 /usr/local/tomcat && chmod -R g=u /usr/local/tomcat
COPY --chown=1001:0 loanportal.war /usr/local/tomcat/webapps/ROOT.war
ENV CATALINA_OPTS="-XX:MaxRAMPercentage=75.0"
USER 1001
EXPOSE 8080
```

*OpenShift runs containers as a random user ID that belongs to group 0. Giving group 0 the same rights as the owner lets Tomcat write to its logs, work and temp folders under that random ID.*

The database URL and password moved out of the WAR into a Secret, which the app now reads from environment variables.

```bash
oc new-project loans
oc create secret generic loanportal-db --from-literal=DB_URL='jdbc:postgresql://loans-db.loans.svc:5432/loans' --from-literal=DB_USER=loanportal --from-literal=DB_PASSWORD='change-me'
oc new-build --strategy docker --binary --name loanportal
oc start-build loanportal --from-dir=. --follow
```

*In a real setup the password comes from a vault or an external secrets tool, not from a command typed in a terminal.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loanportal
spec:
  replicas: 2
  selector:
    matchLabels:
      app: loanportal
  template:
    metadata:
      labels:
        app: loanportal
    spec:
      containers:
        - name: loanportal
          image: image-registry.openshift-image-registry.svc:5000/loans/loanportal:3.4.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: loanportal-db
          resources:
            requests:
              cpu: 250m
              memory: 768Mi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /health.jsp
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
```

*`envFrom` turns every key in the Secret into an environment variable. The readiness probe hits a small JSP the team added so traffic waits until the app is really up.*

```bash
oc apply -f deployment.yaml
oc expose deployment loanportal --port=8080
oc create route edge loanportal --service=loanportal --hostname=loans.apps.prod.example.in
oc get pods -l app=loanportal
```

On the cluster the pods came up like this; names and ages will differ.

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
loanportal-5c7d9f6b8d-hx2mq   1/1     Running   0          94s
loanportal-5c7d9f6b8d-r8kzn   1/1     Running   0          94s
```

---

## 6. Running the Migration in Waves

Moving 42 apps at once is a recipe for a bad month. Shaurya ran the work in waves, with a pilot first.

![Migration in waves, shown in two rows. First row: assess with the inventory and MTA, then a pilot with one low risk app, highlighted in yellow, then plan waves of 5 to 8 apps each. Second row: migrate a wave by building, deploying and testing, then a parallel run with old and new side by side, then cut over by switching DNS and retiring the VMs, shown in black.](../images/openshift-legacy-application-migration/1796022866399-997643404.png)

*Each wave reuses what the pilot taught the team.*

1. **Pilot:** pick one app that matters but is not critical, such as the internal branch directory, and move it end to end.
2. **Template:** turn the pilot into a reusable Containerfile, pipeline and Deployment template.
3. **Group the waves:** put apps that share a database or integration in the same wave.
4. **Parallel run:** keep the old VM running and compare results for a few days.
5. **Cut over:** change DNS or the load balancer, watch errors, keep the VM stopped but available for a rollback window.
6. **Decommission:** delete the VM, cancel its licence, and update the inventory.

---

## 7. Shaurya's Data Centre, Moved Properly

Here is how the 42 apps ended up when the lease ran out, with three weeks to spare.

| Outcome | Apps | What happened |
|---|---|---|
| Rehost in containers | 19 | Tomcat and simple Java apps on community or Red Hat base images |
| Replatform | 8 | WebLogic EARs moved to JBoss EAP on OpenShift after MTA fixes |
| VM on OpenShift Virtualization | 5 | .NET Framework services and the mystery reporting tool |
| Retain on premises | 4 | Apps tied to branch hardware, moved to a smaller colocation rack |
| Retire | 6 | No users in a year; data archived to object storage |

The WebLogic licence was not renewed. Release time for the rehosted apps dropped from a two hour weekend window to a 12 minute rolling update. The five VMs now run on the same OpenShift cluster, which sets up the next step: turning them into containers over time.

> 💡 **What changed**
> 
> The team stopped asking "how do we containerise everything?" and started asking "what is the right move for this app?" That one question turned an impossible nine month plan into a series of small, boring, successful waves.

---

## 8. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: many legacy apps move well with small changes to config, logs and sessions.
- Reality: some apps are better as VMs on OpenShift Virtualization for now.
- Reality: retiring unused apps is often the fastest win of the whole project.
- Reality: assessment tools speed things up, but app owners know the hidden integrations.

**❌ Cons**

- Myth: legacy apps must be rewritten before they can run on OpenShift.
- Myth: everything on OpenShift has to be a container.
- Myth: every existing app deserves to be migrated.
- Myth: a scanning tool alone can plan the migration.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the inventory | Hidden integrations break on cut over day | Interview app owners and list every dependency |
| Starting with the most critical app | The team learns on the riskiest system | Pilot with a useful but low risk app |
| Upgrading Tomcat or Java during the move | javax to jakarta errors look like migration bugs | Move first on the same major versions, upgrade later |
| Assuming the container runs as root | Permission errors on log and temp folders | Make folders group 0 writable and run as non root |
| Deleting VMs right after cut over | No quick rollback when a monthly job fails | Keep them stopped for a rollback window |

---

## 9. Interview Questions on This Topic

Banks, insurers and large IT services firms ask these often, because most of their OpenShift work is moving existing apps.

| Question | What a strong answer includes |
|---|---|
| How would you plan migrating 40 legacy apps? | Inventory, assessment, per app strategy, pilot, waves, parallel run |
| Rehost vs replatform vs refactor? | Same code and runtime, new runtime, or code changes, with an example of each |
| What does MTA do? | Rule based analysis of Java apps for a target, with issues and effort |
| An app cannot be containerised. Now what? | OpenShift Virtualization, Migration Toolkit for Virtualization, retain or retire |
| Why do legacy containers fail on OpenShift? | Running as root, fixed UIDs, local files, writable folders, hard coded IPs |

#### A weak answer and a strong one

> I would put every application in a Docker container and deploy it on OpenShift.

> I would start with an inventory of owners, stacks, state and integrations, run MTA on the Java apps, and then choose per app: rehost simple Tomcat apps, replatform WebLogic apps to JBoss EAP, run the ones that cannot move yet as VMs on OpenShift Virtualization, and retire unused ones. Then a pilot, waves of related apps, a parallel run and a rollback window before deleting anything.

The strong answer shows judgement. It treats each app differently and plans for things going wrong, which is exactly what a hiring manager wants to see.

---

## 10. Try This Today

You can practise the core loop for free in about an hour.

- **Get a legacy WAR:** download the sample WAR from the Apache Tomcat documentation, or build any old servlet app you have.
- **Analyse it:** install the Konveyor `kantra` CLI, which is free and open source, and run `kantra analyze --input sample.war --output report --target cloud-readiness`. Read the static report.
- **Rehost it:** build the Tomcat Containerfile from section 5 with Podman and run it with `podman run --user 123456:0 -p 8080:8080` to test a random UID like OpenShift uses.
- **Deploy it:** push it to the free Red Hat Developer Sandbox with a binary build and a Route.

---

## 11. Key Takeaways

- Legacy migration is a portfolio decision; each app gets its own strategy.
- Rehost, replatform, refactor, repurchase, retain and retire cover almost every case.
- A good inventory and MTA analysis find blockers before they become outages.
- Legacy containers on OpenShift need non root, group 0 writable folders and external config.
- Pilot first, then move in waves with a parallel run and a rollback window.
- Next up is **VM to container**, which shows how to take an app that runs on a virtual machine today and turn it step by step into a container image.
