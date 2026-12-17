# AWS Networking: End-to-End Build Guide

A single, ordered, step-by-step guide to build a **three-tier, two-AZ VPC** using only **free AWS networking services**.

- **Region used:** Asia Pacific (Mumbai) `ap-south-1`
- **Console path:** AWS Console > search **VPC**
- **Result:** public, private and database tiers in two Availability Zones, with an S3 gateway endpoint

> Read the cost notes at the end before you start. Always run the **Cleanup** section when you finish.

---

## 1. Services used and why they are free

| Order | Service | What it does in this workflow | Cost |
|---|---|---|---|
| 1 | **VPC** | Your private network | 🟢 Free |
| 2 | **Subnets** | Split the VPC into tiers and AZs | 🟢 Free |
| 3 | **Route Tables** | Decide where traffic goes | 🟢 Free |
| 4 | **Internet Gateway** | Door between the VPC and the internet | 🟢 Free (public IPv4 addresses are charged per hour) |
| 5 | **Security Groups** | Firewall for each server | 🟢 Free |
| 6 | **Network ACL** (optional) | Firewall for each subnet | 🟢 Free |
| 7 | **S3 Gateway Endpoint** | Private path from private subnets to S3 | 🟢 Free |
| 8 | **EC2** (optional test) | A test web server | 🟡 Small cost possible, terminate quickly |

**Not used (paid):** NAT Gateway, Interface Endpoints, Transit Gateway, VPN, Direct Connect, Network Firewall, Global Accelerator, Load Balancers, Route 53.

---

## 2. Build order diagram

Each box depends on the box before it. Follow this order.

```mermaid
flowchart TB
  S0["Step 0: Billing alert and region"] --> S1["Step 1: Create VPC"]
  S1 --> S2["Step 2: Create 6 Subnets"]
  S2 --> S3["Step 3: Create Route Tables and associate subnets"]
  S3 --> S4["Step 4: Create and attach Internet Gateway"]
  S4 --> S5["Step 5: Add internet route to public-rt"]
  S5 --> S6["Step 6: Create Security Groups"]
  S6 --> S7["Step 7: Network ACL (optional)"]
  S7 --> S8["Step 8: Create S3 Gateway Endpoint"]
  S8 --> S9["Step 9: Verify"]
  S9 --> S10["Step 10: Optional EC2 test"]
  S10 --> S11["Step 11: Cleanup"]
```

---

## 3. Final architecture and traffic workflow

```mermaid
flowchart TB
  U["User"] --> IGW["Internet Gateway"]
  subgraph VPC["VPC 10.0.0.0/16"]
    subgraph AZA["Availability Zone A"]
      PA["public-subnet-a 10.0.1.0/24<br/>web-sg"]
      RA["private-subnet-a 10.0.2.0/24<br/>app-sg"]
      DA["db-subnet-a 10.0.3.0/24<br/>db-sg"]
    end
    subgraph AZB["Availability Zone B"]
      PB["public-subnet-b 10.0.11.0/24<br/>web-sg"]
      RB["private-subnet-b 10.0.12.0/24<br/>app-sg"]
      DBB["db-subnet-b 10.0.13.0/24<br/>db-sg"]
    end
    EP["S3 Gateway Endpoint"]
  end
  IGW --> PA
  IGW --> PB
  PA --> RA --> DA
  PB --> RB --> DBB
  RA --> EP
  RB --> EP
  EP --> S3["Amazon S3"]
```

**How a request flows**
1. The user opens the web server's public IP.
2. The request enters through the **Internet Gateway**.
3. The **public route table** sends it to the public subnet.
4. **web-sg** allows port 80 and the request reaches the web server.
5. The web server talks to the app tier (**app-sg** allows 8080 only from web-sg).
6. The app tier talks to the database (**db-sg** allows 3306 only from app-sg).
7. The app tier reads S3 through the **gateway endpoint**, without using the internet.

