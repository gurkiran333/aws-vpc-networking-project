# Single AZ vs Multi-AZ

## What is an Availability Zone (AZ)?
A region (like Mumbai `ap-south-1`) is made of several **Availability Zones**. Each AZ is one or more separate data centres with its own power, cooling and network. They are close enough for fast connections, but far enough that one failure (power cut, fire, network fault) usually affects only one AZ.

A **subnet always lives in exactly one AZ**. So "multi-AZ" simply means: create the same subnets in two or more AZs and place your servers in them.

## Comparison

| | Single AZ | Multi-AZ |
|---|---|---|
| **If one AZ fails** | Your app is down | Your app keeps running from the other AZ |
| **Subnets** | One set | One set per AZ (still free) |
| **Servers** | Fewer, cheaper | At least one per AZ, so the compute cost is higher |
| **Complexity** | Simple | Slightly more (load balancer, data replication) |
| **Good for** | Labs, learning, dev/test | Production and anything users depend on |

## What does an AZ failure look like?

```mermaid
flowchart TB
  U["Users"] --> LB["Load Balancer (spans both AZs)"]
  subgraph AZA["AZ-a (FAILED)"]
    A1["Web server A"]
  end
  subgraph AZB["AZ-b (healthy)"]
    B1["Web server B"]
  end
  LB -. "health check fails" .-> A1
  LB --> B1
```

The load balancer notices that AZ-a stopped responding and sends all traffic to AZ-b.

## Layout used in this repo

| Tier | AZ-a | AZ-b |
|---|---|---|
| Public | `10.0.1.0/24` | `10.0.11.0/24` |
| Private | `10.0.2.0/24` | `10.0.12.0/24` |
| Database | `10.0.3.0/24` | `10.0.13.0/24` |

Tip: use a clear pattern. Here the third number is `1, 2, 3` for AZ-a and `11, 12, 13` for AZ-b, so you can tell the tier and AZ from the IP.

## Cost impact

| Item | Cost effect of going multi-AZ |
|---|---|
| Extra subnets, route tables, security groups | **Free** |
| Extra EC2 servers (one per AZ) | You pay for each instance |
| Database with Multi-AZ replica (RDS) | Roughly double the database cost |
| NAT Gateway | Best practice is **one per AZ**, so the cost doubles (paid, theory only in this repo) |
| Traffic between AZs | Charged per GB, which is small for tests but can grow in production |
| Load balancer | Needs subnets in at least 2 AZs (paid, theory only) |

## Rule of thumb
- **Learning and labs:** design the network across 2 AZs (it is free), but launch only one test server.
- **Production:** at least 2 AZs for every tier that users depend on. Some critical systems use 3.

## Related modules
- [Subnets](../02-subnets/README.md)
- [Route Tables](../03-route-tables/README.md)
- [NAT Gateway](../11-nat-gateway/README.md)
- [Elastic Load Balancing](../19-elastic-load-balancing/README.md)
- [Final project](../projects/three-tier-vpc/README.md)
