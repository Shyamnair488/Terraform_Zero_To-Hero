# Module 07 - Provisioners, meta-arguments & user data

> **Goal:** run scripts and copy files during resource creation, know why provisioners are a *last resort*, and bootstrap EC2 properly with **user data**.

**Time:** 3 hours | **Cost:** ~ $0.01/h per t3.micro

## Contents
[1. Understanding provisioners](#1-understanding-provisioners) | [2. file, local-exec, remote-exec](#2-the-three-provisioners) |
[3. When to use and when not to](#3-when-to-use-and-when-not-to-use-provisioners) | [4. Meta-arguments](#4-meta-arguments-your-handwritten-note) |
[5. User data with EC2](#5-user-data-with-aws-ec2) | [6. Hands-on](#6-hands-on) | [7. Exercises](#7-exercises)

## 1. Understanding provisioners

A **provisioner** runs a script or copies a file **as part of a resource's creation (or destruction)**. Terraform's normal job is calling APIs;
provisioners are the escape hatch for "and then do this thing on the machine".

```mermaid
flowchart LR
    C["Resource created<br/>(e.g. EC2 is running)"] --> F["file<br/>copy files"] --> R["remote-exec<br/>run on the server"] --> L["local-exec<br/>run on your laptop"]
    C -. "when = destroy" .-> D["destroy-time provisioner"]
```

* Provisioners are declared **inside** a resource block.
* They run **once** (at create, or at destroy with `when = destroy`) - **not** on later `apply`s.
* If a provisioner fails, the resource is marked **tainted** (recreated next apply) unless `on_failure = continue`.
* They are **not shown in the plan** - Terraform can't predict what a script will do.

## 2. The three provisioners

| Provisioner | Runs where | Needs connection? | Typical use |
|---|---|---|---|
| **`file`** | copies from your machine -> the remote host | yes (SSH/WinRM) | upload config, scripts, certs |
| **`remote-exec`** | on the remote host | yes | install packages, start services |
| **`local-exec`** | on the machine running Terraform | no | call `aws`/`kubectl`/`ansible-playbook`, write inventory files |

```hcl
resource "aws_instance" "web" {
  # ...
  connection {                       # how to reach the server
    type        = "ssh"
    user        = "ec2-user"
    private_key = tls_private_key.demo.private_key_openssh
    host        = self.public_ip     # `self` = this resource (you can't reference it by name inside itself)
  }
  provisioner "file"        { source = "app.conf"  destination = "/tmp/app.conf" }
  provisioner "remote-exec" { inline = ["sudo dnf install -y nginx", "sudo systemctl enable --now nginx"] }
  provisioner "local-exec"  { command = "echo ${self.public_ip} >> ips.txt" }
}
```
Common provisioner arguments: `when = destroy`, `on_failure = continue | fail`, `environment {}`, `interpreter`, `working_dir`.

`terraform_data` (built in, replaces `null_resource`) is a "do-nothing" resource that exists just to host provisioners; use `triggers_replace` to re-run them.

## 3. When to use and when not to use provisioners

HashiCorp's own guidance: **provisioners are a last resort.**

| Prefer this | Instead of provisioner for... |
|---|---|
| `user_data` / cloud-init | first-boot installs |
| Pre-baked images (**Packer**, EC2 Image Builder) | slow installs, immutable infrastructure |
| **Ansible** / config management | ongoing configuration ([project 07](../10-projects/07-terraform-ansible/README.md)) |
| Native provider resources | anything with an API (S3 objects, IAM, DNS ...) |

Legitimate uses: bootstrapping a **tool Terraform can't reach through an API** (e.g. `local-exec` running `kubectl` or `ansible-playbook`),
cleanup commands, or quick demos like this module.

## 4. Meta-arguments (your handwritten note)

Meta-arguments are special arguments available on **any** resource (and several on modules):

| Meta-argument | Purpose | Example |
|---|---|---|
| `depends_on` | explicit dependency | `depends_on = [aws_internet_gateway.gw]` |
| `count` | N copies | `count = 3` |
| `for_each` | one per map key / set item | `for_each = toset(var.names)` |
| `provider` | pick an aliased provider | `provider = aws.west` |
| `lifecycle` | customise create/replace/destroy | see below |

```hcl
lifecycle {
  create_before_destroy = true          # zero-downtime replacement
  prevent_destroy       = true          # error if a plan would destroy it (protect databases)
  ignore_changes        = [tags, desired_capacity]   # don't fight external changes
  replace_triggered_by  = [aws_launch_template.lt.latest_version]
  precondition  { condition = ...  error_message = "..." }   # check BEFORE
  postcondition { condition = ...  error_message = "..." }   # check AFTER
}
```
Also valid in modules: `count`, `for_each`, `providers`, `depends_on`.
Hands-on: [`examples/02-meta-arguments`](examples/02-meta-arguments/)

## 5. User data with AWS EC2

**User data** is a script (or cloud-init config) passed to EC2. The instance runs it **once, as root, at first boot** - no SSH, no open ports.

```mermaid
sequenceDiagram
    participant T as Terraform
    participant E as EC2 API
    participant I as Instance
    T->>E: RunInstances(user_data=script)
    E->>I: boot
    I->>I: cloud-init runs script (as root)
    I->>I: logs -> /var/log/cloud-init-output.log
    T-->>T: apply complete (does NOT wait for the script!)
```

Three ways to pass it:
```hcl
user_data = file("${path.module}/bootstrap.sh")                         # your Lab 01
user_data = <<-EOF ... EOF                                               # your webserver project
user_data = templatefile("${path.module}/install.sh.tftpl", { env = var.env })   # variables injected
user_data_replace_on_change = true     # changing the script REPLACES the instance (default: ignored for running instances)
```
Debug a failing user data: `sudo cat /var/log/cloud-init-output.log` and `sudo cat /var/log/user-data.log`.

| Gotcha | Fix |
|---|---|
| Script changed but nothing happened | user data only runs at **first boot** -> `user_data_replace_on_change = true` or `-replace` |
| `${var}` in a `.tftpl` vs shell `$VAR` | In templates, write shell variables as `$${VAR}` |
| Windows line endings (`\r\n`) break the shebang | save scripts with LF endings (`.editorconfig` in this repo does this) |
| Apply finished but site is down | the script is still running - wait 2-5 min |
| App build runs out of memory | bigger instance or add swap (see Villa Haven bootstrap) |

## 6. Hands-on

| Example | Needs AWS | What it shows |
|---|---|---|
| [`01-local-exec`](examples/01-local-exec/) | no | local-exec, triggers, destroy-time, on_failure |
| [`02-meta-arguments`](examples/02-meta-arguments/) | no | depends_on, lifecycle, replace_triggered_by |
| [`03-ec2-file-and-remote-exec`](examples/03-ec2-file-and-remote-exec/) | yes | file + remote-exec over SSH |
| [`04-ec2-user-data-templatefile`](examples/04-ec2-user-data-templatefile/) | yes | user data, templatefile |
| Your [Lab 01](../labs/lab-01-ec2-user-data/) | yes | `file("bootstrapscript.sh")`, builds a Vite React app on EC2 |
| Your [web server project](../10-projects/02-ec2-webserver-setup/) | yes | inline user data + generated key pair |

## 7. Exercises
1. Run example 01 twice without changing anything. Does the provisioner run again? Why/why not?
2. Make the `remote-exec` in example 03 fail (typo in a command). What state is the instance in afterwards? Fix and re-apply.
3. Convert the inline user data in example 04 to `file()`. What do you lose?
4. Which lifecycle setting would you use on a production database, and why?

<details><summary>Answers</summary>

1. No - provisioners run only at create/destroy (or when `triggers_replace` changes).
2. Tainted (marked for replacement); the next apply destroys and recreates it.
3. You lose variable injection (use `templatefile`).
4. `prevent_destroy = true`, plus backups.
</details>

**Next:** [Module 08 - Workspaces & environments](../08-workspaces-and-environments/README.md)
