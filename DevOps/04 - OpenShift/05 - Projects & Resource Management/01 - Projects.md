# Projects

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-projects

Dev was a platform engineer at an edtech company in Noida. The company ran its live class platform on OpenShift, and for the first year every team deployed into one shared project called `edtech-apps`. Three teams, 45 deployments, one big bucket. It felt simple, and nobody had time to change it.

Then on a Tuesday evening a developer on the quiz team cleaned up an old test. The command was `oc delete deployment,service -l app=web`. The quiz team had used the label `app=web` for a test frontend. So had the live class team, for the production page 18,000 students were using at that moment. Both were deleted in one go. The live class page was down for 22 minutes while Dev found the YAML and redeployed it, and the support inbox got 600 emails.

The developer had not done anything unusual. The command did exactly what it said, in a project where everyone could touch everything. The real problem was the shape of the cluster. Dev's fix started with the most basic OpenShift object of all: the project.

![Map of this topic. A black header node reads Projects and points to six parts. What a project is, a namespace plus more. Creating one, with oc new-project. Switching projects, with oc projects and oc project. What is inside, roles, accounts and a UID range. Who can create, self provisioners. And interview questions, what they really ask.](../images/openshift-projects/1796027037905-347935789.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Project Is

> 💡 **In one line**
> 
> An OpenShift project is a Kubernetes namespace with extra metadata and default access rules added, giving a team its own space in the cluster for names, permissions, quotas and security settings.

Every pod, deployment, service, route, config map and secret you create lives in exactly one project. Names only need to be unique inside a project, so two teams can both have a deployment called `web` without clashing. Access is granted per project, so a developer can be an admin in `quiz-dev` and only a viewer in `live-class-prod`.

The API type is `Project` in the `project.openshift.io/v1` group. Behind every project there is a namespace with the same name. When you run `oc get project live-class-dev` and `oc get namespace live-class-dev`, you are looking at the same thing through two different APIs.

> In daily OpenShift work, "which project are you in?" is the first question to ask before anyone runs a delete.

---

## 2. What OpenShift Adds on Top of a Namespace

A plain namespace is only a name. A project brings a few extra things that make it ready for a team the moment it exists.

| Feature | Plain namespace | OpenShift project |
|---|---|---|
| Display name and description | Not built in | openshift.io/display-name and openshift.io/description annotations |
| Who asked for it | Not recorded | openshift.io/requester annotation |
| Creator access | Creator gets nothing by default | Requester gets the admin role through a RoleBinding |
| Self service creation | Needs cluster level create rights | Any user with the self-provisioner role can request one |
| Listing | Needs permission to list all namespaces | oc get projects shows only projects you can access |
| Security defaults | Pod Security labels only | Unique UID range, SELinux labels and supplemental groups |

The listing difference matters more than it looks. A developer cannot normally run `oc get namespaces` across the cluster, but can run `oc get projects` and see just their own projects. That one API makes self service possible on a shared cluster.

![Steps in creating a project, in two rows. First row: oc new-project sends a ProjectRequest. An access check asks whether the user has the self-provisioner role. The project template is applied, default or custom. Second row: a namespace is created with its name and requester. An admin binding is created for the requester. Finally controllers add service accounts and a UID range.](../images/openshift-projects/1796027039350-430585201.png)

*One command, several objects. The project is ready to use when the command returns.*

---

## 3. Creating a Project

Developers create projects with `oc new-project`. The name must be a valid DNS label: lowercase letters, numbers and dashes, at most 63 characters.

```bash
oc new-project live-class-dev \
  --display-name="Live Class Dev" \
  --description="Live class service, dev environment"
```

*The display name shows in the web console. The description tells others what the project is for.*

On an OpenShift 4.18 cluster the output looks like this; your server URL will differ.

```plaintext
Now using project "live-class-dev" on server "https://api.ocp4.example.in:6443".

You can add applications to this project with the 'new-app' command. For example, try:

    oc new-app rails-postgresql-example

to build a new example application in Ruby.
```

Notice the first line. `oc new-project` also switches you into the new project, so the next command runs there. The same request can be written as YAML, which is handy for scripts:

```yaml
apiVersion: project.openshift.io/v1
kind: ProjectRequest
metadata:
  name: live-class-dev
displayName: Live Class Dev
description: Live class service, dev environment
```

*Create it with `oc create -f project-request.yaml`. A ProjectRequest can only be created, not applied or edited later.*

> **Note**
> 
> Names starting with openshift- and kube- are reserved for the platform, and ordinary users cannot request them. Keep a simple pattern such as team-app-environment so names sort well and explain themselves.

---

## 4. Moving Between Projects

Most `oc` commands act on your current project unless you pass `-n`. These commands tell you where you are and move you around.

```bash
oc projects
oc project live-class-prod
oc project -q
```

```plaintext
You have access to the following projects and can switch between them with 'oc project <projectname>':

    live-class-dev - Live Class Dev
  * live-class-prod - Live Class Prod
    quiz-dev - Quiz Dev

Using project "live-class-prod" on server "https://api.ocp4.example.in:6443".
Now using project "live-class-prod" on server "https://api.ocp4.example.in:6443".
live-class-prod
```

| Command | What it does |
|---|---|
| oc projects | Lists projects you can access and marks the current one with * |
| oc project NAME | Switches your current project, saved in your kubeconfig context |
| oc project -q | Prints only the current project name, useful in scripts |
| oc get projects | Lists projects as a table with display name and status |
| oc describe project NAME | Shows annotations, quota, limit ranges and node selector |
| oc delete project NAME | Deletes the project and every object inside it |

---

## 5. What Is Inside a Brand New Project

A project is not empty when it is created. Run these straight after `oc new-project`:

```bash
oc get serviceaccounts -n live-class-dev
oc get rolebindings -n live-class-dev
```

On an OpenShift 4.18 cluster with the internal registry and builds enabled, the output looks like this. Clusters with those features turned off can show fewer entries.

```plaintext
NAME       SECRETS   AGE
builder    1         40s
default    1         40s
deployer   1         40s

NAME                    ROLE                                   AGE
admin                   ClusterRole/admin                      40s
system:deployers        ClusterRole/system:deployer            40s
system:image-builders   ClusterRole/system:image-builder       40s
system:image-pullers    ClusterRole/system:image-puller        40s
```

- **builder:** the service account build pods use to push images to the internal registry.
- **deployer:** used by DeploymentConfig rollouts; Deployments do not need it.
- **default:** used by any pod that does not name a service account.
- **admin binding:** gives the person who requested the project full control inside it, including granting roles to teammates.

The project object itself carries the security settings. `oc get project live-class-dev -o yaml` shows annotations like these:

```plaintext
metadata:
  annotations:
    openshift.io/description: Live class service, dev environment
    openshift.io/display-name: Live Class Dev
    openshift.io/requester: dev.k
    openshift.io/sa.scc.mcs: s0:c27,c19
    openshift.io/sa.scc.supplemental-groups: 1000740000/10000
    openshift.io/sa.scc.uid-range: 1000740000/10000
status:
  phase: Active
```

The `uid-range` annotation is why pods in OpenShift run as a high, random looking user ID. The default `restricted-v2` SCC picks a UID from this range, so containers in different projects never share a user ID or SELinux category.

---

## 6. Who Can Create Projects

By default every authenticated user can create projects, through a cluster role binding called `self-provisioners` that grants the `self-provisioner` role to the group `system:authenticated:oauth`. Many companies switch this off on production clusters and let only the platform team create projects.

![Decision flow in two rows. First row: a developer needs a new project. Do they have the self-provisioner role? If yes, they run oc new-project. Second row: if no, they raise a request. An admin runs oc adm new-project. The project is ready and the team gets admin.](../images/openshift-projects/1796027040319-419551057.png)

*Self service on dev clusters, a short request process on production clusters.*

```bash
oc auth can-i create projectrequests
oc adm new-project live-class-prod \
  --display-name="Live Class Prod" \
  --admin=dev.k
```

*The first command checks your own right to self provision. The second is the admin route, and `--admin` names who gets the admin role.*

Changing who can self provision is a cluster admin task covered in Project policies later in this module. Customising what every new project contains, such as a default quota, is covered in Project templates.

---

## 7. Dev's Fix: One Project per Team per Environment

Dev split the shared bucket over two weekends. The plan was simple and is a good default for most companies.

1. **Name the projects:** `live-class-dev`, `live-class-prod`, `quiz-dev`, `quiz-prod`, `payments-dev`, `payments-prod`.
2. **Create them as admin:** `oc adm new-project` with a display name, description and the team lead as admin.
3. **Grant access per project:** developers get `edit` in dev and `view` in prod with `oc policy add-role-to-group`.
4. **Move apps one at a time:** export the YAML from Git, apply it in the new project, switch the route, then delete the old copy.
5. **Switch off self service on prod:** only the platform team creates production projects.

```bash
oc policy add-role-to-group edit live-class-devs -n live-class-dev
oc policy add-role-to-group view live-class-devs -n live-class-prod
```

Three months later a new joiner on the quiz team ran almost the same cleanup command by mistake. It deleted two test deployments in `quiz-dev` and nothing else. The live class team never noticed.

> 💡 **Why the boundary worked**
> 
> The command did not change. What changed was its reach. A delete in one project cannot touch objects in another, and a developer with only view rights in production cannot delete anything there at all.

> **Note**
> 
> Projects separate names, access and resource limits. They do not block network traffic on their own: by default, pods in one project can reach pods in another. Add NetworkPolicy objects when projects must not talk to each other.

---

## 8. Common Myths

**✅ Pros**

- Reality: a project is a namespace with extra metadata and default access rules.
- Reality: pods in different projects can talk by default until NetworkPolicy says no.
- Reality: deleting a project removes every object in it, including PVC claims.
- Reality: oc get projects shows only what you can access, not the whole cluster.

**❌ Cons**

- Myth: projects and namespaces are two separate systems that must be kept in sync.
- Myth: a project is a full network firewall around its pods.
- Myth: deleting a project only removes the label and keeps the apps.
- Myth: if a project is missing from oc projects, it does not exist.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared project for every team | One wrong delete hits many apps | One project per team per environment |
| Forgetting which project is current | Commands run in the wrong place | Check oc project -q or pass -n every time |
| Giving everyone admin | Anyone can grant roles or delete the project | Give edit or view, keep admin for owners |
| Assuming projects block traffic | Services are reachable across projects | Add NetworkPolicy for isolation |
| Deleting a project to clean one app | Everything inside is gone, including data claims | Delete the app by name or label inside the project |

---

## 10. Interview Questions on This Topic

Project questions often open an OpenShift interview, because they quickly show whether a candidate has used a shared cluster.

| Question | What a strong answer includes |
|---|---|
| Project vs namespace? | Same object underneath; project adds annotations, requester admin binding, self service and filtered listing |
| What does oc new-project create? | Namespace, admin RoleBinding, system role bindings, builder, deployer and default service accounts |
| Who can create projects? | Users with self-provisioner, usually system:authenticated:oauth; admins use oc adm new-project |
| Why do pods run with high UIDs? | Each project gets a UID range annotation and restricted-v2 picks from it |
| Are projects network isolated? | Not by default; use NetworkPolicy |

#### A weak answer and a strong one

> A project is like a folder where you keep your OpenShift apps.

> A project is a Kubernetes namespace with OpenShift metadata and access rules on top. When I run oc new-project, OpenShift creates the namespace, gives me admin through a RoleBinding, adds the builder, deployer and default service accounts and assigns a UID range for SCCs. Projects separate names, RBAC and quotas, but not network traffic, so we add NetworkPolicy. On my last team we moved from one shared project to one per team per environment after a label based delete took down production.

The strong answer explains the mechanism, names the objects created, mentions a limit of projects and backs it all with a real decision.

---

## 11. Try This Today

You can practise this for free on your own laptop with OpenShift Local, which needs a free Red Hat account for the pull secret and about 10 GB of RAM to spare.

- **Start:** run `crc setup` and `crc start`, then log in with the developer user it prints.
- **Create:** `oc new-project practice-dev --display-name="Practice Dev"`.
- **Inspect:** run `oc get sa`, `oc get rolebindings` and `oc get project practice-dev -o yaml`, and note the UID range.
- **Switch:** create a second project, then use `oc projects` and `oc project` to move between them.
- **Clean up:** `oc delete project practice-dev` and watch its status go to Terminating with `oc get projects`.

---

## 12. Key Takeaways

- A project is a namespace with display name, description, requester and default access rules added.
- oc new-project creates the namespace, gives the requester admin and adds service accounts and a UID range.
- oc projects, oc project and oc project -q tell you where your commands will run.
- Self service project creation comes from the self-provisioner role, and admins can use oc adm new-project instead.
- Projects separate names, access and quotas, but not network traffic.
- One project per team per environment keeps mistakes small.
- Next up is **Namespaces**, which looks at the Kubernetes object underneath every project and when you work with it directly.
