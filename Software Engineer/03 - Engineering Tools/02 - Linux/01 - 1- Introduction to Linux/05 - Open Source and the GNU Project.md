# Open Source and the GNU Project

*Linux › 1: Introduction to Linux*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/open-source-and-the-gnu-project

Linux did not become the most deployed operating system on earth because the code was better than everything else. Plenty of good code stays locked away and forgotten.

It won because of a licence. This topic is about that licence and the project that wrote it.

---

## 1. GNU Came First

In 1983 Richard Stallman started the GNU Project. The goal was a complete Unix-like system that anyone could read and change.

By 1991 GNU had almost everything. A compiler. A shell. Editors. The core utilities. One piece was missing and it was the important one. GNU had no working kernel.

That same year Linus Torvalds released a kernel with no tools around it. Two halves of the same puzzle appeared independently and fitted together.

![GNU tools and the Linux kernel completing each other](../images/open-source-and-the-gnu-project/1785479183769-696434318.png)

> **Why some people say GNU/Linux**
> 
> The system most people call Linux is the Linux kernel running GNU software on top. The GNU Project asks for the longer name because the tools were most of the work. Both names refer to the same thing.

---

## 2. Free as in Freedom

The word free confuses everyone. It is not about price.

Free software means you are allowed to do four things with it.

![The four freedoms of free software](../images/open-source-and-the-gnu-project/1785479183769-20535083.png)

- **Run it** for any purpose without asking permission.
- **Study it** by reading the source code.
- **Share it** with anyone you like.
- **Improve it** and pass your version on.

Software can be free in this sense and still cost money. Red Hat sells a paid product built entirely from it.

---

## 3. A Real-Life Analogy

Think about a recipe.

A restaurant meal is closed. You taste the result and you never see how it was made. If you want it again you come back and pay again.

A published recipe is open. You can cook it. You can read why each step exists. You can hand it to a friend. You can change the spice and share your version. You can even open your own restaurant with it.

Open source software is the published recipe.

---

## 4. The Trick That Made It Stick

Sharing code alone would not have been enough. A company could take it and build a closed product on top and give nothing back.

The GPL licence blocks that. If you distribute software built on GPL code then your version must also be open. Freedom is passed down instead of collected.

![The GPL requiring shared changes to stay open](../images/open-source-and-the-gnu-project/1785479183769-518003726.png)

This is called copyleft. Linux uses it, and that single rule is why thirty years of corporate contributions all flowed back into one shared kernel instead of fragmenting into private forks.

---

## 5. Why Companies Went Along With It

It sounds like a bad deal for a business. It was not.

A company gets a proven kernel for free. It can tune the parts it cares about. It never pays a licence per machine. It is never at the mercy of a vendor who might raise prices or disappear.

The cost is that improvements go back to everyone. Most decided that was worth it. That is why the kernel now carries contributions from Intel and Google and IBM and thousands of individuals.

---

## 6. What This Means While You Learn

Every command in this course can be read. When the manual page is unclear you can look at the actual source.

You can also run all of it without paying anyone. Install it on ten machines if you want. Nobody is counting.

---

