#!/bin/bash
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/rbin" "$T/home" "$T/remote/work/sdk"
cat > "$T/bin/ssh" <<'EOF'
#!/bin/bash
D="$(cd "$(dirname "$0")/.." && pwd)"
while [ "${1#-}" != "$1" ]; do case "$1" in -o|-l|-p) shift 2 ;; *) shift ;; esac; done
host=$1; shift
if [ "$host" = down ]; then echo "ssh: connect: Operation timed out" >&2; exit 255; fi
cd "$D/remote" && HOME="$D/remote" PATH="$D/rbin:$PATH" exec /bin/sh -c "$*"
EOF
cat > "$T/rbin/taskset" <<'EOF'
#!/bin/sh
shift 2; exec "$@"
EOF
chmod +x "$T/bin/ssh" "$T/rbin/taskset"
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
  && git -c user.name=t -c user.email=t@t commit -qm init && echo u > untracked && echo s > .env && echo l > sub/local.txt)
git -C "$T/app" worktree add -q "$T/app-wt2" 2>/dev/null

echo "# sends what git sees"
snapshot "$T/before"
check "exits 0" "$(rr "$T/app" -- true)" 0
W=$(tree_of app)
check "sends a tracked file" "$(has "$W/tracked")" yes
check "sends an untracked file that is not ignored" "$(has "$W/untracked")" yes
check "sends no ignored .env" "$(has "$W/.env")" no
check "sends no file a nested .gitignore ignores" "$(has "$W/sub/local.txt")$(has "$W/sub/kept")" noyes
check "sends no .git" "$(has "$W/.git")" no

echo "# passes output and exit code through"
check "exits with the command's code" "$(rr "$T/app" -- sh -c 'echo out; echo err >&2; exit 7')" 7
check "standard output" "$(cat "$T/out")" out
check "standard error" "$(cat "$T/err")" err

echo "# one folder per worktree, nothing outside the root"
rr "$T/app-wt2" -- true >/dev/null
check "two worktrees land in two folders" "$(trees | wc -l | tr -d ' ')" 2
snapshot "$T/after"
check "the remote home is unchanged outside the root" "$(diff "$T/before" "$T/after" >/dev/null && echo same)" same

echo "# mirrors deletions"
rm "$T/app/untracked"
rr "$T/app" -- true >/dev/null
check "a file deleted here is gone there" "$(has "$W/untracked")" no

echo "# unreachable host"
check "exits 69" "$(BATUTA_REMOTE_HOST=down rr "$T/app" -- touch marker)" 69
check "names the host" "$(says down)" yes
check "runs nothing here" "$(has "$T/app/marker")" no
check "runs nothing there" "$(has "$W/marker")" no

echo "# not configured, not a worktree"
n=$(trees | wc -l)
check "exits 78 without a host" "$(BATUTA_REMOTE_HOST= rr "$T/app" -- touch marker)" 78
check "says the host is not set" "$(says BATUTA_REMOTE_HOST)" yes
check "exits 78 outside a worktree" "$(rr "$T/home" -- touch marker)" 78
check "says it is not a worktree" "$(says worktree)" yes
check "sends nothing" "$(has "$W/marker") $(trees | wc -l)" "no $n"

echo "# prunes old worktree folders only"
mkdir -p "$T/remote/work/trees/old-1" "$T/remote/work/trees/recent-1" "$T/remote/work/logs"
touch -t "$(date -v-8d +%Y%m%d%H%M)" "$T/remote/work/trees/old-1" "$T/remote/work/sdk" "$T/remote/work/logs"
touch -t "$(date -v-1d +%Y%m%d%H%M)" "$T/remote/work/trees/recent-1"
rr "$T/app" -- true >/dev/null
check "removes a folder unused for 8 days" "$(has "$T/remote/work/trees/old-1")" no
check "keeps a folder used yesterday" "$(has "$T/remote/work/trees/recent-1")" yes
check "keeps old entries outside trees" "$(has "$T/remote/work/sdk")$(has "$T/remote/work/logs")" yesyes

echo "# work root over its limit"
check "exits 73" "$(BATUTA_REMOTE_MAX_GB=0 rr "$T/app" -- touch marker)" 73
check "says the size found" "$(says '[0-9.]+ GB')" yes
check "runs nothing" "$(has "$W/marker")" no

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
