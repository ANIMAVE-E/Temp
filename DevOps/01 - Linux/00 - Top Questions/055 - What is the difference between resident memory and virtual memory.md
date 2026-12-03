# What is the difference between resident memory and virtual memory

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-resident-memory-and-virtual-memory

#### **Interviewer:**

What is the difference between resident memory and virtual memory for a process?

#### **Himanshu:**

Virtual memory is the total address space a process could potentially use.

It includes things that might not even be loaded into physical memory yet.

Resident memory and often shown as RSS and is what is sitting in physical RAM right now.

#### **Interviewer:**

So which number should you trust when checking real memory pressure?

#### **Himanshu:**

RSS.

Virtual memory can look enormous and be misleading. Since a lot of it might never get touched.

RSS is the number that reflects real and physical memory pressure on the system at that moment.

#### **Interviewer:**

Why can virtual memory be so much larger than what is in use?

#### **Himanshu:**

Memory mapping is a big reason.

A process can map a large file or shared library into its virtual address space without immediately loading all of it into physical memory.

Pages only get loaded in as they are accessed and a mechanism called demand paging.

So a process can reserve a huge chunk of virtual address space. While only using a small fraction of that in real physical RAM.

#### **Interviewer:**

Can two processes end up sharing resident memory or is RSS always exclusive to one process?

#### **Himanshu:**

They can share it.

Shared libraries are the classic example and loaded once into physical memory. But mapped into the virtual address space of many different processes at the same time.

That is exactly why simply adding up the RSS of every process can overstate the true total memory usage on a system. Since shared pages end up counted more than once.
