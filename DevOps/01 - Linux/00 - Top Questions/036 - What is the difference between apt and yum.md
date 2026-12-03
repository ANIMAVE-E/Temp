# What is the difference between apt and yum

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-apt-and-yum

#### **Interviewer:**

Apt versus yum and same job and different tools?

#### **Himanshu:**

Pretty much and yes.

Apt is used on Debian and Ubuntu and works with dot deb packages.

Yum or dnf on newer systems and is used on RHEL and CentOS and works with dot rpm packages instead.

#### **Interviewer:**

Do the actual commands differ a lot between the two?

#### **Himanshu:**

Not conceptually and no.

- Installing a package
- Removing a package
- Updating packages
- Searching for a package

Same ideas across both and just different syntax and different underlying package formats.

#### **Interviewer:**

Why do these two ecosystems exist separately and rather than one standard package format for all of Linux?

#### **Himanshu:**

Mostly historical reasons.

Different distribution families grew independently and each building their own tooling and package format early on.

By the time Linux distributions became widely used in production and both ecosystems were already deeply entrenched and with huge existing repositories of packages built specifically for each format.

Unifying them at this point would break an enormous amount of existing infrastructure. So both continue to exist side by side.

#### **Interviewer:**

If someone only knew apt and how long would it realistically take them to get comfortable with yum?

#### **Himanshu:**

Not very long.

The mental model transfers almost completely.

Install and remove and search and update and all map directly to equivalent yum or dnf commands.

The syntax differs slightly. But once you know one and the other is mostly just a vocabulary swap rather than learning something new.
