#!/bin/bash
JOB=light-metrics
GROUP=worker
TARGET=10   # or 100 later

echo "Starting scale-up test: $JOB -> $TARGET allocations"
start=$(date +%s)

# Scale job
nomad job scale $JOB $GROUP $TARGET

# Wait until all allocations are running
while true; do
  # Extract running count from the job summary (6th column)
  running=$(nomad status $JOB | awk -v grp=$GROUP '$1==grp {print $6}')

  if [ "$running" -eq "$TARGET" ]; then
    break
  fi

  echo "⏳ Running $running / $TARGET..."
  sleep 2
done

end=$(date +%s)
duration=$((end - start))

echo "✅ Scale-up complete in $duration seconds"

