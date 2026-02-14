#!/bin/bash
aws eks update-kubeconfig --region eu-west-1 --name cpinedaCluster
kubectl config current-context
#Instalacion de istio
istioctl install --set profile=demo -y \
  --set values.gateways.istio-ingressgateway.serviceAnnotations."service\.beta\.kubernetes\.io/aws-load-balancer-type"="nlb" \
  --set values.gateways.istio-ingressgateway.serviceAnnotations."service\.beta\.kubernetes\.io/aws-load-balancer-nlb-target-type"="instance" \
  --set values.gateways.istio-ingressgateway.serviceAnnotations."service\.beta\.kubernetes\.io/aws-load-balancer-scheme"="internet-facing" \
  --set values.gateways.istio-ingressgateway.serviceAnnotations."service\.beta\.kubernetes\.io/aws-load-balancer-subnets"="subnet-049d7a666d356a962\,subnet-0b105d75c4d689d74"
#Etiquetado par la inyeccion de istio en los pods
kubectl label namespace default istio-injection=enabled

#Validar ingress
kubectl get svc istio-ingressgateway -n istio-system
kubectl describe svc istio-ingressgateway -n istio-system

# Con el codigo del servicio desplegar receiver
kubectl apply -f receiver/receiver.yaml
kubectl apply -f receiver/gateway-receiver.yaml

# Desde el sender
#kubectl exec -it deploy/sender -- curl -v http://a0fd85c0aede34dd8b758c0d6e980933-aeefa5504ff9ca68.elb.eu-west-1.amazonaws.com 

# Comandos para probar AuthorizationPolicy
kubectl run intruder --image=curlimages/curl -i --tty -- sh
curl -v http://receiver.default.svc.cluster.local # Dentro del pod

