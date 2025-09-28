#!/bin/bash
START=$(date +%s)
docker service scale light-metrics=100

while true; do
    RUNNING=$(docker service ps light-metrics --filter "desired-state=running" --format "{{.CurrentState}}" | grep -c "Running")
    if [ "$RUNNING" -eq 100 ]; then
        break
    fi
    sleep 1
done

END=$(date +%s)
echo "Time taken to scale 100 replicas: $((END-START)) seconds"

