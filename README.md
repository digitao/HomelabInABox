# Homelab In  A Box Documentation

## Primer

The whole setup is based on Proxmox so if you haven't already, set that up first.

After Install use a script to cleanup some of the rough edges.... - TODO add in setup script for proxmox

Next having ssh key's setup on any machines you want to use for admin work is a real boon, if its a laptop, the key should really be locked with a passphrase, this key can be entered as you create new LXC containers on the first page, and can be copied to VM's on first boot with ssh-copy-id after which disable root password login, this enables the use of complex radomised passwords for the root account of all containers and VM's, use an encypted file or password manager to store these just in case...

I'm writing this as I redo a lot of stuff on my own box, but if you are starting from scratch I would start with PiHole, go on the a NAS vm then follow the guides that interest you from there...

## LXC Vs VM

TODO: discuss when to use containers vs VM's

 


