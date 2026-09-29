#!/bin/bash
# night.sh — enchaîne les modules de PROGRESS.md, une session Claude par module.
# Un module ne démarre que si le précédent est passé à ✅. Usage : ./night.sh help

set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
N="$ROOT/.night"
LOGS="$N/logs"
PIDFILE="$N/runner.pid"
EVENTS="$N/night.log"
PROMPT="$N/prompt.md"
PROGRESS="$ROOT/PROGRESS.md"

# Réglages (surchargeables par variables d'environnement)
PERMISSION_MODE="${NIGHT_PERMISSION:-auto}"      # auto | bypassPermissions | acceptEdits
SESSION_TIMEOUT="${NIGHT_TIMEOUT:-18000}"        # durée max d'une session, en secondes (5 h)
MAX_ATTEMPTS="${NIGHT_ATTEMPTS:-2}"              # tentatives par module (hors limite d'usage)
LIMIT_WAIT="${NIGHT_LIMIT_WAIT:-1800}"           # attente si limite d'usage atteinte (30 min)
MAX_LIMIT_WAITS="${NIGHT_MAX_LIMIT_WAITS:-16}"   # nombre max d'attentes de ce type (~8 h)
MODEL="${NIGHT_MODEL:-claude-opus-5-5}"          # modèle des sessions principales
EFFORT="${NIGHT_EFFORT:-medium}"                 # low | medium | high | xhigh | max

mkdir -p "$LOGS"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$EVENTS"; }

running_pid() {
  [ -f "$PIDFILE" ] || return 1
  local p; p=$(cat "$PIDFILE")
  kill -0 "$p" 2>/dev/null && { echo "$p"; return 0; }
  rm -f "$PIDFILE"; return 1
}

# Premier module du tableau « Vue d'ensemble » dont le statut n'est pas ✅
next_module() {
  awk -F'|' '/^\| *[0-9]+ *\|/ { n=$2; s=$(NF-1); gsub(/ /,"",n); if (s !~ /✅/) { print n; exit } }' "$PROGRESS"
}

module_title() {
  awk -F'|' -v m="$1" '/^\| *[0-9]+ *\|/ { n=$2; gsub(/ /,"",n); if (n==m) { t=$3; gsub(/^ +| +$/,"",t); print t; exit } }' "$PROGRESS"
}

# Terminé = ✅ dans le tableau ET sur la ligne **Statut :** de la section du module
module_done() {
  local m="$1"
  awk -F'|' -v m="$m" '/^\| *[0-9]+ *\|/ { n=$2; gsub(/ /,"",n); if (n==m && $(NF-1) ~ /✅/) f=1 } END { exit !f }' "$PROGRESS" || return 1
  awk -v m="$m" '
    $0 ~ "^## Module " m " " { inside=1; next }
    inside && /^## / { exit }
    inside && /^\*\*Statut/ { if ($0 ~ /✅/) f=1; exit }
    END { exit !f }' "$PROGRESS"
}

looks_like_usage_limit() {
  tail -n 5 "$1" 2>/dev/null | grep -qiE 'usage limit|limit reached|rate.?limit|resets at|overloaded'
}

commit_module() {
  local m="$1"
  if [ -d "$ROOT/.git" ]; then
    git -C "$ROOT" add -A && git -C "$ROOT" commit -q -m "Module $m : $(module_title "$m") (session de nuit)" \
      && log "Commit git créé pour le module $m." || log "⚠️  Commit git échoué pour le module $m."
  fi
}

run_session() {
  local m="$1" attempt="$2" logf="$3" prompt
  prompt=$(sed "s/{{MODULE}}/$m/g" "$PROMPT")
  local args=(-p "$prompt" --permission-mode "$PERMISSION_MODE" --output-format stream-json --verbose)
  [ -n "$MODEL" ] && args+=(--model "$MODEL")
  [ -n "$EFFORT" ] && args+=(--effort "$EFFORT")

  (cd "$ROOT" && claude "${args[@]}") > "$logf" 2>&1 &
  local cpid=$!
  echo "$cpid" > "$N/claude.pid"
  ( sleep "$SESSION_TIMEOUT"; kill -TERM "$cpid" 2>/dev/null ) &
  local wd=$!
  wait "$cpid"; local rc=$?
  kill "$wd" 2>/dev/null; wait "$wd" 2>/dev/null
  rm -f "$N/claude.pid"
  return $rc
}