---

## 4. Resource plan (names and values)

Use these exact names so every step matches.

| Resource | Name | Value |
|---|---|---|
| VPC | `three-tier-vpc` | `10.0.0.0/16` |
| Public subnet, AZ-a | `public-subnet-a` | `10.0.1.0/24`, `ap-south-1a` |
| Private subnet, AZ-a | `private-subnet-a` | `10.0.2.0/24`, `ap-south-1a` |
| DB subnet, AZ-a | `db-subnet-a` | `10.0.3.0/24`, `ap-south-1a` |
| Public subnet, AZ-b | `public-subnet-b` | `10.0.11.0/24`, `ap-south-1b` |
| Private subnet, AZ-b | `private-subnet-b` | `10.0.12.0/24`, `ap-south-1b` |
| DB subnet, AZ-b | `db-subnet-b` | `10.0.13.0/24`, `ap-south-1b` |
| Public route table | `public-rt` | route `0.0.0.0/0` to the IGW |
| Private route table | `private-rt` | local route only (plus S3 endpoint) |
| Internet gateway | `three-tier-igw` | attached to the VPC |
| Security groups | `web-sg`, `app-sg`, `db-sg` | see Step 6 |
| Gateway endpoint | `s3-gateway-endpoint` | S3, Gateway type |

---

## 5. Step-by-step instructions

### Step 0: Prepare (5 minutes)
1. **Set a billing alert:** Billing and Cost Management > **Budgets** > **Create budget** > *Monthly cost budget*. Enter a small amount (for example USD 5) and your email.
2. **Select the region:** top-right corner > **Asia Pacific (Mumbai) ap-south-1**. Use this region for every step.
3. **Note your public IP** (search "what is my IP"). You need it as `x.x.x.x/32` for the SSH rule.

### Step 1: Create the VPC
1. Open **VPC Console > Your VPCs > Create VPC**.
2. Choose **VPC only**.
   - Do **not** choose *VPC and more*. It can create a NAT Gateway, which costs money.
3. Fill in:
   - **Name tag:** `three-tier-vpc`
   - **IPv4 CIDR block:** *IPv4 CIDR manual input*
   - **IPv4 CIDR:** `10.0.0.0/16`
   - **IPv6 CIDR block:** *No IPv6 CIDR block*
   - **Tenancy:** *Default*
4. Click **Create VPC**.
5. Select the VPC > **Actions > Edit VPC settings** > tick **Enable DNS hostnames** > **Save**.

### Step 2: Create the six subnets
1. Open **VPC Console > Subnets > Create subnet**.
2. **VPC ID:** `three-tier-vpc`.
3. Fill in the first subnet, then click **Add new subnet** for each of the others:

| Subnet name | Availability Zone | IPv4 CIDR |
|---|---|---|
| `public-subnet-a` | `ap-south-1a` | `10.0.1.0/24` |
| `private-subnet-a` | `ap-south-1a` | `10.0.2.0/24` |
| `db-subnet-a` | `ap-south-1a` | `10.0.3.0/24` |
| `public-subnet-b` | `ap-south-1b` | `10.0.11.0/24` |
| `private-subnet-b` | `ap-south-1b` | `10.0.12.0/24` |
| `db-subnet-b` | `ap-south-1b` | `10.0.13.0/24` |

4. Click **Create subnet**.
5. Leave **Auto-assign public IPv4** turned **off** (avoids accidental public IP charges).

### Step 3: Create the route tables and associate subnets
1. Open **VPC Console > Route tables > Create route table**.
2. Create `public-rt` (VPC `three-tier-vpc`). Click **Create route table**.
3. Create `private-rt` in the same VPC.
4. Select `public-rt` > **Subnet associations > Edit subnet associations**.
   - Tick `public-subnet-a` and `public-subnet-b` > **Save associations**.
