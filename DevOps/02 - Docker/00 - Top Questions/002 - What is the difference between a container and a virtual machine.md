# What is the difference between a container and a virtual machine

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-a-container-and-a-virtual-machine

#### **Interviewer:**

What is the difference between a container and a virtual machine?

#### **Himanshu:**

A virtual machine virtualizes hardware and runs a complete separate operating system on top of that virtual hardware.

A container virtualizes at the operating system level instead. It shares the host's kernel and isolates just the process and its filesystem view.

#### **Interviewer:**

What does sharing the kernel mean in practice and why does it matter?

#### **Himanshu:**

It means a container does not need to boot its own OS. No separate kernel starting up. No separate device drivers loading.

That is exactly why containers start in a second or two while a virtual machine typically takes tens of seconds to fully boot.

It also means containers are much lighter on resources. You are not running a full duplicate OS for every single workload.

#### **Interviewer:**

Does sharing the kernel like that come with any tradeoff compared to a virtual machine?

#### **Himanshu:**

Yes. Isolation is weaker in principle since all containers on a host ultimately share that one kernel.

A kernel level vulnerability could in theory affect every container on that host.

A virtual machine has its own fully separate kernel so a guest OS compromise stays contained within that one machine.

This is why highly sensitive multi tenant workloads sometimes still choose virtual machines or a hybrid approach like gVisor or Kata Containers.

#### **Interviewer:**

Given that tradeoff how would you decide between a container and a full virtual machine for a given workload?

#### **Himanshu:**

For most typical application workloads containers are the right default.

The speed density and portability benefits outweigh the isolation difference for the vast majority of use cases.

Virtual machines still make sense when you need a different OS or kernel version than the host provides.

Or when regulatory requirements demand the stronger isolation boundary a separate kernel gives you.

#### **Interviewer:**

Have you had to make that call for a real workload?

#### **Himanshu:**

Yes. For most of our services containers were the obvious choice. Fast deploys and efficient resource usage mattered a lot for a system running many small services.

One workload processing data from a less trusted external source ran inside a virtual machine specifically.

That extra isolation boundary was worth the additional resource cost given what that particular workload was exposed to.

That decision was made explicitly not just defaulted into. We weighed the actual risk against the operational cost.
