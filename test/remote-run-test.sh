#!/bin/bash
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/rbin" "$T/home" "$T/remote/work/sdk"
cat > "$T/bin/ssh" <<'EOF'
#!/bin/bash
D="$(cd "$(dirname "$0")/.." && pwd)"
while [ "${1#-}" != "$1" ]; do case "$1" in -o|-l|-p) shift 2 ;; -t|-tt) echo "stub: no tty" >&2; exit 99 ;; *) shift ;; esac; done
host=$1; shift
if [ "$host" = nohost-x7 ]; then echo "ssh: connect: Operation timed out" >&2; exit 255; fi
cd "$D/remote" && HOME="$D/remote" PATH="$D/rbin:$PATH" exec /bin/sh -c "$*"
EOF
cat > "$T/rbin/taskset" <<'EOF'
#!/bin/sh
shift 2; exec "$@"
EOF
cat > "$T/rbin/du" <<'EOF'
#!/bin/sh
if [ -n "${FAKE_KB:-}" ]; then printf '%s\t.\n' "$FAKE_KB"; else exec /usr/bin/du "$@"; fi
EOF
chmod +x "$T/bin/ssh" "$T/rbin/taskset" "$T/rbin/du"
export PATH="$T/bin:$PATH" HOME="$T/home" BATUTA_REMOTE_HOST=box
unset BATUTA_REMOTE_ROOT BATUTA_REMOTE_JOBS BATUTA_REMOTE_MAX_GB BATUTA_REMOTE_PRUNE_DAYS