runner() {
  local max="$1" done_count=0 attempts=0 limit_waits=0 current=""
  echo $$ > "$PIDFILE"
  trap 'log "Arrêt forcé du runner."; rm -f "$PIDFILE" "$N/claude.pid"; exit 130' TERM INT
  caffeinate -ims -w $$ &   # empêche la veille tant que le runner vit
  log "===== Démarrage (max $max module(s), permission=$PERMISSION_MODE, modèle=$MODEL, effort=$EFFORT) ====="

  while :; do
    if [ -f "$N/STOP" ]; then log "Fichier STOP détecté : arrêt propre."; rm -f "$N/STOP"; break; fi
    if [ -f "$N/PAUSE" ]; then
      log "En pause (supprimer .night/PAUSE ou ./night.sh resume pour reprendre)…"
      while [ -f "$N/PAUSE" ] && [ ! -f "$N/STOP" ]; do sleep 20; done
      [ -f "$N/STOP" ] && continue
      log "Reprise."
    fi
    if [ -f "$N/BLOCKED.md" ]; then log "⛔ .night/BLOCKED.md présent : arrêt. Lire le fichier."; break; fi

    local m; m=$(next_module)
    if [ -z "$m" ]; then log "🎉 Tous les modules sont ✅."; break; fi
    if [ "$m" != "$current" ]; then
      [ "$done_count" -ge "$max" ] && { log "Limite de $max module(s) atteinte : arrêt."; break; }
      current="$m"; attempts=0
    fi
    if [ "$attempts" -ge "$MAX_ATTEMPTS" ]; then
      log "⛔ Module $m non terminé après $attempts tentative(s) : arrêt."
      [ -f "$N/BLOCKED.md" ] || printf "# Bloqué\n\nModule %s non passé à ✅ après %s tentative(s), sans BLOCKED.md écrit par Claude.\nVoir les logs dans .night/logs/.\n" "$m" "$attempts" > "$N/BLOCKED.md"
      break
    fi

    attempts=$((attempts + 1))
    local logf="$LOGS/module-$m-try$attempts-$(date +%Y%m%d-%H%M).jsonl"
    echo "$m" > "$N/current"
    log "▶ Module $m — $(module_title "$m") (tentative $attempts/$MAX_ATTEMPTS) → $(basename "$logf")"
    run_session "$m" "$attempts" "$logf"; local rc=$?
    rm -f "$N/current"

    if module_done "$m"; then
      log "✅ Module $m terminé."
      commit_module "$m"
      done_count=$((done_count + 1))
      continue
    fi
    [ -f "$N/BLOCKED.md" ] && continue   # géré en haut de boucle
    if looks_like_usage_limit "$logf" && [ "$limit_waits" -lt "$MAX_LIMIT_WAITS" ]; then
      limit_waits=$((limit_waits + 1)); attempts=$((attempts - 1))
      log "⏳ Limite d'usage détectée : attente de $((LIMIT_WAIT / 60)) min avant de reprendre le module $m."
      sleep "$LIMIT_WAIT"
      continue
    fi
    log "⚠️  Session terminée (code $rc) sans que le module $m soit ✅."
  done

  log "===== Fin du runner ====="
  rm -f "$PIDFILE"
}

