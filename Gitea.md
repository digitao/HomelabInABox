# Gitea Service Install To A Container

Pulled from the excellent guide at - [How to Install Gitea in an LXC Container on Proxmox VE (Beginner's Guide) | Vormox Blog](https://vormox.com/blog/how-to-install-gitea-in-an-lxc-container-on-proxmox-ve-self-hosted-git-server-for-beginners)

### 1. Create the container

Create a new LXC container as before with 1 core / 6gb root filesystem / 1024mb RAM then login

```bash
ssh root@hl-gitea.lan
```

### 2. Install dependencies

Update the package list and install the small set of packages Gitea needs:

```
apt update && apt upgrade -y
apt install -y git sqlite3 wget
```

`git` is the version control system itself — Gitea shells out to it for the actual repository operations. `sqlite3` gives you a simple file-based database, which is more than enough for a personal or small-team instance. `wget` just downloads the Gitea binary in the next step.

### 3. Create the git system user

```
adduser --system --shell /bin/bash --gecos 'Git Version Control' \
  --group --disabled-password --home /home/git git
```

Gitea should never run as root. This creates a dedicated, low-privilege system account named `git` that owns the Gitea process and all repository data. If a vulnerability in Gitea (or in some repository hook) were ever exploited, the damage stays contained to what this one account can touch.

### 4. Set up the data directories

```
mkdir -p /var/lib/gitea/{custom,data,log}
chown -R git:git /var/lib/gitea
chmod -R 750 /var/lib/gitea
mkdir /etc/gitea
chown root:git /etc/gitea
chmod 770 /etc/gitea
```

`/var/lib/gitea` holds everything Gitea generates: repositories, uploaded avatars, logs, and session data. `/etc/gitea` holds the single `app.ini` configuration file. Giving the `git` group write access to `/etc/gitea` lets the setup wizard write that file later without you needing to run anything as root.

### 5. Download and install the Gitea binary

```
cd /tmp
wget -O gitea https://dl.gitea.com/gitea/1.27.0/gitea-1.27.0-linux-amd64
chmod +x gitea
mv gitea /usr/local/bin/gitea
```

This pulls the official 64-bit Linux binary straight from Gitea's own download server. There's no installer script here and nothing to compile — it's a single ~140 MB executable with everything bundled in, including the web assets.

### 6. Create the systemd service

copy over the systemd service file from Gitea/gitea.service to /etc/systemd/system

Then enable and start it:

```
systemctl daemon-reload
systemctl enable --now gitea
systemctl status gitea
```

You should see `active (running)` in the status output. If you don't, jump ahead to the Troubleshooting section — the fix is almost always a permissions issue on one of the directories from step 5.

### 7. Finish setup in the web interface

go to http://hl-gitea.lan:3000/ and finish up the setup there, its all pretty self explanatory.

From there if you are familiar with github it's almost identical AFAICS.


