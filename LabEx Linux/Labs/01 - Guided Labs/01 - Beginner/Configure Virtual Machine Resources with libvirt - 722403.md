# Configure Virtual Machine Resources with libvirt

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Definitions, Process Inspection, Service Control, Hardware Information, File Creation, File Metadata |
| Lab page | [https://labex.io/labs/linux-configure-virtual-machine-resources-with-libvirt-722403](https://labex.io/labs/linux-configure-virtual-machine-resources-with-libvirt-722403) |

> Reconfigure an existing libvirt virtual machine by changing persistent memory and vCPU settings, attaching storage, enabling autostart, and validating runtime state.

## Steps

1. Introduction
2. Inspect the Existing Domain Configuration *(checked)* *(locked)*
3. Configure Persistent Memory and vCPUs *(checked)* *(locked)*
4. Create and Attach a Persistent Data Disk *(checked)* *(locked)*
5. Enable Autostart and Validate Runtime State *(checked)* *(locked)*
6. Stop the VM and Confirm Persistent State *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Virtual machine administration involves more than creating and starting a domain. Operators frequently inherit an existing VM and must change its persistent resource definition: increase memory, expose additional virtual CPUs, attach storage, enable automatic startup, and prove that the running state matches the requested configuration.

In libvirt terminology, a virtual machine is a **domain**. A persistent domain has a saved definition—conceptually, its hardware blueprint—even when no QEMU process is running. Starting the domain creates a running instance from that definition; stopping it removes the running instance but keeps the blueprint. Keeping persistent configuration separate from runtime state is the central idea of this lab.

In this lab, a shut-off libvirt domain named `lfcs-config` is already defined with a small boot disk, 64 MiB of memory, and one vCPU. You will inspect that baseline and use `virsh` resource-management commands to reconfigure it. The environment does not expose `/dev/kvm`, so QEMU uses software emulation, and the disks do not contain a guest operating system. The management workflow and persistent libvirt configuration are nevertheless real.

## 2. Inspect the Existing Domain Configuration

*Locked on the site. Needs LabEx Pro.*

## 3. Configure Persistent Memory and vCPUs

*Locked on the site. Needs LabEx Pro.*

## 4. Create and Attach a Persistent Data Disk

*Locked on the site. Needs LabEx Pro.*

## 5. Enable Autostart and Validate Runtime State

*Locked on the site. Needs LabEx Pro.*

## 6. Stop the VM and Confirm Persistent State

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

