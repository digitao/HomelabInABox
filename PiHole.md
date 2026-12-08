## Pi-Hole

Setup a debian 13 LXC container with a reasonable hostname, your ssh key, a secure root passworrd (save to a suitably encrypted password manager) 

1 core, 256mb of ram, and a 2gb disk

Set a static IP address for your network segment

Once the lxc has started, go to container->Options and set 'start at boot', ssh in (ssh root@\<container IP address\>) then.....

```
# Update packages
apt update && apt upgrade -y

# Install curl (needed for the installer)
apt install -y curl

# Run the Pi-hole installer
curl -sSL https://install.pi-hole.net | bash
```

The installer will walk you through several choices:

1. **Upstream DNS provider** — Choose Cloudflare (1.1.1.1), Google (8.8.8.8), or Quad9 (9.9.9.9). You can change this later.
2. **Blocklists** — Accept the default StevenBlack list. You can add more later.
3. **Logging** — Enable query logging for visibility into DNS requests.
4. **Privacy mode** — Choose your preferred level. "Show everything" is useful for a personal network.

At the end of the installation, Pi-hole displays a randomly generated admin password. Save this or change it immediately:

```
# Change the Pi-hole admin password
pihole setpassword
```

Open a browser and navigate to `http://<Container IP Address>/admin`. Log in with your admin password. The dashboard shows real-time DNS query statistics, the percentage of queries blocked, and your top clients and domains.

Turn off the DHCP server on your router.

In the PiHole web interface, navigate to Settings -> DHCP and enable the dhcp server with sensible address ranges set, switch to expert settings and enable 'DHCPv4 rapid commit' and Multiple Advertisement, if you have assigned addresses set in your router transfer them over then click 'save & apply' at the bottom.

If your local address convention is other than lan (eg. you already have a lot of stuff configured to use .local instead), don't forget to change this in Settings -> DNS.

Voila once your hosts reboot, or otherwise renew their IP addresses they should work without mdns. test with a few hosts and an android device or a linux machine with MDNS disabled and ensure that everything works the way you think it should, the dashboard should show dns queries racking up and the dhcp page should show the leases as you renew hosts. then to confirm everything is OK reboot the server (this will trigger all your VM's and LXC container to restart and get new IP addresses) and make sure everything works as expected.
