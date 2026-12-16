#!/bin/bash

printf "\n\nDownloading Images for k8s $1 \n\n"

kubeadm config images list --kubernetes-version "$1"
sudo kubeadm config images pull --kubernetes-version "$1"

printf "\n\nDownload Images for k8s is Successful.\n\n"