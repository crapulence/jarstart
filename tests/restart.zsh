#!/usr/bin/env zsh
set -eu
runner=${1:-${0:A:h:h}/jarstart}
runner=${runner:A}
tmp=$(mktemp -d)
trap 'if [[ -n ${old:-} ]]; then kill -KILL "$old" 2>/dev/null || true; fi; rm -rf "$tmp"' EXIT
cd "$tmp"
export PATH="$tmp:$PATH" XDG_CACHE_HOME="$tmp/cache"
unset JARSTART_STOP_TIMEOUT
touch pom.xml
mkdir META-INF
print 'Main-Class: Test' > META-INF/MANIFEST.MF
cat > mvn <<'SH'
#!/bin/sh
set -e
echo package >> events
mkdir -p target
zip -q target/app.jar META-INF/MANIFEST.MF
SH
cat > java <<'SH'
#!/bin/sh
echo launch >> events
SH
chmod +x java mvn
"$runner"
[[ $(<events) == $'package\nlaunch' ]]

record=(cache/jar-restart/*/process)
start_old() {
    : > events
    rm -f ready
    token=$(uuidgen)
    zsh -c 'trap "sleep $1; echo stopped >> events; exit 0" TERM
        touch ready
        while true; do sleep 0.1; done' java "$1" "-Djar.restart.token=$token" -jar "$PWD/target/app.jar" &
    old=$!
    print "$old $token" > "$record[1]"
    until [[ -f ready ]]; do kill -0 "$old"; sleep 0.05; done
}

for mode in auto explicit; do
    start_old 0.5
    args=()
    if [[ $mode == explicit ]]; then args=(target/app.jar); fi
    "$runner" "${args[@]}"
    wait "$old"
    old=''
    [[ $(<events) == $'stopped\npackage\nlaunch' ]]
done

start_old 4
if JARSTART_STOP_TIMEOUT=1 "$runner"; then exit 1; fi
kill -0 "$old"
[[ ! -s events ]]
print 'Restart tests passed'
