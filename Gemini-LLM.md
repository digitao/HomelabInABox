# Gemini Server Setup For LLM Hosting

## Model Runner Selection

Selecting the model runner (e.g. llama.cpp, vllm, strata etc) is probably easier done locally, once you have a setup on the local machine you are happy with we need to move to running this automatically as a service, we will then take some steps to disbale this automatically when launching steam.

## Why Have A Gemini Setup

Running the machine as a gemini (two faces) is, because like most of us I can't afford multiple GPU's (or at least if I have multiple GPU's I want to use _all_ of them to run the LLM) and I don't want to use the best of these for just running llm's I want to game in my downtime too, so this setup is my attempt at a machine that does both, when I'm working (or my agents are working for me) the machine is left at its login prompt (loading gnome or KDE takes around a 900MB of that oh so precious VRAM), and accessed remotely, then when its game time switch the KVM to gemini, login and launch steam, all the agents should get shut off, the LLM server should get shut down, than steam launchs... game time.

The one problem I have yet to solve is a way of checking the agents aren't currently doing something that shouldn't be interrupted, room for improvement then!

## llama.cpp

TODO: document the llama.cpp setup

## Strata

build strata (or in my case rustingstrata) and move the executable to /opt/bin

create the strata user with a home directory in opt, and an entry in the render group (needed for GPU access)

```bash
sudo useradd -mN -d /opt/rustingstrata -g daemon -G render rstrata
```

then create an env file in /etc with a strong api key for the admin interface....

```bash
sudo mkdir /etc/strata
sudo echo STRATA_API_KEY=`openssl rand -hex 16` > /etc/strata/env
```

create the strata.service file in /etc/systemd/system

```systemd
[Unit]
Description=RustingStrata inference server
After=network-online.target
Wants=network-online.target

[Service]
User=rstrata
EnvironmentFile=/etc/strata/env
ExecStart=/opt/bin/rustingstrata serve --gpu --ctx 128000 \
    --addr 0.0.0.0:9932 --api-keys /etc/strata/keys.txt --usage-log /var/lib/strata/usage.jsonl --max-tokens 4096 \
    --parallel 4 --kv q8 --max-per-key 4
StateDirectory=strata
Restart=on-failure
RestartSec=5
# Accepted requests (queued ones too) finish before the server stops; that needs more than the default 90 s.
TimeoutStopSec=300

[Install]
WantedBy=multi-user.target
```

obviously tweak to reflect your settings / preferences (particularly the exec line), add keys for your agents in /etc/strata/keys.txt and if you have any already downloaded model files you can put them in /opt/rustingstrata/.local/share/rusting_strata/models, if you want a default model loaded on boot add a --model \<path to model file\> switch to the exec line above.

Models can also be added via the admin interface http://\<hostname\>:9932/ , but in my experience you should always calibrate the models, once the model has been downloaded, this must be done as the rstrata user....

```bash
sudo su rstrata
/opt/bin/rustingstrata calibrate mspec --model /opt/rustingstrata/.local/share/rusting_strata/models/<model file>
```

This take a while to complete but tunes the settings for the model automatically and results in a serious performance gain for all the models I have tested so far.

###  Login Prompt

So in the cause of using as little VRAM as possible, I found this little project - [kleinpanic/fblogin](https://github.com/kleinpanic/fblogin) on github and as it was almost prefect for what I needed, I did a quick review and as my C skills are deiitely not at this level, let Qwen loose, I now have a login manager that can successfully start a cinnamon-wayland session, or a terminal session with a rather more pleasing (to me) ui,

<!--
Source - https://stackoverflow.com/q/41604263
Posted by zjffdu, modified by community. See post 'Timeline' for change history
Retrieved 2026-12-24, License - CC BY-SA 4.0
-->

![image](Gemini/fblogin-greeter-preview.png) this is drawn direct to the framebuffer, no GPU required at all and most importantly minimal VRAM usage (there is the frambuffer of course no way around that)

### Service Shutdown

I have also added in a script in /usr/bin whic in the console gets called before the steam binary (usr/games/steam), which first checks if strata is running and shuts it down before starting steam normally, you will need to edit the steam.desktop files in \~/.local/share/applications and /usr/share/applications and don't be fooled there are more than one 'Exec' lines that need to be altered...

TODO: add when the LXC container shutdowns are in place
