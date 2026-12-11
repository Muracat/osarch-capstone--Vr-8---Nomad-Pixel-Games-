# Deployment walkthrough — from an empty laptop to the working environment

Every step has a **check**. Do not go to the next step until the check passes. Written so that another team can follow it without us (swap test, 11–17 January).

Status: steps 1–6 (network, Milestone 1). Steps for the file share, scripts and scheduled jobs are added in Milestones 2–3.

## What you need

- A laptop with VirtualBox 7.x and at least 8 GB RAM (Ubuntu guest 2 GB + Windows guest 4 GB + the host itself).
- An Ubuntu LTS guest (from Lab 1) and a Windows 11 guest (from Lab 2). Both **shut down** before step 1.

## Step 1 — Create the office network (on the host)

```sh
VBoxManage natnetwork add --netname nomad-office --network "10.20.30.0/24" --enable --dhcp off
VBoxManage natnetwork modify --netname nomad-office --port-forward-4 "ssh-srv:tcp:[]:2222:[10.20.30.10]:22"
```
**Check:** `VBoxManage natnetwork list` shows `nomad-office`, network `10.20.30.0/24`, DHCP disabled.

(GUI alternative: File → Tools → Network Manager → NAT Networks → Create.)

## Step 2 — Connect both VMs to it

For **each** VM: Settings → Network → Adapter 1 → Attached to: **NAT Network** → Name: **nomad-office**. Or on the host:
```sh
VBoxManage modifyvm "<ubuntu-vm-name>"  --nic1 natnetwork --nat-network1 nomad-office
VBoxManage modifyvm "<windows-vm-name>" --nic1 natnetwork --nat-network1 nomad-office
```
**Check:** `VBoxManage showvminfo "<vm-name>" | grep -i "NIC 1"` shows `NAT Network 'nomad-office'` for both.

## Step 3 — Static address on the Linux node (srv-assets)

Start the Ubuntu VM. Find the interface name:
```sh
ip -br link
```
(usually `enp0s3`). Create `/etc/netplan/60-nomad-office.yaml` (replace `enp0s3` if yours differs):
```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [10.20.30.10/24]
      routes:
        - to: default
          via: 10.20.30.1
      nameservers:
        addresses: [8.8.8.8, 1.1.1.1]
```
```sh
sudo chmod 600 /etc/netplan/60-nomad-office.yaml
sudo netplan apply
sudo hostnamectl set-hostname srv-assets
```
**Check:**
```sh
ip -br addr show enp0s3      # shows 10.20.30.10/24
ip route                     # default via 10.20.30.1
ping -c 2 8.8.8.8            # internet works
```
If another netplan file in `/etc/netplan/` also configures `enp0s3` with DHCP, set `dhcp4: false` there too or move that file away — otherwise the VM gets two addresses.

## Step 4 — Static address on the Windows node (ws-art-01)

Start the Windows VM. In an **Administrator** Command Prompt, find the adapter name:
```bat
netsh interface ipv4 show interfaces
```
(usually `Ethernet`). Then:
```bat
netsh interface ipv4 set address name="Ethernet" static 10.20.30.21 255.255.255.0 10.20.30.1
netsh interface ipv4 set dnsservers name="Ethernet" static 8.8.8.8 primary
netsh interface ipv4 add dnsservers name="Ethernet" 1.1.1.1 index=2
```
**Check:**
```bat
ipconfig | findstr "IPv4 Gateway"
ping -n 2 8.8.8.8
```
`IPv4 Address … 10.20.30.21` and `Default Gateway … 10.20.30.1`; the internet ping replies.

(The computer name `ws-art-01` is set later together with the onboarding work, because it needs a reboot.)

## Step 5 — Allow ping into Windows

Windows Defender Firewall blocks incoming ping by default, so Linux → Windows fails even when the network is correct. In the **Administrator** Command Prompt:
```bat
netsh advfirewall firewall add rule name="Nomad - allow ICMPv4 echo in" protocol=icmpv4:8,any dir=in action=allow
```
**Check:** `netsh advfirewall firewall show rule name="Nomad - allow ICMPv4 echo in"` shows the rule, `Enabled: Yes`.

## Step 6 — Both nodes reach each other

On **ws-art-01** (Command Prompt):
```bat
ping -n 4 10.20.30.10
```
On **srv-assets** (terminal):
```sh
ping -c 4 10.20.30.21
```
**Check:** both show 4 replies, 0% loss. Take one screenshot of each and save them as `evidence/milestone1/ping-win-to-linux.png` and `evidence/milestone1/ping-linux-to-win.png`.

Extra check from the host (SSH through the port forward):
```sh
ssh -p 2222 <user>@localhost hostname     # prints: srv-assets
```

