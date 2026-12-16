# Network ACL (NACL)  
**🟢 Free (hands-on)**

> **In one line:** A second firewall at the subnet level. Stateless, with allow **and deny** rules checked in number order.

## What is it?
A NACL is a firewall at the **subnet** level. Unlike security groups it is **stateless**, so you must allow both the request and the reply, and rules are checked in number order.

## Why does it exist?
Security groups protect individual servers but cannot deny. Sometimes you need to **block a specific IP range for a whole subnet** or add an extra safety net in case a security group is misconfigured. That is the NACL's job.

## When should you use it?
- You need to explicitly **deny** traffic (block a bad IP range).
- Compliance requires a subnet-level control.
- Defense in depth: a second layer on top of security groups.

## When should you NOT use it?
- Simple labs and small apps. The default NACL allows everything, and security groups are usually enough.
- Do not build complex NACLs unless required, because stateless rules are easy to get wrong.

## Key benefits
- Explicit deny rules.
- Protects the whole subnet at once.
- Extra layer if a security group is wrong.
- Free.

## Key concepts
| Term | Meaning |
|---|---|
| **Stateless** | Replies are **not** automatically allowed. You must allow the request and the reply. |
| **Rule number** | Rules are checked lowest to highest. First match wins. Use gaps (100, 110, 120) so you can insert later. |
| **Ephemeral ports** | Replies come back on temporary ports **1024-65535**, so you must allow them. |
| **Default NACL** | Allows all traffic in and out. |
| **Custom NACL** | A new NACL denies **everything** until you add allow rules. |
| **Association** | A subnet has exactly one NACL. One NACL can serve many subnets. |

## Real-world example
An extra layer of defence, for example to block a specific bad IP range for a whole subnet.

**Scenario:** A company sees attacks from one IP range. A NACL rule with a low number denies that range for the public subnet. Security groups could not do this.

## Diagram
```mermaid
flowchart LR
  I["Internet"] --> N["Network ACL<br/>(subnet level, stateless)"]
  N --> S["Security Group<br/>(instance level, stateful)"]
  S --> E["EC2"]
```

## How it works
1. Rules are evaluated from the lowest number to the highest.
2. The first matching rule wins.
3. A final `*` rule denies everything that did not match.
4. Replies use **ephemeral ports** 1024-65535, so you need a rule for them.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 to 04 completed.

1. Open **VPC Console > Network ACLs > Create network ACL**. Name `public-nacl`, VPC `demo-vpc`, click **Create**.
2. Select it, open **Inbound rules > Edit inbound rules** and add:
   - Rule `100`: HTTP (80), source `0.0.0.0/0`, **Allow**
   - Rule `110`: SSH (22), source *your IP*`/32`, **Allow**
   - Rule `120`: Custom TCP, ports `1024-65535`, source `0.0.0.0/0`, **Allow**
   - Click **Save changes**
3. Open **Outbound rules > Edit outbound rules** and add:
   - Rule `100`: HTTP (80), destination `0.0.0.0/0`, **Allow**
   - Rule `110`: HTTPS (443), destination `0.0.0.0/0`, **Allow**
   - Rule `120`: Custom TCP, ports `1024-65535`, destination `0.0.0.0/0`, **Allow**
   - Click **Save changes**
4. Open **Subnet associations > Edit subnet associations**, tick `public-subnet-a` and `public-subnet-b`, click **Save changes**.
   - This takes effect immediately.

## Verify it works
- Both public subnets now list `public-nacl` as their network ACL.
- Each direction shows your allow rules and a final `*` deny rule.
- Experiment: delete rule 120 and note that a web request would fail even though port 80 is allowed. Add it back.

## Common mistakes and troubleshooting
- Forgetting ephemeral port rules, so the website opens only in one direction and times out.
- Allowing inbound but not outbound (or the reverse).
- Putting a deny rule with a higher number than an allow rule (the allow is matched first).
- Attaching a custom NACL without any rules, which blocks everything.

## Cleanup (do this when finished)
1. Associate the subnet back to the **default** NACL.
2. Delete `public-nacl`.

## Cost note
Network ACLs are free.

## Interview questions
**Q: Why must you open ports 1024-65535 in a NACL?**  
A: NACLs are stateless, so reply traffic uses ephemeral ports and needs its own rule.

**Q: Which firewall is checked first for incoming traffic?**  
A: The NACL (subnet level), then the security group.

---
[Previous: Security Groups](../05-security-groups/README.md) | [Next: Gateway VPC Endpoints (S3 and DynamoDB)](../07-vpc-endpoints-gateway/README.md)
