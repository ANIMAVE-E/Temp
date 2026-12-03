# Confidential containers

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-confidential-containers

Advik leads the platform team at a payments company in Mumbai. Their card tokenisation service handles about 40 lakh card numbers a month, and the plan was to move it from two ageing on premises servers to a self managed OpenShift cluster on Azure. Everything was ready: images, pipelines, network policies, encrypted disks. Then the partner bank's security team sent one question that stopped the project.

"While a card number is being processed, it sits in plain text in RAM. Can a cloud operator, a compromised hypervisor or anyone with root on the worker node dump that memory?" Advik had to admit the honest answer was yes, in theory. Disk encryption protects data at rest and TLS protects it on the wire, but neither protects data while the CPU is using it. The bank gave six weeks. The fallback was buying dedicated on premises hardware for about ₹1.8 crore. Advik started reading about confidential containers that night.

![Map of this topic. At the top is a black header, Confidential containers. Below it, inside a dashed box, are six parts. Data in use, what the TEE protects, in yellow. Attestation, Trustee releases secrets, in yellow. Who you trust, host, cloud and admins. Setting it up, KataConfig and peer pods. Pod in its own VM, Kata and peer pods. And interview questions, what they really ask, in grey.](../images/openshift-confidential-containers/1796028350481-542412685.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Confidential Containers Are

> 💡 **In one line**
> 
> Confidential containers run each pod inside its own hardware protected virtual machine, a Trusted Execution Environment, so the pod's memory stays encrypted and unreadable to the host, the hypervisor and the cloud provider, and secrets are released to it only after the hardware proves it is genuine.

Data has three states. **At rest** on disk, **in transit** over the network and **in use** in memory. The first two have been solved for years. Confidential computing solves the third, using CPU features that encrypt a VM's memory with keys the host never sees.

- **AMD SEV-SNP:** Secure Encrypted Virtualization with Secure Nested Paging, on AMD EPYC processors.
- **Intel TDX:** Trust Domain Extensions, on recent Intel Xeon processors.
- **IBM Secure Execution:** the equivalent on IBM Z and LinuxONE.

**Confidential Containers** (CoCo) is a CNCF project that brings these features to Kubernetes pods. On OpenShift it is delivered through the **OpenShift sandboxed containers** Operator, which is built on Kata Containers, together with the **Red Hat build of Trustee** for attestation. Support differs by platform and version, so check the sandboxed containers release notes to see what is Generally Available or Technology Preview on your cluster.

---

## 2. Who You Trust and Who You Do Not

Every security design starts with a threat model. Confidential containers change who can see your data.

| Party | Can read memory of a normal pod? | Can read memory of a confidential pod? |
|---|---|---|
| Cloud provider operator | Yes, through the hypervisor | No, memory is encrypted by the CPU |
| Root user on the worker node | Yes, through /proc or a memory dump | No, the pod runs in a separate encrypted VM |
| Cluster admin | Yes, with oc exec or oc debug | Not if the agent policy blocks exec |
| The CPU vendor's hardware | Trusted | Trusted, it is the root of trust |
| Your own Trustee service | Not involved | Trusted, it decides who gets secrets |

> **Note**
> 
> Confidential containers protect what happens inside the pod. Anything you put in the pod spec, such as environment variables or ConfigMaps, is still visible to whoever can read the Kubernetes API. Real secrets must come from Trustee after attestation.

---

## 3. How a Pod Runs in Its Own VM

A normal OpenShift pod uses the runc runtime and shares the node's kernel. A sandboxed pod uses **Kata Containers** and gets a lightweight VM with its own kernel. A confidential pod goes one step further: that VM is a confidential VM with encrypted memory.

Most cloud worker nodes are VMs themselves and cannot run nested VMs. So on Azure, OpenShift uses **peer pods**: the cloud-api-adaptor component asks the cloud to create a separate confidential VM for each pod, and connects it back to the worker over a tunnel. To Kubernetes, it still looks like a pod on that worker.

![How a confidential pod runs, from top to bottom. A pod spec with the runtime class kata-remote goes to an OpenShift worker running CRI-O and the Kata shim. The worker calls the cloud-api-adaptor, which asks Azure for a VM. Azure creates a yellow confidential VM using AMD SEV-SNP or Intel TDX with encrypted RAM. Inside it, shown in black, your container runs, and its image is pulled inside the VM rather than on the host.](../images/openshift-confidential-containers/1796028351165-690763474.png)

*With peer pods, every confidential pod is its own cloud VM.*

The container image is pulled inside the confidential VM, not on the host. That means the host never sees the image contents, and encrypted images can be decrypted only inside the trusted guest.

---

## 4. Attestation: Proving the VM Is Real

Encryption alone is not enough. How does your secret store know that a request comes from a genuine confidential VM running the software you expect, and not from an attacker pretending to be one? That is **attestation**.

![Attestation flow in two rows. First row: the pod VM boots and its boot chain is measured, the attestation agent inside sends the evidence, and it reaches Trustee, shown in yellow, running on a trusted cluster. Second row: Trustee verifies the evidence against reference values and policy, in yellow, and then the secret is released only to this VM, shown in black.](../images/openshift-confidential-containers/1796028351856-620130615.png)

*No valid hardware evidence, no secret.*

- **Evidence:** a report signed by the CPU that includes measurements of the firmware, kernel and initial configuration of the VM.
- **Trustee:** the Key Broker Service plus an Attestation Service and Reference Value Provider Service. Run it in a cluster or site you control, never on the untrusted cluster.
- **Reference values:** the expected measurements. If anything in the boot chain changes, the measurements change and attestation fails.
- **Confidential Data Hub:** a small service inside the pod VM that fetches secrets for your app after attestation succeeds.

---

## 5. Setting It Up on OpenShift

After installing the OpenShift sandboxed containers Operator from OperatorHub, you give it cloud settings for peer pods and then create a `KataConfig`. The peer pods ConfigMap lives in the operator namespace.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: peer-pods-cm
  namespace: openshift-sandboxed-containers-operator
data:
  CLOUD_PROVIDER: "azure"
  AZURE_REGION: "centralindia"
  AZURE_RESOURCE_GROUP: "ocp-payments-rg"
  AZURE_INSTANCE_SIZE: "Standard_DC2as_v5"
  AZURE_INSTANCE_SIZES: "Standard_DC2as_v5,Standard_DC4as_v5"
  DISABLECVM: "false"
```

*peer-pods-cm.yaml, trimmed. The full ConfigMap also holds subnet, network security group and image settings.*

- **Standard_DC2as_v5:** an Azure confidential VM size backed by AMD SEV-SNP. The DCesv5 sizes use Intel TDX.
- **AZURE_INSTANCE_SIZES:** the sizes a pod is allowed to request.
- **DISABLECVM:** must stay false, or the pod VMs are ordinary VMs without memory encryption.

```yaml
apiVersion: kataconfiguration.openshift.io/v1
kind: KataConfig
metadata:
  name: cluster-kataconfig
spec:
  enablePeerPods: true
  logLevel: info
```

*kataconfig.yaml. Creating it installs the runtime on the workers and adds the runtime classes.*

```bash
oc apply -f peer-pods-cm.yaml
oc apply -f kataconfig.yaml
oc get runtimeclass
```

Once the KataConfig finishes, which can take a while because workers are updated one by one, the output looks like this; ages will differ.

```plaintext
NAME          HANDLER       AGE
kata          kata          3m
kata-remote   kata-remote   3m
```

---

## 6. Giving Trustee the Secret

Advik's team ran Trustee on a small OpenShift cluster in their own Mumbai data centre, the one place they fully controlled. The key that wraps card tokens goes there as an ordinary Kubernetes secret, and the `KbsConfig` resource tells Trustee which secrets it may serve.

```bash
oc create secret generic payments -n trustee-operator-system --from-file=hsm-wrap-key=./wrap.key
```

*Run on the trusted Trustee cluster, never on the Azure cluster.*

```yaml
apiVersion: confidentialcontainers.org/v1alpha1
kind: KbsConfig
metadata:
  name: kbsconfig
  namespace: trustee-operator-system
spec:
  kbsConfigMapName: kbs-config-cm
  kbsAuthSecretName: kbs-auth-public-key
  kbsDeploymentType: AllInOneDeployment
  kbsRvpsRefValuesConfigMapName: rvps-reference-values
  kbsResourcePolicyConfigMapName: resource-policy
  kbsSecretResources: ["payments"]
```

*kbsconfig.yaml. The resource policy decides which attested VMs may read which secrets.*

Inside an attested pod, that secret is reachable at the path `default/payments/hsm-wrap-key`: repository, secret name, then key.

---

## 7. Running a Confidential Pod

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: card-tokeniser
  namespace: payments
  annotations:
    io.katacontainers.config.hypervisor.machine_type: Standard_DC4as_v5
spec:
  runtimeClassName: kata-remote
  containers:
    - name: tokeniser
      image: registry.example.internal/payments/tokeniser:3.8.0
      ports:
        - containerPort: 8443
      resources:
        requests:
          cpu: "2"
          memory: 4Gi
```

*card-tokeniser.yaml. The runtime class sends the pod to a peer pod VM; the annotation picks the VM size.*

In a test pod with a permissive agent policy, you can check that the secret arrives through the Confidential Data Hub on its local port:

```bash
oc exec -n payments card-tokeniser -- curl -s http://127.0.0.1:8006/cdh/resource/default/payments/hsm-wrap-key | wc -c
```

```plaintext
32
```

A 32 byte key came back, so attestation worked. On the Azure side, each confidential pod shows up as its own VM:

```bash
az vm list --resource-group ocp-payments-rg --query "[?starts_with(name, 'podvm')].{Name:name, Size:hardwareProfile.vmSize, Security:securityProfile.securityType}" --output table
```

```plaintext
Name                            Size               Security
------------------------------  -----------------  --------------
podvm-card-tokeniser-6c1e9a42   Standard_DC4as_v5  ConfidentialVM
```

---

## 8. Regular, Sandboxed or Confidential

|  | runc pod | Sandboxed pod (kata) | Confidential pod (kata-remote on a CVM) |
|---|---|---|---|
| Kernel | Shared with the node | Own kernel in a VM | Own kernel in an encrypted VM |
| Protects from other pods | Namespaces and SELinux | VM boundary | VM boundary |
| Protects from host and cloud | No | No | Yes, memory encrypted by the CPU |
| Start time | Seconds | A few seconds | Often a minute or more for a new cloud VM |
| Cost | Node only | A little more per node | One cloud VM per pod |
| Good for | Most apps | Untrusted or third party code | Regulated data, keys, AI models |

Use confidential containers for the small part of a system that touches the most sensitive data, not for everything. Advik moved only the tokeniser and its key handling. The API gateway and reporting services stayed on normal pods.

---

## 9. Advik's Rollout, Step by Step

1. **Trust anchor first:** install Trustee on the on premises cluster and load the wrap key as a secret.
2. **Prepare Azure:** confirm quota for DCasv5 confidential sizes in Central India and fill in the peer pods ConfigMap.
3. **Enable the runtime:** install the sandboxed containers Operator and create the KataConfig with peer pods.
4. **Remove secrets from the spec:** delete the key from environment variables and fetch it from the Confidential Data Hub at startup.
5. **Lock down access:** set a strict agent policy so `oc exec` and log reading are refused for the production pod.
6. **Show the proof:** give the bank the attestation policy, the reference values and a log of a failed attestation from a tampered image.

> 💡 **Proof beats promises**
> 
> The bank did not accept a slide that said "memory is encrypted". It accepted a demo where a pod with a changed kernel was refused the key, while the genuine pod got it. Attestation turns a claim into evidence.

The review closed in five weeks. The tokeniser runs on two confidential pods, and the ₹1.8 crore hardware order was cancelled.

---

## 10. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: it protects data in use; you still need disk encryption, TLS and RBAC.
- Reality: the pod spec, events and metrics are still visible to cluster admins.
- Reality: without attestation and Trustee, encrypted memory alone cannot protect secrets.
- Reality: the extra cost and start time make it right for sensitive parts, not every pod.

**❌ Cons**

- Myth: confidential containers replace all other security controls.
- Myth: nothing about the pod is visible to anyone.
- Myth: any VM with encrypted memory is enough.
- Myth: every workload should run as a confidential container.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Secrets in env vars or ConfigMaps | Anyone with API access reads them | Fetch them from Trustee after attestation |
| Running Trustee on the same untrusted cluster | The attacker controls the verifier too | Run Trustee where you have full control |
| Setting DISABLECVM to true while testing and forgetting it | Pods run on ordinary VMs | Check the VM security type in the cloud |
| Leaving oc exec open in production | An admin can read memory through the app | Use a strict agent policy |
| No Azure quota for confidential sizes | Pods stay pending with VM create errors | Request DCasv5 or DCesv5 quota first |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What problem do confidential containers solve? | Protecting data in use from host, hypervisor and cloud operator |
| What hardware makes it possible? | AMD SEV-SNP, Intel TDX, IBM Secure Execution |
| What is attestation? | Hardware signed evidence checked against reference values before secrets are released |
| What are peer pods? | Each pod runs in its own cloud VM because nested virtualisation is not available |
| What is still visible to a cluster admin? | Pod spec, env vars, events, metrics, unless blocked by policy |

#### A weak answer and a strong one

> Confidential containers encrypt the container so nobody can hack it.

> They run each pod in a confidential VM using SEV-SNP or TDX, so memory is encrypted by the CPU and the host cannot read it. On OpenShift that is the sandboxed containers Operator with peer pods on Azure. Secrets never go in the pod spec; Trustee releases them only after the VM's hardware evidence matches our reference values. We used it only for the service that handles card numbers.

---

## 12. Try This Today and Key Takeaways

#### Try this today

- **Write the manifests:** write the peer pods ConfigMap, KataConfig and the card-tokeniser pod from this lesson and check them with `kubeconform -strict -ignore-missing-schemas`.
- **Look at real hardware:** if you have Azure free credits, create a Standard_DC2as_v5 confidential VM with Ubuntu, run `sudo dmesg | grep -i 'memory encryption'` and read the line it prints. Delete the VM afterwards.
- **Draw your threat model:** pick one service at work and fill in the "who can read memory" table from section 2.

#### Key takeaways

- Confidential containers protect data in use by running each pod in a CPU encrypted VM based on SEV-SNP, TDX or Secure Execution.
- On OpenShift, the sandboxed containers Operator runs them with Kata, and on Azure with peer pods and the kata-remote runtime class.
- Attestation through Trustee is what makes it trustworthy: secrets reach only VMs whose evidence matches your reference values.
- The pod spec is still visible, so secrets must come from Trustee, not env vars.
- Next up is **Edge deployments**, which covers running OpenShift far from the data centre, on small sites with limited hardware and unreliable links.
