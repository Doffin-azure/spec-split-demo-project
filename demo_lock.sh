lock_demo_run() {
  command -v flock >/dev/null
  mkdir -p shared
  exec 9>> shared/run.lock
  if ! flock -n 9; then
    echo "Another demo is using shared/. Run bash clean_demo.sh or wait for it to finish." >&2
    exit 1
  fi
}
