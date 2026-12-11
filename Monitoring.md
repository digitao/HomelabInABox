# Monitoring

### Outline

The plan for monitoring involves 3 parts from 2 projects, Grafana for the main dashboard, Prometheus for the database backing that dashboard both running inside an LXC container on the server, and node_exporter on all of the various containers, VM's and machines on the network.

### Node Exporter

As node_exporter exports the data and makes it avaible to be scraped by promethues, this seems like th best place to start, so starting with an existing VM or container SSH in, you download and run the exporter on the host to make sure it's exporting data to a web interface....

First download the latest version of the node_exporter tarball from prometheus [here](https://prometheus.io/download/#node_exporter).

Then unpack the tarball and run the tool to make sure it works and exports the data you want...

```
wget <link address copied from the downloads page>
tar xvfz node_exporter-<version>.linux-amd64.tar.gz
cd node_exporter-<version>.linux-amd64
./node_exporter

INFO[0000] Starting node_exporter (version=0.16.0, branch=HEAD, revision=d42bd70f4363dced6b77d8fc311ea57b63387e4f)  source="node_exporter.go:82"
INFO[0000] Build context (go=go1.9.6, user=root@a67a9bc13a69, date=20180515-15:53:28)  source="node_exporter.go:83"
INFO[0000] Enabled collectors:                           source="node_exporter.go:90"
INFO[0000]  - boottime                                   source="node_exporter.go:97"
...
INFO[0000] Listening on :9100                            source="node_exporter.go:111"
```

Now from another terminal do curl on the interface and make sure you are getting something back...

```
curl http://<hostname from above>:9100/metrics
```

You should see something like....

```
# HELP go_gc_duration_seconds A summary of the GC invocation durations.
# TYPE go_gc_duration_seconds summary
go_gc_duration_seconds{quantile="0"} 3.8996e-05
go_gc_duration_seconds{quantile="0.25"} 4.5926e-05
go_gc_duration_seconds{quantile="0.5"} 5.846e-05
# etc.
```

Prometheus

Now you should create an LXC container to host prometheus and grafana, setup a container in proxmox as before with

1. ssh key for easier access

2. 1 cpu core

3. 512 MB of ram

4. 4Gb root filesystem

once it starts ssh in and install docker

```bash
curl -fsSL https://get.docker.com | sh
systemctl start docker
systemctl enable docker
#create a unpriviliged user 
useradd -m -G docker,wheel <username>
# create a password for the user and become them
passwd <username>
# become them and change to their home directory
su <username>; cd
```

download the compose .yml and prometheus.yml files from the monitoring folder of this repo and create a monitoring.env file with the line -  GF_SECURITY_ADMIN_PASSWORD=<your_password>

you should of course read through the files and try to understand what they do before running them of course... also you need to edit the prometheus.yml and change the -target: line to be a list of your monitoring targets  to start with the host we downloaded node_exporter to above... <hostname>:9100, then put it all together.... 

```bash
# create the folders and launch
mkdir prometheus-data
mkdir grafana-storage
# build
docker compose build
# run the services in the foreground to make sure we got things right...
docker compose up
```

TODO: add in the testing and either a link to a guide for the prometheus and grafana interfaces or write one myself...

Once this is all working go ahead and properly install the node exporter application and set to start automatically, on the vm or lxc you were running it on to test.... 

```bash
# CTRL-C to exit....
# download the install script and the service file from github...
wget https://github.com/digitao/HomelabInABox/raw/refs/heads/main/node_mon.tgz
tar -xzpf node_mon.tgz
# exec install script...
node_mon/INSTALL.sh
# check the service is running....
sudo systemctl status node_exporter
# cleanup
cd ../
rm -r node_exporter*
```

Then of course do this on any hosts you want to monitor then go ahead and add those hosts to the -target line of prometheus


