# Create and Extract Tar Archives

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Practice Challenges |
| Skills | Archive Operations, Data Compression, Directory Creation, File Copying |
| Lab page | [https://labex.io/labs/rhel-create-and-extract-tar-archives-588239](https://labex.io/labs/rhel-create-and-extract-tar-archives-588239) |

> Practice creating and extracting compressed tar archives using gzip and bzip2 compression methods on Red Hat Enterprise Linux 9. Master essential RHCSA 9 exam skills by working with tar, gzip, and bzip2 commands. Learn to efficiently compress, archive, and extract files, preparing you for the RHCSA 9 certification exam and real-world system administration tasks.

## Steps

1. Introduction
2. Create and Extract Compressed tar Archives *(checked)*
3. Summary

---

## 1. Introduction

In this challenge, you will create compressed tar archives of the `/home` directory using both gzip and bzip2 compression methods, and then extract them. This skill is essential for system administrators who need to efficiently backup and transfer large amounts of data.

### Environment

LabEx uses Red Hat Universal Base Image 9 (UBI9) to simulate the exam environment. It may not be identical to the actual RHCSA exam environment, but it provides a good representation of the tasks you'll encounter.

There are two users in the environment:

- `labex`: A standard user with sudo privileges, password: `labex`.
- `root`: The system administrator, password: `redhat`.

The challenge features real exam questions, along with explanations, requirements, and automated verification scripts to help you confirm task completion. It effectively simulates the knowledge areas covered in the RHCSA exam.

## 2. Create and Extract Compressed tar Archives

### Tasks

1. Create gzip and bzip2 compressed tar archives of the `/home` directory
2. List the contents of both archives
3. Extract both archives

### Requirements

- Perform all operations in the `/home/labex` directory
- Create the following archives:
  - Gzip-compressed: `/home/labex/home.tar.gz`
  - Bzip2-compressed: `/home/labex/home.tar.bz2`
- List the contents of both archives in `/home/labex`
- Extract both archives to `/home/labex/extracted`
- Use the `tar` command with appropriate options for all operations

### Example

After creating the gzip-compressed archive, listing its contents might look like this:

```
$ tar -tvf /home/labex/home.tar.gz
drwxr-xr-x root/root         0 2023-08-28 10:00 home/
drwx------ labex/labex       0 2023-08-28 10:00 home/labex/
-rw-r--r-- labex/labex     220 2023-08-28 10:00 home/labex/.bash_logout
-rw-r--r-- labex/labex    3771 2023-08-28 10:00 home/labex/.bashrc
-rw-r--r-- labex/labex     807 2023-08-28 10:00 home/labex/.profile
```

*This step is checked by the lab.*

## 3. Summary

In this challenge, you learned how to create compressed tar archives using both gzip and bzip2 compression methods, as well as how to list their contents and extract them. You practiced using the `tar` command with various options to perform these tasks in specific directories, enhancing your command-line skills and understanding of file compression techniques in Linux systems.

