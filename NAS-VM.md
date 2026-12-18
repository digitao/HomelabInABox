# Setup OpenMediaVault NAS VM in Proxmox

First make sure you really want to do this, it is non-trivial and if you can find another way around it, DO.

So why might you want to do this? my reason was I wanted to manage my mergerfs / snapraid volume as intended in a VM instead of directly on the host then passed through to various VM's and LXC containers.... would I do this again.... hmm maybe I like the extra abstraction it gives, but the hassle is pretty high, one thing you should absolutely have arranged before you attempt this is console access to the machine, either a nanoKVM or (in my case drag it over to the desk and connect it to a monitor and keyboard).

One gotcha before you start, doing this means that any Container on the machine that need access to the bulk storage on the NAS has to run in priviledged mode (unpriviledged containers can't mount nfs shares), only you can decide if you are comfortable with that, and this can only be set when the container is first created, so you may have to recreate any exisisting containers that need access.

### Prerequisites

First we need to set everything up for passing our HBA through to our VM this is not a trifle, and the bast advice I have is follow a guide, I used the one at.... https://pve.proxmox.com/wiki/PCI_Passthrough, pay particular attention to the IO-MMU groups, you have to pass all the device's in a group through to the VM, what finally worked for me was altering the kernel cmd line to 'quiet iommu=pt pcie_acs_override=downstream,multifunction' and this broke pretty much everything out for me, even allowed me to passthrough the chipsets sata controller....

Follow this till you get to the section marked GPU Passthrough then you should be done (I didn't have to blacklist drivers or anything it just worked from there), if you have any existing VM's or Containers which reference any folders etc that are on your HBA shut them off and disable 'start at boot' for them temporarily, then comment out any lines referencing those drives in /etc/fstab, take a deep breath then reboot...

Still here, OK so now create your vm as usual, select the openmediavault iso, I gave myself plenty of cpu and ram for now, I can trim it later, at least a 4gb root filesystem and leave 'start after created' on the last page unchecked (we are going to make some changes before first boot).

Then in the hardware tab of the new VM's page click add at the top, select pci device and then click 'Raw Device' and find the HBA in the extensive list of devices, leave everything else as default and add, then startup your VM, and hope you don't need your previously arranged console access.....

If you have other VM's and Containers that depend on the new NAS (ie you have a jellyfin server which mounts it's media store via NFS from the NAS VM), under the options tab on the VM page, you should alter the 'Startup/Shutdown order' to be 1 and in the dependent VM's / Containers you should set a start delay of at least 30.

OK so run through the openmediavault install  and when that completes click over to Storage / Disks and all your attached drives should be there.

Now we want to setup our mergerfs / snapraid, but before we get stuck into that we should apply any updates from the workbech, then to enable the OMV-Extras package, from a root console do

```bash
wget -O - https://github.com/OpenMediaVault-Plugin-Developers/packages/raw/master/install | bash
```

this will make available the extra plugins we need, then after that completes refresh the page for the workbench and go to System / Plugins search for and install both the mergerfs plugin and the snapraid plugin.

If you are working with fresh drives wipe and create new filesystems for your array through Storage / Filesystems, xfs is recommended for mergerfs array drives, don't forget to leave some drives for parity, I found it usefull to tag all the filesystems with  mergerfs_pool and the parity drives with snapraid_parity to make them easier to pick out in the next setps....

If you are importing an existing array or one of your drives has an existing filesystem which you want to keep the contents of mount the drives instead of creating new fileystems, we can still add tags to them as above, get them all up and created so we can add them to the mergerfs array at the same time.

Then navigate to Storage / mergerfs and create your array checking all the mergerfs_pool drives in the filesystems dropdown, I prefer the 'Most shared path - most free space' create policy, but do your research and pick whichever suits your use case best, then save and apply and your shiny new big volume should be in Storage / Filesystems.

Then navigate to Services / SnapRAID and setup your array, create an array first in the arrays tab, save and apply then add in the disks in the drives tab, the wording here can be a little scary, when it says create it means writing a single file to the root directory, its not creating a whole new filesystem or anything, for the data drives check the box for data and on at least some of the data drives its good to check content too (I do it for all the drives but reading the docs its not really neccesary), for the parity drives we created earlier check parity and if you are using more than one increment the parity number appropriately.

Now its just a question of going through any existing VM's / Containers and adjusting the mounts to match the new NFS route, and then in Services / SnapRAID / Arrays select your array and click on the tools, and click sync, this will take a long time on a decent sized array for the initial sync and your parity drive/s will go from being empty to full in just a few hours!






