# Explore Virtual Machine Management with libvirt

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Service Control, File Creation, Command Lookup, Directory Listing, Permission Modification, File Metadata, Service Definitions, Process Inspection, Command Execution, File Removal |
| Lab page | [https://labex.io/labs/explore-virtual-machine-management-with-libvirt-663382](https://labex.io/labs/explore-virtual-machine-management-with-libvirt-663382) |

> Practice the real libvirt virtual machine lifecycle by creating a disk image, defining a domain, starting it, inspecting it, and cleaning it up.

## Steps

1. Introduction
2. Inspect the libvirt Host *(checked)* *(locked)*
3. Create a VM Disk Image *(checked)* *(locked)*
4. Define a libvirt Domain *(checked)* *(locked)*
5. Start and Inspect the Domain *(checked)* *(locked)*
6. Stop and Remove the Domain *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Libvirt is a management layer for virtual machines. On Linux systems, administrators commonly use `virsh` to define a VM, list it, start it, inspect its state, stop it, and remove the definition when it is no longer needed.

In this lab, you will use a real libvirt toolchain. The backend does not expose `/dev/kvm`, so the demo VM uses QEMU software emulation instead of hardware-accelerated KVM. That makes the guest slower, but the administration workflow is still the same: prepare storage, write a domain definition, define the domain, manage its lifecycle, and clean up the resources you created.

You will work from `/home/labex/project`. The VM disk will be placed in `/var/lib/libvirt/images`, which is libvirt's standard storage location on many systems.

## 2. Inspect the libvirt Host

*Locked on the site. Needs LabEx Pro.*

## 3. Create a VM Disk Image

*Locked on the site. Needs LabEx Pro.*

## 4. Define a libvirt Domain

*Locked on the site. Needs LabEx Pro.*

## 5. Start and Inspect the Domain

*Locked on the site. Needs LabEx Pro.*

## 6. Stop and Remove the Domain

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