5. Select `private-rt` > **Subnet associations > Edit subnet associations**.
   - Tick `private-subnet-a`, `private-subnet-b`, `db-subnet-a`, `db-subnet-b` > **Save associations**.

> `public-rt` is not public yet. It becomes public in Step 5.

### Step 4: Create and attach the Internet Gateway
1. Open **VPC Console > Internet gateways > Create internet gateway**.
2. **Name tag:** `three-tier-igw` > **Create internet gateway**.
3. **Actions > Attach to VPC** > select `three-tier-vpc` > **Attach internet gateway**.
4. State must show **Attached**.

### Step 5: Add the internet route to `public-rt`
1. Open **Route tables**, select `public-rt`.
2. **Routes** tab > **Edit routes** > **Add route**.
   - **Destination:** `0.0.0.0/0`
   - **Target:** *Internet Gateway* > `three-tier-igw`
3. Click **Save changes**.

Now the two public subnets are truly public. `private-rt` must **not** have this route.

### Step 6: Create the security groups
Open **VPC Console > Security groups > Create security group**.

1. **web-sg**
   - Name: `web-sg`, Description: `Web tier`, VPC: `three-tier-vpc`
   - Inbound rule 1: **HTTP**, port 80, Source **Anywhere-IPv4** (`0.0.0.0/0`)
   - Inbound rule 2: **SSH**, port 22, Source **My IP**
   - Outbound: keep the default
   - Click **Create security group**
2. **app-sg**
   - Name: `app-sg`, same VPC
   - Inbound rule: **Custom TCP**, port `8080`, Source = *Custom* > type `web-sg` and select it
3. **db-sg**
   - Name: `db-sg`, same VPC
   - Inbound rule: **MYSQL/Aurora** (port 3306), Source = *Custom* > `app-sg`

### Step 7: Network ACL (optional extra layer)
1. Open **VPC Console > Network ACLs > Create network ACL**. Name `public-nacl`, VPC `three-tier-vpc`.
2. **Inbound rules > Edit inbound rules**, add:
   - `100` HTTP (80), `0.0.0.0/0`, **Allow**
   - `110` SSH (22), *your IP*`/32`, **Allow**
   - `120` Custom TCP `1024-65535`, `0.0.0.0/0`, **Allow**
3. **Outbound rules > Edit outbound rules**, add:
   - `100` HTTP (80), `0.0.0.0/0`, **Allow**
   - `110` HTTPS (443), `0.0.0.0/0`, **Allow**
   - `120` Custom TCP `1024-65535`, `0.0.0.0/0`, **Allow**
4. **Subnet associations > Edit subnet associations** > tick `public-subnet-a` and `public-subnet-b` > **Save**.

> NACLs are stateless. Without the `1024-65535` rules, replies are blocked.

### Step 8: Create the S3 Gateway Endpoint
1. Open **VPC Console > Endpoints > Create endpoint**.
2. **Name tag:** `s3-gateway-endpoint`.
3. **Service category:** *AWS services*.
4. In the search box type `s3` and pick the service ending in `.s3` with **Type = Gateway**.
   - Do **not** pick the *Interface* type. It is paid.
5. **VPC:** `three-tier-vpc`.
6. **Route tables:** tick **`private-rt`** only.
7. **Policy:** *Full access*.
8. Click **Create endpoint** and wait for **Available**.

### Step 9: Verify (no servers needed)
Tick each item:
- [ ] VPC `three-tier-vpc` is **Available**, DNS hostnames enabled
- [ ] 6 subnets exist, 3 in `ap-south-1a` and 3 in `ap-south-1b`
- [ ] `public-rt` has `0.0.0.0/0 -> igw-xxxx` (Active) and is linked to both public subnets
- [ ] `private-rt` has **no** IGW route and is linked to 4 subnets
- [ ] `private-rt` has a route `pl-xxxxxxxx -> vpce-xxxxxxxx` (the S3 endpoint)
- [ ] `web-sg`, `app-sg`, `db-sg` have the correct inbound rules
- [ ] IGW state is **Attached**

