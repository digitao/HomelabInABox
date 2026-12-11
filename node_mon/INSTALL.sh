#!/bin/bash

sudo useradd -U node_exporter
sudo mv node_exporter /usr/bin
sudo chown node_exporter:node_exporter /usr/bin/node_exporter
sudo mv ./monitoring/node_exporter.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter
