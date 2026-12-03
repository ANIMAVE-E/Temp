# Cluster configuration

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-configuration-2

Harsh was the only OpenShift admin at an insurtech company in Pune. Their claims platform ran on OpenShift 4.16 on VMware vSphere: three control plane nodes and nine workers in the company data centre. A security audit gave the team two weeks to stop pulling images from Docker Hub and to pull everything through the internal Harbor registry, which used a certificate signed by the company's own CA. Harsh did what years of Linux admin work had taught: opened a debug shell on each worker, edited `/etc/containers/registries.conf` and dropped the CA file into place. It took three hours for nine nodes, and images pulled fine.

Two weeks later the 4.16.z patch upgrade stopped halfway. The control plane updated, but four workers showed *Degraded* and the worker pool refused to move. The release was stuck for two days while a claims deadline loomed for 40,000 policy holders. The node annotation said exactly what was wrong: *content mismatch for file /etc/containers/registries.conf*. OpenShift owned that file, and Harsh had changed it behind its back. This lesson is about the place where Harsh should have made the change.

![Map of this topic. At the top is Cluster configuration. Below it are six parts in two columns: the config API, one object named cluster. Where a setting belongs, config, operator or node. Spec and status, how a change flows. Harsh's registry fix, done the right way. Everyday changes, OAuth, proxy and scheduler. And interview questions, what they really ask.](../images/openshift-cluster-configuration-2/1796030300550-788437099.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Configuration Means in OpenShift

> 💡 **In one line**
> 
> Cluster configuration in OpenShift 4 is a set of cluster scoped objects in the config.openshift.io API group, one object named cluster for each area such as images, OAuth, proxy and scheduler, and the cluster operators read those objects and make the whole cluster match them.

In OpenShift 3 you changed settings by editing files like `master-config.yaml` on each control plane host and restarting services. OpenShift 4 threw that model away. Everything that shapes the cluster is now an API object. You change the object with `oc`, and an operator does the file editing, restarting and rolling out for you.

In the previous topic you met the **cluster operators**. Cluster configuration is their input. The authentication operator reads the `OAuth` object, the ingress operator reads the `Ingress` object, and the Machine Config Operator reads the `Image` object to build the registry files on every node. You describe what you want once, at cluster level, and the operators keep it true.

> In OpenShift 4, if you are editing a file on a node by hand, you are almost certainly in the wrong place.

---

## 2. The config.openshift.io API: One Object Named cluster

Every configuration type in this group is cluster scoped and has exactly one instance that matters, always named `cluster`. The one exception is ClusterVersion, whose object is named `version`. You can list the whole group with one command. The output below is from an OpenShift 4.16 cluster and is trimmed; newer releases add a few more types.

```bash
oc api-resources --api-group=config.openshift.io
```

*Lists every configuration type the cluster understands. NAMESPACED is false for all of them.*

```plaintext
NAME                    SHORTNAMES   APIVERSION                   NAMESPACED   KIND
apiservers                           config.openshift.io/v1       false        APIServer
authentications                      config.openshift.io/v1       false        Authentication
builds                               config.openshift.io/v1       false        Build
clusteroperators        co           config.openshift.io/v1       false        ClusterOperator
clusterversions                      config.openshift.io/v1       false        ClusterVersion
consoles                             config.openshift.io/v1       false        Console
dnses                                config.openshift.io/v1       false        DNS
featuregates                         config.openshift.io/v1       false        FeatureGate
imagedigestmirrorsets   idms         config.openshift.io/v1       false        ImageDigestMirrorSet
images                               config.openshift.io/v1       false        Image
infrastructures                      config.openshift.io/v1       false        Infrastructure
ingresses                            config.openshift.io/v1       false        Ingress
networks                             config.openshift.io/v1       false        Network
nodes                                config.openshift.io/v1       false        Node
oauths                               config.openshift.io/v1       false        OAuth
operatorhubs                         config.openshift.io/v1       false        OperatorHub
projects                             config.openshift.io/v1       false        Project
proxies                              config.openshift.io/v1       false        Proxy
schedulers                           config.openshift.io/v1       false        Scheduler
```

| Object | What it controls | Typical change |
|---|---|---|
| image.config.openshift.io/cluster | Registry trust, allowed and blocked registries | Add a private CA, block docker.io |
| oauth.config.openshift.io/cluster | Identity providers and token lifetime | Add HTPasswd, LDAP or OpenID Connect login |
| proxy.config.openshift.io/cluster | Cluster wide egress proxy | Set httpProxy, httpsProxy, noProxy |
| scheduler.config.openshift.io/cluster | Default node selector, scheduler profile | Keep user pods off infra nodes |
| apiserver.config.openshift.io/cluster | Audit profile, TLS profile, named certificates | Serve the API with a company certificate |
| ingress.config.openshift.io/cluster | Default apps domain | Read only after install, check it for routes |
| project.config.openshift.io/cluster | Project request template and message | Add default quotas to every new project |
| infrastructure.config.openshift.io/cluster | Platform facts set at install | Read it to learn platform and cluster ID |

Some of these are mostly read only after install. Infrastructure, DNS and the base domain in Ingress are decided by the installer, and you read them to learn facts about the cluster.

```bash
oc get infrastructure cluster -o jsonpath='{.status.platform}{"\n"}{.status.infrastructureName}{"\n"}{.status.controlPlaneTopology}{"\n"}'
oc get ingress.config.openshift.io cluster -o jsonpath='{.spec.domain}{"\n"}'
oc get image.config.openshift.io cluster -o yaml
```

*Three quick reads: the platform, the cluster's infrastructure name and topology, the apps domain, and the current image settings.*

```plaintext
VSphere
policyhub-7xk2p
HighlyAvailable
apps.ocp.policyhub.internal
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec: {}
status:
  internalRegistryHostname: image-registry.openshift-image-registry.svc:5000
```

---

## 3. Spec, Status and the openshift-config Namespace

Each config object follows the usual Kubernetes pattern. `spec` is what you ask for, and `status` is what the operators report back. The Image object above shows an empty spec and a status that tells you the internal registry hostname. You write spec. You never write status.

Config objects are cluster scoped, but they often need a Secret or a ConfigMap, such as a CA certificate or an htpasswd file. Those live in a dedicated namespace called `openshift-config`. The config object refers to them by name only. Its partner namespace, `openshift-config-managed`, is where operators publish things they generate. You read that one, but you do not edit it.

![How a configuration change flows, in two rows. First row from left to right: you apply YAML for the image config object named cluster. The openshift-config namespace holds the CA ConfigMap it refers to. Operators watch and read the new spec, highlighted in yellow. Second row: the Machine Config Operator renders a new registries.conf. Machine config pools roll the change out one node at a time. Finally the cluster operators report healthy, Available and not Degraded.](../images/openshift-cluster-configuration-2/1796030302115-902050283.png)

*You change one object. Operators turn it into files, restarts and rollouts.*

- **You:** apply the YAML for the config object and any Secret or ConfigMap it needs in openshift-config.
- **The operator:** notices the change, validates it and works out what must happen.
- **The Machine Config Operator:** steps in when the change touches node files, such as registries.conf or policy.json, and rolls it through each pool.
- **ClusterOperator status:** tells you when it is done. Progressing goes True during the change and back to False when it settles.

---

## 4. Everyday Changes: OAuth, Proxy and Scheduler

#### Adding a login method

A fresh cluster only has the temporary `kubeadmin` user. Real users arrive through identity providers in the OAuth object. This example adds an HTPasswd provider, whose file lives in a Secret called `htpass-secret` in openshift-config, and shortens access tokens to eight hours.

```yaml
apiVersion: config.openshift.io/v1
kind: OAuth
metadata:
  name: cluster
spec:
  identityProviders:
    - name: policyhub-local
      mappingMethod: claim
      type: HTPasswd
      htpasswd:
        fileData:
          name: htpass-secret
  tokenConfig:
    accessTokenMaxAgeSeconds: 28800

```

*The secret is created first with oc create secret generic htpass-secret --from-file=htpasswd=./users.htpasswd -n openshift-config.*

After `oc apply`, the authentication operator rolls out new oauth-openshift pods in the openshift-authentication namespace. Logins work again within a couple of minutes.

#### A corporate egress proxy

Many Indian enterprise data centres only allow internet access through a proxy. The Proxy object sets it for the whole cluster, and operators pass it to their own pods. The `trustedCA` field names a ConfigMap in openshift-config, usually `user-ca-bundle`, that holds the proxy's CA bundle under the key `ca-bundle.crt`.

```yaml
apiVersion: config.openshift.io/v1
kind: Proxy
metadata:
  name: cluster
spec:
  httpProxy: http://proxy.policyhub.internal:3128
  httpsProxy: http://proxy.policyhub.internal:3128
  noProxy: .policyhub.internal,10.20.0.0/16
  trustedCA:
    name: user-ca-bundle

```

#### Keeping user pods on worker nodes

The Scheduler object can add a default node selector to every project that does not set its own. A merge patch is the quickest way to change one field.

```bash
oc patch scheduler cluster --type merge -p '{"spec":{"defaultNodeSelector":"node-role.kubernetes.io/worker="}}'
oc get scheduler cluster -o jsonpath='{.spec}{"\n"}'
```

```plaintext
scheduler.config.openshift.io/cluster patched
{"defaultNodeSelector":"node-role.kubernetes.io/worker=","mastersSchedulable":false}
```

> **Note**
> 
> Changes to the Proxy and Image objects reach the nodes through the Machine Config Operator, so they roll through every node pool. Plan them like a small maintenance window, not like a quick edit.

---

## 5. Where Does a Setting Belong?

Most confusion in OpenShift administration is about picking the right object. There are three layers, and a fourth place you should avoid.

![Decision flow for where a setting belongs, top to bottom. Start: is it cluster wide behaviour such as auth, proxy or images? If yes, edit the cluster object in config.openshift.io, highlighted in yellow. If no, is it one operator's own tuning such as replicas, routes or logging? If yes, edit that operator's custom resource in operator.openshift.io. If no, is it a file or kernel flag on the nodes themselves? If yes, use a MachineConfig rolled out by the Machine Config Operator. The last branch, shown in grey, is SSH and edit by hand, which leads to drift and degraded nodes, and should never be used.](../images/openshift-cluster-configuration-2/1796030305037-211813699.png)

*Pick the highest layer that can express the change.*

| Layer | API group | Example object | Example change |
|---|---|---|---|
| Cluster configuration | config.openshift.io | image cluster | Trust a private registry CA |
| Operator configuration | operator.openshift.io | ingresscontroller default | Run 3 router replicas |
| Node configuration | machineconfiguration.openshift.io | MachineConfig | Point chrony at an internal NTP server |
| Manual node edit | none | a file over SSH | Do not do this |

> 💡 **Why operators win every argument**
> 
> Operators reconcile all the time. If you hand edit something an operator manages, it either puts its own version back within minutes or, for node files, marks the node Degraded. Either way your change does not survive. The only lasting change is one written into the object the operator reads.

---

## 6. Harsh's Registry Fix, Done Properly

Here is how the audit change should have gone, and how Harsh eventually did it. The whole thing took 25 minutes of typing and about 70 minutes of unattended rollout.

1. **Undo the drift:** restore the original `registries.conf` on the four degraded workers so the file matches what the Machine Config Daemon expects. The Machine Config Daemon clears Degraded once the content matches again.
2. **Store the CA:** create a ConfigMap in openshift-config whose key is the registry hostname. For a registry on a custom port, the key uses two dots, for example `harbor.policyhub.internal..5000`.
3. **Edit one object:** set `additionalTrustedCA` and `allowedRegistries` in image.config.openshift.io/cluster.
4. **Keep the cluster working:** list Red Hat registries and the internal registry service too, or core images and builds start failing.
5. **Watch the rollout:** follow `oc get mcp` until the worker pool shows UPDATED True.
6. **Commit it:** put the YAML in Git so the next cluster gets the same settings from day one.

```bash
oc get node ocp-worker-04 -o jsonpath='{.metadata.annotations.machineconfiguration\.openshift\.io/reason}{"\n"}'
```

*First Harsh read the reason annotation on a degraded node.*

```plaintext
content mismatch for file "/etc/containers/registries.conf"
```

```bash
oc create configmap registry-ca -n openshift-config \
  --from-file=harbor.policyhub.internal=./harbor-ca.crt
oc apply -f image-cluster.yaml
```

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  additionalTrustedCA:
    name: registry-ca
  registrySources:
    allowedRegistries:
      - harbor.policyhub.internal
      - quay.io
      - registry.redhat.io
      - registry.access.redhat.com
      - image-registry.openshift-image-registry.svc:5000

```

*image-cluster.yaml. With allowedRegistries set, every registry not on the list is blocked for pods, builds and image imports.*

```bash
oc get mcp
oc get co machine-config image-registry
```

*The Machine Config Operator writes new registry files to every node, one pool at a time.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6f0d9c1b8e2a4f7c5d3e1a9b7c5d3e1f   True      False      False      3              3                   3                     0                      214d
worker   rendered-worker-2b7e5a9c3d1f8e6a4c2b0d9e7f5a3c1b   False     True       False      9              4                   4                     0                      214d
NAME             VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
machine-config   4.16.21   True        False         False      6d
image-registry   4.16.21   True        False         False      6d
```

When the worker pool reached nine of nine, Harsh tested a pull from docker.io in a scratch project and saw it rejected, while Harbor images pulled cleanly. The stuck patch upgrade then finished in under an hour. The audit evidence was a single YAML file in Git, not a spreadsheet of nine servers.

---

## 7. Common Myths

**✅ Pros**

- Reality: OpenShift 4 is configured through API objects, and operators manage the files.
- Reality: config objects are singletons named cluster, so you edit, never create a second one.
- Reality: image and proxy changes touch every node, so they roll out slowly by design.
- Reality: oc get on the config objects answers most questions about how a cluster is set up.

**❌ Cons**

- Myth: you configure OpenShift 4 by editing files on the control plane.
- Myth: you can create image.config objects per team with different settings.
- Myth: a config change applies instantly everywhere.
- Myth: you need SSH to find out how a cluster is configured.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing registries.conf over SSH | Node goes Degraded, upgrades stall | Use image.config.openshift.io/cluster |
| Setting allowedRegistries too tight | Core images and builds fail to pull | Include Red Hat registries and the internal registry |
| Putting the CA ConfigMap in the wrong namespace | Operator cannot find it, nothing changes | Create it in openshift-config |
| Wrong ConfigMap key for a port | Registry still untrusted | Use host..port, two dots, as the key |
| Changing config during peak hours | Nodes reboot or reload while traffic is high | Schedule node touching changes in a window |
| Not checking ClusterOperators after a change | A broken change goes unnoticed | Run oc get co and look for Degraded |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you configure an OpenShift 4 cluster? | config.openshift.io objects named cluster, operators reconcile them |
| Where do Secrets for config objects go? | openshift-config, referenced by name; openshift-config-managed is operator output |
| How do you trust a private registry? | ConfigMap with host key in openshift-config, additionalTrustedCA in image cluster |
| Config API versus operator CR? | Cluster wide behaviour versus one operator's tuning, with an example of each |
| What happens if you edit a node file by hand? | Config drift, node Degraded, pool blocks upgrades |

#### A weak answer and a strong one

> I SSH into the nodes and edit the config files, then restart the services.

> In OpenShift 4, cluster settings live in config.openshift.io objects named cluster, like image, OAuth and proxy. I change the spec, put any Secret or ConfigMap in openshift-config, and the operators roll it out. For a private registry I added a CA ConfigMap keyed by hostname and set allowedRegistries, then watched the worker pool update. I keep all of it in Git.

The strong answer names the objects, the namespace rule and the rollout check, and it shows the candidate has actually done it.

---

## 10. Try This Today

You can practise on **OpenShift Local**, the free single node cluster from Red Hat, which needs a free Red Hat developer account and about 11 GB of spare RAM.

- **Start a cluster:** run `crc setup` and `crc start`, then log in as kubeadmin with the command `crc console --credentials` prints.
- **Explore:** run `oc api-resources --api-group=config.openshift.io` and then `oc get oauth cluster -o yaml` and `oc get infrastructure cluster -o yaml`.
- **Make one change:** patch the OAuth object so `spec.tokenConfig.accessTokenMaxAgeSeconds` is 28800, then watch `oc get co authentication -w` go Progressing and back.
- **Write it down:** note which operator reacted and how long it took, then save the YAML in a Git folder called cluster-config.

---

## 11. Key Takeaways

- OpenShift 4 cluster settings are API objects in config.openshift.io, each a singleton named cluster.
- You write spec; operators read it, roll it out and report back in status.
- Secrets and ConfigMaps for config objects go in openshift-config.
- Image and proxy changes reach nodes through the Machine Config Operator and roll through pools.
- Hand edits on nodes cause drift and Degraded pools that block upgrades.
- Next up is **MachineConfig**, which shows how to change files, services and kernel arguments on the nodes themselves the supported way.
