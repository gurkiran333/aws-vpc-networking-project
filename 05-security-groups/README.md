# Security Groups  
**🟢 Free (hands-on)**

> **In one line:** A virtual firewall for each server. It decides which traffic is allowed in and out.

## What is it?
A security group is a virtual firewall attached to an instance (technically to its network interface). It is **stateful**: if a request is allowed in, the reply is automatically allowed out.

## Why does it exist?
Opening a server to the whole world is dangerous. Security groups let you allow **only** the traffic you need (for example web traffic on port 80) and block everything else. They follow the principle of **least privilege**.

## When should you use it?
- On every EC2 instance, RDS database, load balancer and endpoint.
- To let one tier talk to another (web to app, app to database).

## When should you NOT use it?
- You cannot use a security group to **block** a specific IP (there are no deny rules). Use a Network ACL for that.

## Key benefits
- Stateful: reply traffic is automatically allowed.
- Can reference another security group instead of IP addresses, so rules keep working when IPs change.
- Changes apply instantly.
- Free.

## Key concepts
| Term | Meaning |
|---|---|
| **Inbound / Outbound** | Rules for traffic coming in and going out. |
| **Stateful** | If a request is allowed in, the reply is allowed out automatically (and the other way round). |
| **Allow-only** | Only allow rules exist. Anything not allowed is denied. |
| **SG reference** | Source can be another security group. Example: database accepts port 3306 only from `app-sg`. |
| **Default behaviour** | New group: no inbound allowed, all outbound allowed. |

## Real-world example
Used on every EC2, RDS and load balancer. A common pattern is: the database only accepts traffic from the web server's security group.

**Scenario:** Three groups protect three tiers: `web-sg` accepts web traffic from the internet, `app-sg` accepts traffic only from `web-sg`, and `db-sg` accepts traffic only from `app-sg`. A hacker on the internet cannot talk to the database directly.

## Diagram
```mermaid
flowchart LR
  I["Internet"] -->|"port 80"| W["web-sg"]
  M["My IP"] -->|"port 22"| W
  W --> E1["Web server"]
  E1 -->|"port 8080 from web-sg"| A["app-sg"]
  A --> E2["App server"]
  E2 -->|"port 3306 from app-sg"| D["db-sg"]
  D --> E3["Database"]
```

## How it works
1. Only **allow** rules exist. Everything not allowed is denied.
2. Rules can use an IP range or *another security group* as the source.
3. Changes apply immediately.
4. Default: all inbound denied, all outbound allowed.

## Hands-on steps (AWS Console)
**Before you start:** Module 01 completed.

1. Open **VPC Console > Security groups > Create security group**.
2. **web-sg:**
   - Security group name: `web-sg`
   - Description: `Web tier`
   - VPC: `demo-vpc`
   - Inbound rule 1: Type **HTTP**, Source **Anywhere-IPv4** (`0.0.0.0/0`)
   - Inbound rule 2: Type **SSH**, Source **My IP**
   - Outbound: leave the default (all traffic)
   - Click **Create security group**
3. **app-sg:** create a new group, same VPC.
   - Inbound rule: Type **Custom TCP**, Port range `8080`, Source = **Custom**, then start typing `web-sg` and pick it from the list
4. **db-sg:** create a new group, same VPC.
   - Inbound rule: Type **MYSQL/Aurora** (port 3306), Source = **Custom** > `app-sg`
5. Open each group and check the **Inbound rules** tab.

## Verify it works
- `web-sg` allows 80 from anywhere and 22 only from your IP.
- `app-sg` allows 8080 only from `web-sg`.
- `db-sg` allows 3306 only from `app-sg`.

## Common mistakes and troubleshooting
- Opening SSH (22) or RDP (3389) to `0.0.0.0/0`.
- Using IP addresses where a security group reference would be safer.
- Editing the default security group instead of creating your own.
- Trying to add a deny rule (not possible).

## Cleanup (do this when finished)
1. Delete `db-sg` first, then `web-sg` (a group cannot be deleted while another group references it).

## Cost note
Security groups are free.

## Interview questions
**Q: Security group vs NACL?**  
A: Security group: instance level, stateful, allow rules only. NACL: subnet level, stateless, allow and deny rules.

**Q: Can a security group deny traffic?**  
A: No, it has only allow rules.

---
[Previous: Internet Gateway (IGW)](../04-internet-gateway/README.md) | [Next: Network ACL (NACL)](../06-network-acl/README.md)