pretty() {
  jq -rc --unbuffered '
    if .type=="assistant" then (.message.content[]? |
      if .type=="text" then "💬 " + .text
      elif .type=="tool_use" then "🔧 " + .name + "  " + ((.input.description // .input.command // .input.file_path // .input.pattern // .input.prompt // "") | tostring | gsub("\n";" ") | .[0:140])
      else empty end)
    elif .type=="result" then "==== FIN SESSION : " + (.subtype // "") + " — " + ((.result // "") | tostring | .[0:800])
    else empty end' 2>/dev/null
}

case "${1:-help}" in
  start)
    if p=$(running_pid); then echo "Déjà en cours (PID $p). ./night.sh status"; exit 1; fi
    max="${2:-99}"
    [ -f "$N/BLOCKED.md" ] && { echo "⛔ .night/BLOCKED.md existe. Lis-le, règle le problème, puis : ./night.sh unblock"; exit 1; }
    [ -d "$ROOT/.git" ] || echo "⚠️  Pas de dépôt git : aucun commit par module (retour arrière impossible). Conseillé : git init && git add -A && git commit -m init"
    docker compose -f "$ROOT/docker-compose.yml" ps --status running db 2>/dev/null | grep -q db || echo "⚠️  Postgres (docker compose db) ne semble pas démarré."
    rm -f "$N/STOP" "$N/PAUSE"
    nohup perl -e 'setpgrp(0,0); exec @ARGV' "$0" __runner "$max" >/dev/null 2>&1 &
    sleep 1
    echo "Lancé en arrière-plan (PID $!). Prochain module : $(next_module) — $(module_title "$(next_module)")"
    echo "Suivre : ./night.sh logs    État : ./night.sh status"
    ;;
  __runner) runner "${2:-99}" ;;
  status)
    if p=$(running_pid); then
      st=$(ps -o stat= -p "$p" | tr -d ' ')
      case "$st" in T*) echo "État : ⏸  GELÉ (pause immédiate) — PID $p";; *) echo "État : ▶ EN COURS — PID $p";; esac
      [ -f "$N/PAUSE" ] && echo "       pause demandée : s'arrêtera après le module en cours"
      [ -f "$N/STOP" ] && echo "       arrêt demandé : s'arrêtera après le module en cours"
      [ -f "$N/current" ] && echo "Module en cours : $(cat "$N/current") — $(module_title "$(cat "$N/current")")"
    else
      echo "État : ⏹  arrêté"
    fi
    echo "Prochain module non ✅ : $(next_module) — $(module_title "$(next_module)")"
    [ -f "$N/BLOCKED.md" ] && { echo; echo "⛔ BLOCKED.md :"; cat "$N/BLOCKED.md"; }
    echo; echo "Derniers événements :"; tail -n 8 "$EVENTS" 2>/dev/null
    ;;
  logs)
    f=$(ls -t "$LOGS"/*.jsonl 2>/dev/null | head -1)
    [ -z "$f" ] && { echo "Aucun log."; exit 0; }
    echo "== $(basename "$f") (Ctrl+C pour quitter, ça n'arrête pas le travail) =="
    tail -n 200 -f "$f" | pretty
    ;;
  pause)
    if [ "${2:-}" = "--now" ]; then
      p=$(running_pid) || { echo "Rien en cours."; exit 1; }
      kill -STOP -- "-$p" && echo "⏸  Gelé immédiatement. Reprendre : ./night.sh resume"
    else
      touch "$N/PAUSE"; echo "⏸  Pause demandée : le module en cours se termine, puis attente. Reprendre : ./night.sh resume"
    fi
    ;;
  resume)
    rm -f "$N/PAUSE" "$N/STOP"
    if p=$(running_pid); then kill -CONT -- "-$p" 2>/dev/null; echo "▶ Reprise."; else echo "Runner arrêté : utilise ./night.sh start"; fi
    ;;
  stop)
    touch "$N/STOP"; rm -f "$N/PAUSE"
    echo "⏹  Arrêt demandé : le module en cours se termine, puis tout s'arrête. Arrêt immédiat : ./night.sh kill"
    ;;
  kill)
    p=$(running_pid) || { echo "Rien en cours."; exit 0; }
    kill -CONT -- "-$p" 2>/dev/null; kill -TERM -- "-$p" 2>/dev/null
    sleep 2; kill -KILL -- "-$p" 2>/dev/null
    rm -f "$PIDFILE" "$N/claude.pid" "$N/current"
    log "Runner tué manuellement."
    echo "💀 Tout est arrêté. Le module en cours est resté en 🟡 : il reprendra à la prochaine tâche non cochée."
    ;;
  unblock)
    [ -f "$N/BLOCKED.md" ] && mv "$N/BLOCKED.md" "$LOGS/BLOCKED-$(date +%Y%m%d-%H%M).md" && echo "BLOCKED.md archivé dans .night/logs/." || echo "Rien à débloquer."
    ;;
  *)
    cat <<EOF
./night.sh start [N]     lance en arrière-plan (N = nb max de modules, défaut : tous)
./night.sh status        état, module en cours, derniers événements
./night.sh logs          suit en direct la session en cours (Ctrl+C pour quitter)
./night.sh pause         pause propre après le module en cours
./night.sh pause --now   gel immédiat (Ctrl+Z global)
./night.sh resume        reprend après une pause
./night.sh stop          arrêt propre après le module en cours
./night.sh kill          arrêt immédiat
./night.sh unblock       archive .night/BLOCKED.md pour pouvoir relancer
EOF
    ;;
esac
