# Tailscale Bastion host on AWS


### Creating tailscale token
https://console.tailscale.com/admin/settings/keys

Lets devs reach private IPs in the VPC (SSH, DBs, internal apps) straight from their laptops, with no bastion hop.
 
```
dev laptop (Tailscale) --> subnet router EC2 (public subnet) --> private EC2 / RDS
```
 
Replace `10.0.0.0/16` with your real VPC CIDR everywhere below.
 
## 1. Launch the bastion instance
 
- Small instance (t4g.nano / t3.micro), Amazon Linux 2023
- Private subnet with Nat Gateway
- Security group: **no inbound rules** 
 
## 2. Install Tailscale on the bastion
 
```bash
curl -fsSL https://tailscale.com/install.sh | sh
```
 
## 3. Enable IP forwarding
 
```bash
echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf
sysctl net.ipv4.ip_forward   # should print: net.ipv4.ip_forward = 1
```
 
## 4. Advertise the VPC route
 
```bash
sudo tailscale up --advertise-routes=10.0.0.0/16
```
 
Open the printed URL and authenticate.
 
If you get `requires mentioning all non-default flags`, re-run with the flags it lists, e.g.:
 
```bash
sudo tailscale up --advertise-routes=10.0.0.0/16 --ssh
```
 
## 5. Approve the route
 
Tailscale admin console -> **Machines** -> router -> **⋯** -> **Edit route settings** -> tick `10.0.0.0/16` -> Save.
 

 
## 6. Dev laptop setup
 
Install Tailscale, sign in to the same tailnet. Linux only:
 
```bash
sudo tailscale up --accept-routes
```
 
macOS, Windows, iOS and Android accept routes automatically.
 
## 9. Test
 
```bash
tailscale status
ssh ec2-user@10.0.x.x
psql -h <rds-endpoint> -U <user> -d <db>
```
 
## Optional: fix the UDP GRO warning (throughput only)
 
```bash
sudo dnf install -y ethtool
NETDEV=$(ip -o route get 8.8.8.8 | cut -f 5 -d " ")
sudo ethtool -K $NETDEV rx-udp-gro-forwarding on rx-gro-list off
```
 
## Troubleshooting
 
```bash
tailscale status                 # router visible? route approved?
tailscale ping 10.0.x.x          # path to a private IP
sysctl net.ipv4.ip_forward       # must be 1 on the router
```
 
- Can't reach private IPs: check source/dest check is disabled and the target security group allows the router.
- Linux laptop can't see routes: you forgot `--accept-routes`.
 