# VM templates

*OpenShift › OpenShift Virtualization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-vm-templates

Harsh worked on the platform team of an IT services company in Noida that tested core banking software for a large private bank. Every two weeks the QA team needed 25 fresh RHEL 9 test VMs on the company's OpenShift cluster. Harsh built them by hand in the web console: pick an image, set CPU and memory, paste a cloud-init script, click create. Each VM took about 15 minutes of clicking, so every sprint started with most of a working day lost.

Worse, no two batches were quite the same. In sprint 18, four of the 25 VMs came up in UTC instead of IST, and the end of day settlement tests that run at 11:30 PM failed on exactly those four. Two days of QA time went into chasing a bug that did not exist. Another three VMs were missing the QEMU guest agent, so the console could not even show their IP addresses. The bank's QA lead asked a fair question: how can we trust test results if the test machines keep changing?

![Map of this topic. At the top is VM templates. Below it are six parts: what a template is, objects plus parameters. Common templates shipped in the openshift namespace. Templates versus instance types, when to pick which. Your own template, copy, change, publish. Many VMs at once, oc process in a loop. And interview questions, what they really ask.](../images/openshift-vm-templates/1796028314176-602013428.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VM Template Is

> 💡 **In one line**
> 
> A VM template is an OpenShift `Template` object that holds a complete VirtualMachine definition with placeholders like `${NAME}`, plus a list of parameters, so anyone can create a correct, identical VM by supplying just a few values.

Templates are not new to VMs. The `template.openshift.io/v1` API has existed in OpenShift for years for apps. OpenShift Virtualization reuses it: the `objects` list holds a `VirtualMachine`, and labels and annotations tell the web console to show it in the VM catalog with an icon and a description.

- **objects:** the resources to create. For a VM template this is one VirtualMachine, written exactly as you learned in the previous topic, but with placeholders.
- **parameters:** the values that change per VM. Each can have a default, be required, or be generated from a pattern.
- **labels and annotations:** metadata such as operating system, workload type and size, which the console uses for filtering and display.

> Write the VM once, review it once, then create it a hundred times.

---

## 2. The Common Templates You Already Have

When OpenShift Virtualization is installed, the SSP operator (Scheduling, Scale and Performance) puts a set of **common templates** in the `openshift` namespace for RHEL, CentOS Stream, Fedora and Windows. Every user in the cluster can read them. The outputs below are from a cluster running OpenShift Virtualization 4.x; the exact list depends on your version.

```bash
oc get templates -n openshift -l template.kubevirt.io/type=base -o name | grep rhel9-server
oc process --parameters -n openshift rhel9-server-small
```

*List the RHEL 9 server templates, then see which parameters one of them takes.*

```plaintext
template.template.openshift.io/rhel9-server-large
template.template.openshift.io/rhel9-server-medium
template.template.openshift.io/rhel9-server-small
template.template.openshift.io/rhel9-server-tiny

NAME                    DESCRIPTION                                   GENERATOR           VALUE
NAME                    VM name                                       expression          rhel9-[a-z0-9]{16}
DATA_SOURCE_NAME        Name of the DataSource to clone                                   rhel9
DATA_SOURCE_NAMESPACE   Namespace of the DataSource                                       openshift-virtualization-os-images
CLOUD_USER_PASSWORD     Randomized password for the cloud-init user   expression          [a-z0-9]{4}-[a-z0-9]{4}-[a-z0-9]{4}
```

Template names follow a simple pattern: operating system, then workload (*server*, *desktop* or *highperformance*), then flavor (*tiny*, *small*, *medium*, *large*). The same facts appear as labels such as `os.template.kubevirt.io/rhel9.4`, `workload.template.kubevirt.io/server` and `flavor.template.kubevirt.io/small`.

> **Note**
> 
> Do not edit the common templates in place. The SSP operator owns them and will put back its own version. Copy one into your own project and change the copy.

---

## 3. How a Template Becomes a VM

A template never runs. It is turned into plain YAML first, and that YAML is what gets created.

![Flow from top to bottom: a template holds a VM with placeholders. Parameters such as NAME, TEAM and DISK_SIZE, highlighted in yellow, are supplied. oc process, also yellow, fills every placeholder. The result is plain VM YAML with no template left. oc create runs it in the target project. The final result, in black, is a running VM with its own cloned root disk.](../images/openshift-vm-templates/1796028314957-393348045.png)

*oc process does the substitution on the client side and prints ordinary YAML. The cluster never sees the template during creation.*

Two placeholder styles matter:

- **${PARAM}:** inserts the value as a string. Use it for names, labels and sizes like `30Gi`.
- **${{PARAM}}:** inserts the value as raw YAML, so `"2"` becomes the number `2`. Use it for integer fields such as `cpu.cores`, which reject strings.

Parameters with `generate: expression` and a `from` pattern produce random values. That is how every VM from a common template gets a unique name and password when nobody passes one.

---

## 4. Building Harsh's Own Template

Harsh copied the idea of `rhel9-server-small` and fixed the two things that had broken sprint 18: the timezone and the guest agent. The template lives in a shared project called `qa-templates`, and the QA engineers get `view` access to it.

```yaml
apiVersion: template.openshift.io/v1
kind: Template
metadata:
  name: qa-rhel9-small
  namespace: qa-templates
  labels:
    template.kubevirt.io/type: vm
    os.template.kubevirt.io/rhel9.4: "true"
    workload.template.kubevirt.io/server: "true"
    flavor.template.kubevirt.io/small: "true"
  annotations:
    openshift.io/display-name: QA RHEL 9 server
    description: RHEL 9 VM for the banking QA team, IST timezone, guest agent on
    iconClass: icon-rhel
    template.kubevirt.io/provider: Platform team
objects:
  - apiVersion: kubevirt.io/v1
    kind: VirtualMachine
    metadata:
      name: ${NAME}
      labels:
        app: ${NAME}
        team: ${TEAM}
    spec:
      runStrategy: Always
      dataVolumeTemplates:
        - metadata:
            name: ${NAME}-rootdisk
          spec:
            sourceRef:
              kind: DataSource
              name: ${DATA_SOURCE_NAME}
              namespace: ${DATA_SOURCE_NAMESPACE}
            storage:
              resources:
                requests:
                  storage: ${DISK_SIZE}
      template:
        metadata:
          labels:
            app: ${NAME}
            team: ${TEAM}
        spec:
          domain:
            cpu:
              cores: ${{CPU_CORES}}
            memory:
              guest: ${MEMORY}
            devices:
              disks:
                - name: rootdisk
                  disk:
                    bus: virtio
                - name: cloudinitdisk
                  disk:
                    bus: virtio
              interfaces:
                - name: default
                  masquerade: {}
          networks:
            - name: default
              pod: {}
          volumes:
            - name: rootdisk
              dataVolume:
                name: ${NAME}-rootdisk
            - name: cloudinitdisk
              cloudInitNoCloud:
                userData: |-
                  #cloud-config
                  user: cloud-user
                  password: ${CLOUD_USER_PASSWORD}
                  chpasswd: { expire: false }
                  timezone: Asia/Kolkata
                  packages:
                    - qemu-guest-agent
                  runcmd:
                    - systemctl enable --now qemu-guest-agent
parameters:
  - name: NAME
    description: VM name
    generate: expression
    from: qa-rhel9-[a-z0-9]{6}
  - name: TEAM
    description: Owning QA team
    required: true
  - name: CPU_CORES
    description: Number of vCPUs
    value: "2"
  - name: MEMORY
    description: Guest memory
    value: 4Gi
  - name: DISK_SIZE
    description: Root disk size
    value: 30Gi
  - name: DATA_SOURCE_NAME
    value: rhel9
  - name: DATA_SOURCE_NAMESPACE
    value: openshift-virtualization-os-images
  - name: CLOUD_USER_PASSWORD
    generate: expression
    from: "[a-z0-9]{4}-[a-z0-9]{4}-[a-z0-9]{4}"
```

*qa-rhel9-small.yaml: a reviewed RHEL 9 template with IST time, the QEMU guest agent and sizes the QA team can override.*

- **template.kubevirt.io/type:** makes the console list this as a VM template. The common templates use `base`; custom ones commonly use `vm`.
- **required: true on TEAM:** `oc process` fails if nobody passes a team, so every VM carries an owner label for cost reports.
- **cores: ${{CPU_CORES}}:** the double braces keep this a number.
- **timezone: Asia/Kolkata:** the exact fix for the settlement test failures.
- **qemu-guest-agent:** lets OpenShift read the guest IP, report the OS and freeze file systems for consistent snapshots.

```bash
oc apply -f qa-rhel9-small.yaml
oc process -n qa-templates qa-rhel9-small -p TEAM=payments-qa -p NAME=qa-vm-check | head -12
```

*Publish the template, then do a dry run and look at the first lines of the rendered VM.*

```plaintext
template.template.openshift.io/qa-rhel9-small created
{
    "kind": "List",
    "apiVersion": "v1",
    "metadata": {},
    "items": [
        {
            "apiVersion": "kubevirt.io/v1",
            "kind": "VirtualMachine",
            "metadata": {
                "labels": {
                    "app": "qa-vm-check",
```

`oc process` prints JSON by default. Add `-o yaml` if you want to read it more easily, and commit the template file to Git so every change goes through a pull request.

---

## 5. Where the Disk Comes From

The template only says which **DataSource** to clone. The image behind that DataSource is kept fresh by the cluster, so a template written today still boots a patched image next quarter.

![Flow from top to bottom: a DataImportCron pulls fresh RHEL images. The DataSource named rhel9 in openshift-virtualization-os-images, highlighted in yellow, always points to the newest one. The template parameter DATA_SOURCE_NAME points here. A DataVolume clone, also yellow, makes one new disk per VM. The result, in black, is 25 identical VMs from the same golden image.](../images/openshift-vm-templates/1796028315818-54030174.png)

*Templates decide the shape of a VM. DataSources decide which image it boots.*

```bash
oc get datasource -n openshift-virtualization-os-images
```

*These are the boot sources the common templates and your own template can clone.*

```plaintext
NAME             AGE
centos-stream9   41d
fedora           41d
rhel8            41d
rhel9            41d
win2k22          41d
```

If a DataSource has no image behind it yet, VMs from the template wait in a *Provisioning* or pending state. Windows boot sources are not downloaded automatically, so an admin has to upload a prepared image first.

---

## 6. Templates Compared With Instance Types

Recent OpenShift Virtualization versions put **instance types and preferences** first in the console catalog. Templates are still fully supported, and the two solve slightly different problems.

|  | VM templates | Instance types and preferences |
|---|---|---|
| API | template.openshift.io/v1 Template | instancetype.kubevirt.io VirtualMachine(Cluster)Instancetype and Preference |
| What it captures | The whole VM, including cloud-init, labels and disks | Only sizing (instance type) and guest defaults (preference) |
| When it applies | Once, at creation; later template edits do not touch old VMs | Referenced by the VM, which keeps a revision of the values |
| Best for | Team standard builds with custom setup | Consistent sizing across a large fleet |
| Created with | oc process or the console template catalog | A VM spec or virtctl create vm |

Many teams use both: a template for the team standard, with an instance type inside it for sizing. For quick one off VMs, `virtctl create vm` prints a ready VM manifest from an instance type and a boot source.

```bash
virtctl create vm --name scratch-01 --instancetype u1.small --preference rhel.9 \
  --volume-import type:ds,src:openshift-virtualization-os-images/rhel9,size:30Gi \
  | oc create -n qa-sprint-42 -f -
```

---

## 7. Creating 25 VMs in One Go

With the template in place, the sprint start became a short script.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns=qa-sprint-42
for i in $(seq -w 1 25); do
  oc process -n qa-templates qa-rhel9-small \
    -p NAME="qa-vm-${i}" -p TEAM=payments-qa \
    | oc create -n "$ns" -f -
done
oc get vm -n "$ns" --no-headers | wc -l
```

*create-qa-vms.sh: create 25 numbered VMs from the template, then count them.*

```plaintext
virtualmachine.kubevirt.io/qa-vm-01 created
virtualmachine.kubevirt.io/qa-vm-02 created
...
virtualmachine.kubevirt.io/qa-vm-25 created
25
```

1. **Review once:** the template change goes through a pull request in Git.
2. **Publish:** `oc apply -f qa-rhel9-small.yaml` in the `qa-templates` project.
3. **Run the script:** 25 VMs are created and their disks clone in parallel.
4. **Check:** `oc get vm -n qa-sprint-42` until every VM shows *Running*.
5. **Clean up at sprint end:** `oc delete vm -n qa-sprint-42 -l team=payments-qa` removes the VMs and their cloned disks.

The whole batch was ready in about 12 minutes instead of a full day. Sprint 19 had zero timezone failures, every VM showed its IP in the console, and the bank's QA lead stopped asking whether the test machines could be trusted.

> 💡 **What changed**
> 
> Harsh stopped being the person who builds VMs and became the person who owns the definition of a good VM. The QA team now creates their own, and every one is identical because there is only one source.

---

## 8. Common Myths

**✅ Pros**

- Reality: a template is applied once at creation; changing it later does not touch VMs already made from it.
- Reality: custom templates in your own project are normal and recommended.
- Reality: templates are still supported alongside instance types.
- Reality: templates hold the shape; the DataSource keeps the image fresh.

**❌ Cons**

- Myth: editing a template updates every VM created from it.
- Myth: you should edit the common templates in the openshift namespace.
- Myth: instance types replaced templates and templates are gone.
- Myth: a template freezes an old OS image forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing a common template in openshift | The SSP operator reverts the change | Copy it into your own project |
| Using ${CPU_CORES} for an integer field | The VM is rejected because cores is a string | Use ${{CPU_CORES}} |
| Hard coding the VM name | The second VM fails with already exists | Make NAME a parameter, generated or passed |
| Putting a fixed password in the template | Every VM shares one password | Generate it or use SSH keys |
| Expecting template edits to fix old VMs | Existing VMs keep the old settings | Patch existing VMs or recreate them |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a VM template in OpenShift? | A Template object with a VirtualMachine in objects and a parameters list |
| Where are the built in ones? | Common templates from the SSP operator in the openshift namespace |
| ${X} versus ${{X}}? | String substitution versus raw YAML, needed for numbers |
| Does changing a template update VMs? | No, it is processed once at creation |
| Templates or instance types? | Template for the whole standard build, instance type for sizing, often both |

#### A weak answer and a strong one

> Templates are used to create VMs faster from the console.

> A VM template is a template.openshift.io Template whose objects hold a VirtualMachine, with parameters like NAME and DISK_SIZE. oc process fills them on the client and the plain YAML is created. The common templates come from the SSP operator in the openshift namespace, so I copy rather than edit them. In my last project one reviewed template with IST time and the guest agent cut a 25 VM sprint setup from a day to 12 minutes and removed config drift.

The strong answer explains the mechanism, shows one operational rule and ends with a measured result.

---

## 11. Try This Today

- **Get a cluster:** use the Red Hat Developer Sandbox if it offers OpenShift Virtualization to your account, or any OpenShift lab you have access to.
- **Explore:** run `oc get templates -n openshift -l template.kubevirt.io/type=base` and `oc process --parameters` on two of them.
- **Build your own:** copy the YAML above into your project, add one parameter of your own, and render it with `oc process ... -o yaml` without creating anything.
- **Break it on purpose:** change `${{CPU_CORES}}` to `${CPU_CORES}`, create a VM, and read the error.

---

## 12. Key Takeaways

- A VM template is an OpenShift Template whose objects hold a VirtualMachine with parameters.
- Common templates live in the openshift namespace and are owned by the SSP operator; copy, do not edit.
- oc process fills placeholders on the client; use ${{X}} for numbers.
- Templates point at DataSources, which keep the boot image fresh.
- Templates apply once at creation; instance types handle sizing and are often used together with them.
- Next up is **VM disks**, which explains the volume types, DataVolumes and storage choices behind every VM a template creates.