### Step 10: Optional test with a web server (small cost)
Only do this if you accept a small cost. **Terminate the server within minutes.**

1. **EC2 > Launch instance**. Name `web-server`, **Amazon Linux 2023**, the smallest instance type eligible for your account's free tier.
2. **Network settings > Edit:**
   - VPC: `three-tier-vpc`
   - Subnet: `public-subnet-a`
   - **Auto-assign public IP:** *Enable*
   - Security group: select existing `web-sg`
3. **Advanced details > User data**, paste:

```bash
#!/bin/bash
dnf install -y httpd
echo "<h1>Hello from my three-tier VPC</h1>" > /var/www/html/index.html
systemctl enable --now httpd
```

4. Click **Launch instance**, wait for **2/2 checks passed**.
5. Open `http://<public-ip>` in a browser. You should see the hello page.
6. Take a screenshot for your repo, then **terminate the instance immediately** (Step 11).

### Step 11: Cleanup (reverse order)
Delete in this order. Dependencies prevent deleting things out of order.

```mermaid
flowchart TB
  C1["1. Terminate EC2 instance"] --> C2["2. Release any Elastic IP"]
  C2 --> C3["3. Delete S3 gateway endpoint"]
  C3 --> C4["4. Delete all 6 subnets"]
  C4 --> C5["5. Delete custom NACL"]
  C5 --> C6["6. Delete security groups: db-sg, app-sg, web-sg"]
  C6 --> C7["7. Detach and delete Internet Gateway"]
  C7 --> C8["8. Delete public-rt and private-rt"]
  C8 --> C9["9. Delete the VPC"]
```

1. **EC2 > Instances:** select the instance > **Instance state > Terminate**. Wait for **Terminated**.
2. **EC2 > Elastic IPs:** release any address you created.
3. **VPC > Endpoints:** select `s3-gateway-endpoint` > **Actions > Delete VPC endpoints**.
4. **VPC > Subnets:** select all 6 > **Actions > Delete subnet**.
5. **VPC > Network ACLs:** delete `public-nacl`.
6. **VPC > Security groups:** delete `db-sg`, then `app-sg`, then `web-sg` (they reference each other).
7. **VPC > Internet gateways:** `three-tier-igw` > **Actions > Detach from VPC**, then **Delete internet gateway**.
8. **VPC > Route tables:** delete `public-rt` and `private-rt`.
9. **VPC > Your VPCs:** select `three-tier-vpc` > **Actions > Delete VPC**.
10. Final check: **EC2 > Instances**, **Volumes** and **Elastic IPs** are empty in `ap-south-1`.

---

## 6. Cost safety summary

- VPC, subnets, route tables, IGW, security groups, NACLs and gateway endpoints are **free**.
- **Public IPv4 addresses are charged per hour**, including the one on a test EC2 instance.
- An EC2 instance can cost money even if you think it is free-tier. Check **Billing > Free Tier** for your account.
- Never create: NAT Gateway, Interface Endpoints, Transit Gateway, VPN, Load Balancers.
- Check the **Billing** page the day after your lab. Costs can appear with a delay.
- AWS pricing and free-tier rules change, so verify on the [AWS pricing pages](https://aws.amazon.com/pricing/).

## 7. Common problems

| Problem | Likely cause | Fix |
|---|---|---|
| Web page does not open | No internet route, no public IP, or SG blocks port 80 | Check Step 5, public IP setting and `web-sg` |
| Page works without NACL but not with it | Missing ephemeral port rules | Add rule `120` in both directions |
| Cannot delete the VPC | Resources still attached | Follow the cleanup order |
| Cannot delete a security group | Another group references it | Delete `db-sg`, then `app-sg`, then `web-sg` |
| S3 access from a private subnet fails | Endpoint not linked to `private-rt` | Re-check Step 8, step 6 |
