#!/bin/bash
DEPLOYMENT=light-metrics
NAMESPACE=default
TARGET_REPLICAS=100
TIMEOUT=60   # 1 minutes

echo "Starting scale-up test: $DEPLOYMENT -> $TARGET_REPLICAS replicas"

start=$(date +%s)

# Scale deployment
kubectl scale deployment $DEPLOYMENT --replicas=$TARGET_REPLICAS -n $NAMESPACE

# Wait until all pods are ready or timeout
endtime=$(( $(date +%s) + TIMEOUT ))
while [ $(date +%s) -lt $endtime ]; do
  ready=$(kubectl get deployment $DEPLOYMENT -n $NAMESPACE -o jsonpath='{.status.readyReplicas}')
  if [ "$ready" == "$TARGET_REPLICAS" ]; then
    break
  fi
  echo "Waiting... Ready pods: ${ready:-0}/$TARGET_REPLICAS"
  sleep 5
done

end=$(date +%s)
duration=$((end - start))

echo "✅ Scale-up attempt finished in $duration seconds"
kubectl get pods -l app=$DEPLOYMENT -n $NAMESPACE