failed=0
check() { if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: expected '$3', got '$2'"; failed=1; fi; }
says() { grep -qE -- "$1" "$T/err" && echo yes || echo no; }
has() { [ -e "$1" ] && echo yes || echo no; }
rr() { (cd "$1" && shift && bash "$ROOT/bin/remote-run" "$@" > "$T/out" 2> "$T/err"); echo $?; }
trees() { ls "$T/remote/work/trees"; }
tree_of() { ls -d "$T/remote/work/trees/$1"-*; }
snapshot() { (cd "$T/remote" && find . -path ./work -prune -o -print0 | xargs -0 ls -ld) > "$1"; }

git init -q "$T/app"
(cd "$T/app" && printf '.env\nbuild/\n' > .gitignore && echo t > tracked \
  && mkdir sub && echo local.txt > sub/.gitignore && echo k > sub/kept && git add . \
  && git -c user.name=t -c user.email=t@t commit -qm init && echo u > untracked && echo s > .env && echo l > sub/local.txt \
  && git init -q vendor && echo .env > vendor/.gitignore && echo s > vendor/.env)
git -C "$T/app" worktree add -q "$T/app-wt2" 2>/dev/null

echo "# sends what git sees"
snapshot "$T/before"
check "exits 0" "$(rr "$T/app" -- true)" 0
W=$(tree_of app)
[ -d "$W" ] || { echo "FAIL  no remote folder"; exit 1; }
check "sends a tracked file" "$(has "$W/tracked")" yes
check "sends an untracked file that is not ignored" "$(has "$W/untracked")" yes
check "sends no ignored .env" "$(has "$W/.env")" no
check "sends no file a nested .gitignore ignores" "$(has "$W/sub/local.txt")$(has "$W/sub/kept")" noyes
check "sends no .git" "$(has "$W/.git")" no
check "sends nothing of a nested repository" "$(has "$W/vendor/.git")$(has "$W/vendor/.env")" nono

echo "# passes output and exit code through"
check "exits with the command's code" "$(rr "$T/app" -- sh -c 'echo out; echo err >&2; exit 7')" 7
check "standard output" "$(cat "$T/out")" out
check "standard error" "$(cat "$T/err")" err
rr "$T/app/sub" -- sh -c 'pwd -P; touch made' >/dev/null
check "runs there, from the folder's top" "$(cat "$T/out") $(has "$W/made") $(has "$T/app/sub/made")" "$W yes no"

echo "# one folder per worktree, nothing outside the root"
rr "$T/app-wt2" -- true >/dev/null
check "two worktrees land in two folders" "$(trees | wc -l | tr -d ' ')" 2
snapshot "$T/after"
check "the remote home is unchanged outside the root" "$(diff "$T/before" "$T/after" >/dev/null && echo same)" same

echo "# runs of one worktree at once"
for i in 1 2 3 4 5 6; do (cd "$T/app" && bash "$ROOT/bin/remote-run" -- true >/dev/null 2>&1; echo $? > "$T/rc$i") & done; wait
check "all succeed" "$(cat "$T"/rc[1-6] | tr -d '\n')" 000000

echo "# a repository whose name has a space"
git init -q "$T/my app" && touch "$T/my app/f"
check "exits 0" "$(rr "$T/my app" -- test -f f)" 0

echo "# mirrors deletions, keeps what the remote built"
mkdir -p "$W/build" "$W/sub/gen" && touch "$W/build/cache" "$W/sub/gen/out"
rm "$T/app/untracked" "$T/app/tracked"
rr "$T/app" -- true >/dev/null
check "a file deleted here is gone there" "$(has "$W/untracked")$(has "$W/tracked")" nono
check "keeps ignored and untracked files the remote made" "$(has "$W/build/cache")$(has "$W/sub/gen/out")" yesyes

echo "# unreachable host"
check "exits 69" "$(BATUTA_REMOTE_HOST=nohost-x7 rr "$T/app" -- touch marker)" 69
check "names the host" "$(says nohost-x7)" yes
check "runs nothing here" "$(has "$T/app/marker")" no

echo "# not configured, not a worktree"
n=$(trees | wc -l)
check "exits 78 without a host" "$(unset BATUTA_REMOTE_HOST; rr "$T/app" -- touch marker)" 78
check "says the host is not set" "$(says BATUTA_REMOTE_HOST)$(says worktree)" yesno
check "exits 78 outside a worktree" "$(rr "$T/home" -- touch marker)" 78
check "says it is not a worktree" "$(says BATUTA_REMOTE_HOST)$(says worktree)" noyes
check "runs and sends nothing" "$(has "$W/marker")$(has "$T/app/marker")$(has "$T/home/marker") $(trees | wc -l)" "nonono $n"

echo "# prunes old worktree folders only"
mkdir -p "$T/remote/work/trees/old-1" "$T/remote/work/trees/recent-1" "$T/remote/work/logs" "$T/remote/other-user"
echo o > "$T/remote/other-user/file"; ln -s "$T/remote/other-user" "$T/remote/work/trees/old-link"
touch -t "$(date -v-8d +%Y%m%d%H%M)" "$T/remote/work/trees/old-1" "$T/remote/work/sdk" "$T/remote/work/logs" "$T/remote/other-user"
touch -h -t "$(date -v-8d +%Y%m%d%H%M)" "$T/remote/work/trees/old-link"
touch -t "$(date -v-1d +%Y%m%d%H%M)" "$T/remote/work/trees/recent-1"
rr "$T/app" -- true >/dev/null
check "removes a folder unused for 8 days" "$(has "$T/remote/work/trees/old-1")" no
check "keeps a folder used yesterday" "$(has "$T/remote/work/trees/recent-1")" yes
check "keeps old entries outside trees" "$(has "$T/remote/work/sdk")$(has "$T/remote/work/logs")" yesyes
check "follows no link out of the root" "$(cat "$T/remote/other-user/file")" o

echo "# work root over its limit"
check "exits 73" "$(BATUTA_REMOTE_MAX_GB=0 rr "$T/app" -- touch marker)" 73
check "runs nothing" "$(has "$W/marker")$(has "$T/app/marker")" nono
check "exits 73 past the default limit" "$(FAKE_KB=122683392 rr "$T/app" -- true)" 73
check "says the size found" "$(says '117.0 GB')" yes

echo "# sources the root's env.sh"
echo 'export VAR=from-env' > "$T/remote/work/env.sh"
rr "$T/app" -- sh -c 'echo $VAR' >/dev/null
check "prints the variable" "$(cat "$T/out")" from-env

echo "# reads settings from remote.env, the environment wins"
mkdir -p "$T/home/.config/batuta"
printf 'BATUTA_REMOTE_ROOT=other\n' > "$T/home/.config/batuta/remote.env"
rr "$T/app" -- true >/dev/null
check "uses the file's root" "$(ls "$T/remote/other/trees" | wc -l | tr -d ' ')" 1
BATUTA_REMOTE_ROOT=work rr "$T/app" -- sh -c 'echo $VAR' >/dev/null
check "the environment overrides the file" "$(cat "$T/out")" from-env

if [ "$failed" = 0 ]; then echo "all green"; else echo "red"; exit 1; fi
