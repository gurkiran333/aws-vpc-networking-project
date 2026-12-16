# Route Tables  
**🟢 Free (hands-on)**

> **In one line:** The rulebook that tells network traffic where to go. It is what makes a subnet public or private.

## What is it?
A route table is a list of rules that tells network traffic where to go. Each subnet is associated with exactly one route table.

## Why does it exist?
A VPC needs to know where to send each packet: to another server in the VPC, to the internet, to a VPN, or to a peered VPC. Route tables hold those rules. Change a rule and you change the whole behaviour of a subnet.

## When should you use it?
- Always. Every subnet is associated with a route table.
- When you add an Internet Gateway, NAT Gateway, VPC endpoint, peering or VPN, you add routes.

## When should you NOT use it?
- Never skip it. But avoid putting an internet route in the **main** route table, because every new subnet would become public by default.

## Key benefits
- Full control over traffic paths.
- Easy to create public and private tiers.
- Different subnets can have different routes.
- Route tables are **free**.

## Key concepts
| Term | Meaning |
|---|---|
| **Local route** | Always present: lets everything inside the VPC talk to each other. Cannot be removed. |
| **Destination / Target** | A rule says: traffic going to *destination* (a CIDR) is sent to *target* (IGW, NAT, endpoint, peering, etc.). |
| **Longest prefix match** | If several routes match, the **most specific** one wins (`10.0.1.0/24` beats `10.0.0.0/16`). |
| **Main route table** | The default table. Subnets with no explicit association use it. |
| **Blackhole** | A route whose target was deleted. Traffic to it is dropped. |

## Real-world example
Route tables decide what is public and what is private. They are also used to send traffic to peering connections, endpoints and VPNs.

**Scenario:** `public-rt` has the route `0.0.0.0/0 -> Internet Gateway`, so the web server can talk to the internet. `private-rt` has only the local route, so the database can never be reached from outside.

## Diagram
```mermaid
flowchart LR
  PUB["Public Subnet"] --> PRT["public-rt<br/>10.0.0.0/16 to local<br/>0.0.0.0/0 to IGW"]
  PRI["Private Subnet"] --> VRT["private-rt<br/>10.0.0.0/16 to local only"]
```

## How it works
1. Every route table has a **local** route so resources inside the VPC can talk to each other.
2. AWS picks the **most specific** matching route (longest prefix wins).
3. A route `0.0.0.0/0 -> Internet Gateway` makes a subnet public.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 and 02 completed.

1. Open **VPC Console > Route tables > Create route table**.
2. Name: `public-rt`, VPC: `demo-vpc`. Click **Create route table**.
3. Repeat to create `private-rt` in the same VPC.
4. Select `public-rt`, open the **Subnet associations** tab, click **Edit subnet associations**.
   - Tick `public-subnet-a` **and** `public-subnet-b`
   - Click **Save associations**
5. Select `private-rt`, open **Subnet associations > Edit subnet associations**.
   - Tick `private-subnet-a`, `private-subnet-b`, `db-subnet-a` and `db-subnet-b`
   - Click **Save associations**
6. Open the **Routes** tab of each table and check that the `10.0.0.0/16 -> local` route exists.
7. (The internet route is added in module 04.)
   - Only **two** route tables are needed even with two AZs, because subnets of the same type behave the same way.

## Verify it works
- `public-rt` is linked to both public subnets.
- `private-rt` is linked to the four private and DB subnets.
- Both tables show the `local` route.

## Common mistakes and troubleshooting
- Adding the internet route to the **main** route table. All unassociated subnets become public.
- Forgetting to associate the subnet with the right table.
- Adding a peering route on only one side.
- Leaving blackhole routes after deleting a gateway or endpoint.

## Cleanup (do this when finished)
1. Remove subnet associations, then **Actions > Delete route table** (the main route table cannot be deleted).

## Cost note
Route tables are free.

## Interview questions
**Q: What makes a subnet public?**  
A: A route `0.0.0.0/0` to an Internet Gateway in its route table.

**Q: Which route wins if two routes match?**  
A: The most specific one (longest prefix).

---
[Previous: Subnets](../02-subnets/README.md) | [Next: Internet Gateway (IGW)](../04-internet-gateway/README.md)
