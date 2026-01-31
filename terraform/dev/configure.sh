#!/bin/bash
minikube profile snowblink
kubectl patch storageclass csi-hostpath-sc -p '{"metadata": {"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
kubectl label node snowblink hub.jupyter.org/node-purpose=user
kubectl label node snowblink type=gpu
IP="$(minikube ip)"
expect <<DOC
set IP $env(IP)
spawn minikube addons configure metallb
expect "*Start IP:" { send $(awk -F "." '{print $1"."$2"."$3"."32}' <<< $IP); send "\r" }
expect "*End IP:"   { send $(awk -F "." '{print $1"."$2"."$3"."64}' <<< $IP); send "\r" }
expect eof
DOC