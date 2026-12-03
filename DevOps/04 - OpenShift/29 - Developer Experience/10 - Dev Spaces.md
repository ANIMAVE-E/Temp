# Dev Spaces

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dev-spaces

Aadhya led a team of eight Java developers at an insurance company in Chennai, building the claims API that 2,000 agents used every day. In April, twelve new graduates joined at once. Each one needed Java 21, Maven, a PostgreSQL database, the right VPN profile and access to the internal Maven mirror. Setup took about two days per person, so the team lost 24 engineer days before anyone wrote a line of code.

It got worse after onboarding. Three people had different Maven versions, so a build that passed for one failed for another. Then the bank that owned the insurer ran an audit and flagged that customer facing source code sat on 20 laptops, two of them personal machines. Aadhya was given a month to fix both problems. The platform team already ran OpenShift, and they suggested trying OpenShift Dev Spaces.

![Map of this topic. At the top is Dev Spaces. Below it are six parts: what it is, an IDE inside OpenShift. The devfile, the environment as code. How it works, with the operator, the pod and storage. Opening a workspace, one link per repository. Install and configure, the Operator and CheCluster. And interview questions, what they really ask.](../images/openshift-dev-spaces/1796031326145-511664388.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dev Spaces Is

> 💡 **In one line**
> 
> Red Hat OpenShift Dev Spaces runs each developer's full coding environment, the editor, tools, runtimes and helper services, as containers in a pod on OpenShift, so anyone can start coding on a project from a browser in about a minute.

Dev Spaces is Red Hat's supported build of the open source **Eclipse Che** project. You open a link, log in with your OpenShift account, and a **workspace** starts: a pod with an editor such as Microsoft Visual Studio Code (Open Source) running in the browser, plus containers with your JDK, Maven, Node.js or whatever the project needs.

The environment is described in a file called a **devfile** that lives in the Git repository next to the code. Change the devfile, and every developer who opens a new workspace gets the change. Nothing is installed on the laptop, and the source code never leaves the cluster unless someone deliberately downloads it.

---

## 2. Why Teams Move Development Into the Cluster

| Concern | Laptop setup | Dev Spaces workspace |
|---|---|---|
| Onboarding time | Hours to days per person | Open a link, ready in a minute or two |
| Tool versions | Drift between machines | Same images for everyone, defined in Git |
| Where code lives | On every laptop | On a PVC inside the cluster |
| Laptop power needed | High for builds and databases | A browser is enough; the cluster does the work |
| Access to internal services | VPN and firewall rules | Already inside the cluster network |
| Offline work | Works on a plane | Needs a network connection |

Dev Spaces is not for every case. Heavy GPU work, mobile emulators and fully offline work still belong on a local machine. It shines for backend services, onboarding, training labs and regulated code.

---

## 3. How It Works Under the Hood

Three pieces do the work: the Dev Spaces server and dashboard, the **DevWorkspace Operator**, and the workspace pods it creates in each user's namespace.

![Dev Spaces architecture from top to bottom. A browser on a developer laptop or tablet connects to the Dev Spaces gateway, which logs in with OpenShift OAuth. The gateway forwards to the workspace pod in the aadhya-devspaces namespace, highlighted in yellow. The DevWorkspace Operator, shown in black, turns the devfile into that pod. The pod holds an editor container with VS Code in the browser, a tools and database container with JDK, Maven and PostgreSQL, and a PVC, shown in grey, that keeps /projects across restarts.](../images/openshift-dev-spaces/1796031326866-414096053.png)

*Each workspace is an ordinary pod, so normal OpenShift skills apply when you debug it.*

- **Dashboard:** the web page where users create, start, stop and delete workspaces.
- **Gateway:** routes browser traffic to the right workspace and checks the user's OpenShift login.
- **DevWorkspace Operator:** watches DevWorkspace custom resources and creates the pod, services and storage for each one.
- **User namespace:** each user gets a project, by default named `<username>-devspaces`, where their workspaces run under their own permissions.
- **Persistent storage:** the `/projects` folder sits on a PVC, so code and Maven caches survive when a workspace stops.

---

## 4. Installing and Configuring Dev Spaces

A cluster administrator installs the **Red Hat OpenShift Dev Spaces** Operator from OperatorHub, which also brings in the DevWorkspace Operator. The Operator then manages everything through one custom resource called **CheCluster**.

```yaml
apiVersion: org.eclipse.che/v2
kind: CheCluster
metadata:
  name: devspaces
  namespace: openshift-devspaces
spec:
  devEnvironments:
    defaultEditor: che-incubator/che-code/latest
    defaultNamespace:
      template: <username>-devspaces
    maxNumberOfRunningWorkspacesPerUser: 1
    secondsOfInactivityBeforeIdling: 1800
    secondsOfRunBeforeIdling: -1
    storage:
      pvcStrategy: per-user
```

*checluster.yaml: the settings Aadhya's platform team chose. Admins apply this once; developers never touch it.*

- **defaultEditor:** `che-code` is VS Code in the browser; users can pick other editors such as JetBrains IDEs when creating a workspace.
- **defaultNamespace.template:** where workspaces run, one project per user.
- **maxNumberOfRunningWorkspacesPerUser:** one running workspace each keeps cluster memory under control.
- **secondsOfInactivityBeforeIdling:** 1800 seconds stops a workspace after 30 idle minutes; the files stay on the PVC.
- **pvcStrategy: per-user:** one volume per user shared by all their workspaces, which saves storage.

```bash
oc apply -f checluster.yaml
oc get checluster devspaces -n openshift-devspaces -o jsonpath='{.status.chePhase}{"\n"}{.status.cheURL}{"\n"}'
```

*The CheCluster status reports whether Dev Spaces is ready and where users should go.*

```plaintext
checluster.org.eclipse.che/devspaces configured
Active
https://devspaces.apps.ocp.claimsco.in
```

> **Note**
> 
> Workspaces consume real memory. A Java workspace with a database can easily take 3 to 4 GiB. Twenty developers means 60 to 80 GiB of cluster memory during working hours, so plan nodes and quotas before rolling it out.

---

## 5. The Devfile: Your Environment as Code

This is the file Aadhya added to the root of the claims API repository as `devfile.yaml`. It replaced a 14 step setup page on the wiki.

```yaml
schemaVersion: 2.2.2
metadata:
  name: claims-api
components:
  - name: tools
    container:
      image: registry.redhat.io/devspaces/udi-rhel9:latest
      memoryLimit: 3Gi
      cpuLimit: "2"
      mountSources: true
      env:
        - name: SPRING_PROFILES_ACTIVE
          value: dev
        - name: DB_HOST
          value: localhost
      endpoints:
        - name: http
          targetPort: 8080
          exposure: public
          protocol: https
  - name: postgres
    container:
      image: registry.redhat.io/rhel9/postgresql-16:latest
      memoryLimit: 512Mi
      mountSources: false
      env:
        - name: POSTGRESQL_USER
          value: claims
        - name: POSTGRESQL_PASSWORD
          value: devonly
        - name: POSTGRESQL_DATABASE
          value: claims
commands:
  - id: build
    exec:
      component: tools
      commandLine: mvn -q package -DskipTests
      workingDir: ${PROJECT_SOURCE}
      group:
        kind: build
        isDefault: true
  - id: run
    exec:
      component: tools
      commandLine: mvn spring-boot:run
      workingDir: ${PROJECT_SOURCE}
      group:
        kind: run
        isDefault: true
  - id: test
    exec:
      component: tools
      commandLine: mvn test
      workingDir: ${PROJECT_SOURCE}
      group:
        kind: test
```

*devfile.yaml: a tools container, a throwaway PostgreSQL for development, and named build, run and test commands.*

- **schemaVersion:** the devfile specification version; 2.2.x is widely supported by Dev Spaces.
- **tools component:** the Universal Developer Image (UDI), which already has JDK, Maven, Node.js, Python, git and oc. Teams usually pin the tag that matches their Dev Spaces version.
- **mountSources:** mounts the cloned repository at `/projects` inside the container.
- **endpoints:** port 8080 gets a public HTTPS URL, so the developer can test the running API from the browser.
- **postgres component:** a sidecar database reachable on `localhost:5432`, because all containers in a pod share one network. The password is for a disposable dev database only.
- **commands:** appear in the editor as tasks, so *run* and *test* are one click for everyone.

---

## 6. Opening a Workspace

The fastest way in is a **factory link**: the Dev Spaces URL, a `#`, then the Git repository URL. Aadhya pinned this link in the team's README.

```plaintext
https://devspaces.apps.ocp.claimsco.in/#https://git.claimsco.in/claims/claims-api
```

*Anyone with access opens this link, logs in, and gets a workspace built from the devfile in that repository.*

![Workspace start flow in two rows. First row, left to right: click the workspace link containing the Git repository URL, shown in black. The dashboard reads devfile.yaml. A DevWorkspace is created by the operator, highlighted in yellow. Second row: the pod starts and the repository is cloned to /projects. The IDE opens with build and run commands, highlighted in yellow. After 30 idle minutes the workspace is stopped and the files are kept, shown in black.](../images/openshift-dev-spaces/1796031327695-781938687.png)

*From link to editor in about a minute, and back to sleep when nobody is typing.*

Because a workspace is a custom resource, you can also inspect it with `oc`. On Aadhya's cluster the output looked like this; your IDs and host names will differ.

```bash
oc get devworkspaces -n aadhya-devspaces
oc get pods -n aadhya-devspaces
```

```plaintext
NAME         DEVWORKSPACE ID             PHASE     INFO
claims-api   workspace5c1f9a2e7b8d4e01   Running   https://devspaces.apps.ocp.claimsco.in/aadhya/claims-api/3100/
NAME                                         READY   STATUS    RESTARTS   AGE
workspace5c1f9a2e7b8d4e01-6b9d8c7f5d-q8w2x   3/3     Running   0          2m14s
```

The pod shows 3/3: the editor, the tools container and PostgreSQL. Inside the workspace terminal, ordinary commands work as they would on any Linux machine.

```bash
java -version
mvn -q package -DskipTests && ls target/*.jar
```

```plaintext
openjdk version "21.0.5" 2024-10-15 LTS
OpenJDK Runtime Environment (Red_Hat-21.0.5.0.11-1) (build 21.0.5+11-LTS)
OpenJDK 64-Bit Server VM (Red_Hat-21.0.5.0.11-1) (build 21.0.5+11-LTS, mixed mode, sharing)
target/claims-api-2.8.0.jar
```

---

## 7. Aadhya's Onboarding, Done Properly

In July, nine more developers joined. This time the plan fitted on one slide.

1. **Access first:** each new hire was added to the OpenShift group that can log in to Dev Spaces.
2. **One link:** they opened the factory link from the README on their first morning.
3. **Same environment:** the devfile gave everyone the same JDK, Maven and database, so builds behaved the same.
4. **First change:** each person ran the *test* command, fixed a small bug and opened a pull request before lunch.
5. **Audit closed:** source code stayed on cluster volumes, and laptops only held a browser session.

> 💡 **What changed**
> 
> The code and the people were the same. The environment moved from 20 hand built laptops into one devfile in Git, run as pods on OpenShift. Onboarding dropped from two days to under an hour, and the "works on my machine" builds disappeared because there was only one machine definition.

---

## 8. Common Myths

**✅ Pros**

- Reality: the editor is VS Code (Open Source) in the browser, and JetBrains IDEs are an option too.
- Reality: workspaces are pods, so builds use cluster CPU and memory, not the laptop.
- Reality: stopping a workspace keeps /projects on the PVC; only the containers restart.
- Reality: the devfile lives in Git, so environment changes go through pull requests like code.

**❌ Cons**

- Myth: browser IDEs are toys compared with a real desktop editor.
- Myth: a cloud IDE needs a powerful laptop to run well.
- Myth: when a workspace idles, all your uncommitted work is lost.
- Myth: the environment is set up by hand by an admin for each developer.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No memoryLimit in the devfile | Builds get OOMKilled or hog the node | Set memoryLimit for every container |
| Using the latest UDI tag forever | Tools change under the team without warning | Pin a tag and update it in a pull request |
| Allowing many running workspaces per user | Cluster memory runs out by noon | Keep maxNumberOfRunningWorkspacesPerUser at 1 |
| Putting real secrets in the devfile | Passwords end up in Git history | Mount Secrets into workspaces instead |
| Keeping work only in an uncommitted workspace | Deleting the workspace deletes the files | Commit and push often |

---

## 10. Interview Questions on This Topic

Dev Spaces comes up in OpenShift platform interviews and in roles focused on developer experience.

| Question | What a strong answer includes |
|---|---|
| What is Dev Spaces? | Supported Eclipse Che, browser IDE, workspaces as pods, devfile in Git |
| What is a devfile? | YAML that defines containers, endpoints and commands for a workspace |
| How is it installed and configured? | Operator from OperatorHub, CheCluster custom resource, DevWorkspace Operator |
| How do you control cost? | Idling timeouts, one running workspace per user, memory limits, quotas |
| Where does the code live? | On a PVC in the user's namespace; per-user or per-workspace strategy |

#### A weak answer and a strong one

> Dev Spaces is an online VS Code that Red Hat gives with OpenShift.

> Dev Spaces is Red Hat's build of Eclipse Che. The Operator and a CheCluster resource set it up, and the DevWorkspace Operator turns a devfile from the repo into a pod in each user's namespace, with the editor, tool containers and a PVC for /projects. We used it to cut onboarding from two days to under an hour, and we capped cost with a 30 minute idle timeout and one running workspace per user.

The strong answer explains the moving parts, connects them to a real result and shows awareness of cluster cost.

---

## 11. Try This Today

You can try Dev Spaces for free without installing anything, using the Developer Sandbox from the previous lesson.

- **Open it:** log in to the Developer Sandbox and launch Dev Spaces from the Sandbox dashboard.
- **Start a sample:** pick one of the sample projects, such as a Java or Node.js starter, and wait for the editor to load.
- **Explore:** open a terminal and run `java -version` or `node -v`, then run a command from the devfile task list.
- **Make it yours:** fork a small repository, add a `devfile.yaml` like the one above, and open it with a factory link.

---

## 12. Key Takeaways

- Dev Spaces is Red Hat's supported Eclipse Che: a browser IDE where each workspace is a pod on OpenShift.
- A devfile in the repository defines containers, endpoints and commands, so environments are versioned like code.
- Admins install the Operator and tune one CheCluster resource for idling, storage and limits.
- Workspaces keep /projects on a PVC, so stopping them is safe, but deleting them removes the files.
- Plan memory carefully, because every running workspace uses real cluster resources.
- Next up is **Cloud-native development**, which covers how to design apps that make the most of OpenShift once they leave your workspace.
