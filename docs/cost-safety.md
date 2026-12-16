# Cost Safety Guide

Do this **once** before running any lab. Take 10 minutes, it can save you a bill.

## 1. Set up billing alerts
1. Open **Billing and Cost Management > Budgets > Create budget**.
2. Choose a **monthly cost budget** (for example USD 1 or 5) and add your email for alerts at 80% and 100%.
3. In **Billing preferences**, turn on **Receive Billing Alerts** and Free Tier usage alerts if shown.

## 2. Check your free-tier status
Open **Billing > Free Tier** to see what your account actually gets. Rules differ between account types, so do not assume.

## 3. Golden rules
- Use **one region** only (for example `ap-south-1`).
- Tag every resource with `Project = aws-networking-simplified`.
- **Never create**: NAT Gateway, Interface Endpoints, Transit Gateway, VPN, Direct Connect, Network Firewall, Global Accelerator, Load Balancers, hosted zones.
- Public IPv4 addresses are charged per hour, including on EC2 instances. Keep test instances running for minutes, not days.
- Terminate EC2 instances when finished. A stopped instance still costs for its EBS volume and any Elastic IP.
- Do not leave Elastic IPs unattached.
- Do not run large data transfers across AZs, regions, or to the internet.

## 4. Cleanup checklist (run after every lab)
- [ ] EC2 instances terminated
- [ ] Elastic IPs released
- [ ] VPC endpoints deleted
- [ ] Peering connections deleted
- [ ] Internet gateway detached and deleted
- [ ] Custom route tables, subnets, security groups, NACLs deleted
- [ ] Extra VPCs deleted (the default VPC can stay)
- [ ] Check **VPC > Elastic IPs**, **EC2 > Instances**, **EC2 > Volumes** in every region you used

## 5. Next-day check
Open **Billing > Bills** and **Cost Explorer** the day after a lab. Costs can appear with a delay.

## 6. Search for leftovers
Use **Resource Explorer** or **Tag Editor** and search by your project tag to find resources you forgot.
