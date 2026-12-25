# Homelab In  A Box Documentation

## Primer

The whole setup is based on Proxmox so if you haven't already, set that up first.

After Install use a script to cleanup some of the rough edges.... - TODO add in setup script for proxmox

Next having ssh key's setup on any machines you want to use for admin work is a real boon, if its a laptop, the key should really be locked with a passphrase, this key can be entered as you create new LXC containers on the first page, and can be copied to VM's on first boot with ssh-copy-id after which disable root password login, this enables the use of complex radomised passwords for the root account of all containers and VM's, use an encypted file or password manager to store these just in case...

I'm writing this as I redo a lot of stuff on my own box, but if you are starting from scratch I would start with PiHole, go on the a NAS vm then follow the guides that interest you from there...

## LXC Vs VM

TODO: discuss when to use containers vs VM's

### LXC Setups

If you are creating LXC containers one option really helps make administration easy, if you use a password manager let it suggest a secure password for you, one thing that really helps is to create an ssh key on the machine you would use to administer everything (see below), then when you create Containers on the first page add that key (from \~/.ssh/id_ed25519.pub) to your container, then after creation is complete 'ssh root@\<new_hostname\>' will take you straight to a root shell inside the container

```bash
ssh-keygen -t ed25519
```

one thing that is particular to debian, is that the locales never seem to get set within the container, which can cause lots of subtle problems, so go ahead and set it, then make sure you update.

```bash
# configure the Locale to yours
dpkg-reconfigure locales
# then update the system
apt update && apt upgrade -y
```


