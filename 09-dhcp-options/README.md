# DHCP Option Sets and DNS Settings  
**🟢 Free (hands-on)**

> **In one line:** Controls which DNS servers and domain name your instances receive when they start.

## What is it?
DHCP option sets tell instances in a VPC which DNS servers and domain name to use. VPC also has two DNS switches: *DNS resolution* and *DNS hostnames*.

## Why does it exist?
Every instance needs to know which DNS server to ask and which domain suffix to use. AWS provides sensible defaults, but companies often want their own domain names (like `corp.internal`) or their own DNS servers. DHCP option sets let you set this for the whole VPC.

## When should you use it?
- You use a custom internal domain name.
- You run your own DNS servers or Active Directory.
- You need custom NTP (time) servers.

## When should you NOT use it?
- Most simple projects. The default option set works fine.

## Key benefits
- Central control of DNS and domain settings.
- No need to configure each instance by hand.
- Free.

## Key concepts
| Term | Meaning |
|---|---|
| **domain-name** | The search domain added to hostnames, for example `demo.internal`. |
| **domain-name-servers** | DNS servers to use. `AmazonProvidedDNS` is the built-in resolver. |
| **ntp-servers** | Optional time servers. |
| **AmazonProvidedDNS** | The VPC resolver, always at the VPC base address plus 2 (for `10.0.0.0/16` it is `10.0.0.2`). |
| **DNS resolution / hostnames** | VPC switches that must be ON for private DNS names and private hosted zones to work. |
| **Immutable** | You cannot edit an option set. Create a new one and associate it. |

## Real-world example
Used for custom domain names inside a company network, or when you run your own DNS server.

**Scenario:** A company uses Active Directory with the domain `corp.example.com`. A DHCP option set points all instances to the AD DNS servers so they can join the domain automatically.

## Diagram
```mermaid
flowchart LR
  D["DHCP Option Set<br/>domain-name, dns-servers"] --> V["VPC"]
  V --> E["New EC2 instance"]
  E -->|"gets DNS settings at boot"| DNS["AmazonProvidedDNS"]
```

## How it works
1. A VPC is linked to one option set at a time.
2. New instances read the settings when they get their IP.
3. The default set uses `AmazonProvidedDNS`.
4. You cannot edit a set, you create a new one and associate it.

## Hands-on steps (AWS Console)
**Before you start:** Module 01 completed.

1. Open **VPC Console > DHCP option sets > Create DHCP option set**.
2. Fill in:
   - Name: `demo-dhcp`
   - Domain name: `demo.internal`
   - Domain name servers: `AmazonProvidedDNS`
   - Leave the others empty
3. Click **Create DHCP option set**.
4. Open **Your VPCs**, select `demo-vpc`, click **Actions > Edit DHCP option set**, choose `demo-dhcp`, click **Save**.
5. Check **Actions > Edit VPC settings** and make sure **Enable DNS resolution** and **Enable DNS hostnames** are ticked.

## Verify it works
- `demo-vpc` details show `demo-dhcp` as the DHCP option set.
- The option set page lists the domain name `demo.internal`.

## Common mistakes and troubleshooting
- Setting a custom DNS server that cannot resolve AWS service names.
- Trying to edit an existing option set.
- Turning off DNS resolution and breaking name lookups.
- Forgetting that changes apply to instances only when they renew their lease or restart.

## Cleanup (do this when finished)
1. Associate `demo-vpc` back to its original option set.
2. Delete `demo-dhcp`.

## Cost note
DHCP option sets are free.

## Interview questions
**Q: Can you edit a DHCP option set?**  
A: No. Create a new set and associate it with the VPC.

**Q: What is the Amazon-provided DNS address?**  
A: The VPC base IP plus 2.

---
[Previous: VPC Peering](../08-vpc-peering/README.md) | [Next: IPv6 and Egress-Only Internet Gateway](../10-ipv6-and-egress-only-igw/README.md)
