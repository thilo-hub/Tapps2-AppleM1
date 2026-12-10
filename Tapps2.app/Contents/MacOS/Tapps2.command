#!/bin/bash
(env
set -vx
echo "Myself: $0"
APP="$(cd "$(dirname "$0")" && pwd)"
CONF="$APP/../Resources"
mkdir -p "$CONF"
CONF="$CONF/tapps2.config.tar.gz"

for d in "$(mdfind 'kMDItemCFBundleIdentifier == "com.docker.docker"' | grep '/Docker.app$' | head -1)/Contents/Resources/bin" \
         /Applications/Docker.app/Contents/Resources/bin /opt/homebrew/bin /usr/local/bin; do
  [ -x "$d/docker" ] && PATH="$d:$PATH" && break
done

# A few ways to find the wanted app

# default
TOOL=Tapps2;
#If running from XXX.app
echo "Check: $APP"
for F in $(echo  "$APP" | tr '/' ' '); do
    echo "T: $F"
	case $F in 
          *.app) 
		TOOL=$(basename $F .app);; 
	esac 
done; 
#if specified as an argument
case "$1" in
  Winsol) shift; TOOL=Winsol ;;
  TA-Designer) shift; TOOL=TA-Designer ;;
  Tapps2) shift ;;
esac


MP="${1:-$HOME}"
[ -d "$MP" ] || MP="$(dirname "$MP")"

#Docker image name
NAME=Tapps2
SSH_OPTS=(-o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -o LogLevel=ERROR)

cleanup() { docker stop -t 2  "$NAME" >/dev/null 2>&1; }
trap cleanup EXIT

docker run -d --rm --platform linux/amd64 \
  -v "$MP:/Work/Files" -p 127.0.0.1::22 --name "$NAME" thiloj/tapps2 >/dev/null || exit 1

PORT=$(docker port "$NAME" 22/tcp | head -1 | sed 's/.*://')
SSH=(ssh "${SSH_OPTS[@]}" -p "$PORT")

# wait for sshd, up to ~60 s
for i in $(seq 60); do
  "${SSH[@]}" -o ConnectTimeout=2 -o BatchMode=yes Tapps2@localhost true 2>/dev/null && break
  sleep 1
done

[ -f "$CONF" ] && "${SSH[@]}" Tapps2@localhost tar xzf - < "$CONF"

"${SSH[@]}" -Y -C Tapps2@localhost "$TOOL"

# save config only if tar succeeds
if "${SSH[@]}" Tapps2@localhost tar czf - '.[!.]*' > "$CONF.tmp"; then
  mv "$CONF.tmp" "$CONF"
else
  rm -f "$CONF.tmp"
fi
#  Capture shell error/output in /tmp....
)  2>&1 | tee /tmp/Tapps2.output.log 2>&1
