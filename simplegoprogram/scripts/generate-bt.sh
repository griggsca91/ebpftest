#!/bin/bash
set -e

FUNC_NAME="${1:-randomBookHandler}"
OUTPUT_BT="${2:-latency.bt}"

echo "Building server with debug symbols..."
go build -gcflags='all=-N -l' -o server main.go

if [ ! -f server ]; then
  echo "Error: server binary not found after build"
  exit 1
fi

echo "Finding RET instruction offsets for main.$FUNC_NAME..."

FUNC_START_DEC=$(nm server | grep "$FUNC_NAME" | awk '{print $1}')
if [ -z "$FUNC_START_DEC" ]; then
  echo "Error: Could not find symbol main.$FUNC_NAME"
  exit 1
fi
echo "Function main.$FUNC_NAME starts at $FUNC_START_DEC"

FUNC_START_HEX=$((16#$FUNC_START_DEC))

RET_OFFSETS=""
while IFS= read -r addr; do
  addr_hex=$((16#$addr))
  if [ $addr_hex -gt $FUNC_START_HEX ]; then
    offset=$((addr_hex - FUNC_START_HEX))
    offset_hex=$(printf "0x%x" $offset)
    RET_OFFSETS="${RET_OFFSETS} ${offset_hex}"
  fi
done < <(objdump -d server | sed -n '/<.*randomBookHandler>:/,/^[0-9a-f]* <.*>:/p' | grep "d65f03c0" | cut -d: -f1 | tr -d ' ')

RET_OFFSETS=$(echo "$RET_OFFSETS" | tr ' ' '\n' | sort -u | tr '\n' ' ')

if [ -z "$RET_OFFSETS" ]; then
  echo "Error: Could not find any RET instructions"
  exit 1
fi

echo "Found RET offsets:$RET_OFFSETS"

cat >"$OUTPUT_BT" <<'HEADER'
#!/usr/bin/env bpftrace

BEGIN
{
    printf("Tracing main.randomBookHandler... Hit Ctrl-C to end.\n");
}

uprobe:/app/server:main.randomBookHandler
{
    @start[tid] = nsecs;
}
HEADER

for offset in $RET_OFFSETS; do
  cat >>"$OUTPUT_BT" <<EOF

uprobe:/app/server:main.randomBookHandler+${offset}
{
    if (@start[tid]) {
        \$latency = (nsecs - @start[tid]);
        printf("randomBookHandler latency: %lld ns\n", \$latency);
        delete(@start[tid]);
    }
}
EOF
done

chmod +x "$OUTPUT_BT"
echo "Generated $OUTPUT_BT"
