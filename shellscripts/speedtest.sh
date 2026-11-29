#!/usr/bin/env bash

wget https://install.speedtest.net/app/cli/ookla-speedtest-1.2.0-linux-x86_64.tgz
tar xvzf ookla-speedtest-1.2.0-linux-x86_64.tgz
sudo cp speedtest /usr/local/bin
rm -rf ookla-speedtest-1.2.0-linux-x86_64.tgz speedtest*