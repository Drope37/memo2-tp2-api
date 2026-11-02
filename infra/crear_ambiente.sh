#!/bin/bash
# Este script recibe dos parametros: 
#  * nombre del equipo: en minuscula
#  * ambiente: test o prod
# El script requiere kubectl y espera que este ya configurado con conexion al cluster

set -e

EQUIPO=$1
AMBIENTE=$2

function crear_ambiente() {
  EQUIPO=$1
  AMBIENTE=$2
  NAMESPACE="$1-$2"
  echo "$NAMESPACE"
  
  echo "Creando namespace"
  kubectl create namespace $NAMESPACE

  echo "creando registry credentials"
  kubectl create secret -n $NAMESPACE docker-registry registrycredentials --docker-server=registry.gitlab.com --docker-username=$REGISTRY_USER --docker-password=$REGISTRY_PASS

  sleep 3
  echo "Creando creando configmap"
  kubectl apply -n $NAMESPACE -f $AMBIENTE.configmap.yaml

  sleep 3
  echo "Creando creando servicio"
  kubectl apply -n $NAMESPACE -f service.yaml

  sleep 3
  echo "Creando creando deployment"
  kubectl apply -n $NAMESPACE -f deployment.yaml

  sleep 3
  echo "Creando creando ingress"
  kubectl apply -n $NAMESPACE -f $AMBIENTE.ingress.yaml

}

# TODO: validar parametros
echo "Creando ambiente [$AMBIENTE] para [$EQUIPO]"
crear_ambiente $EQUIPO $AMBIENTE
