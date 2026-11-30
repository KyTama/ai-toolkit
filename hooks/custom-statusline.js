#!/usr/bin/env node

const fs = require('fs');
const path = require('path');
const os = require('os');

// GSD statusline helper removed during GSD cleanup

// ANSI Escape Codes for styling
const DIM = '\x1b[2m';
const BOLD = '\x1b[1m';
const CYAN = '\x1b[36m';
const RESET = '\x1b[0m';
const SEP = `${DIM} · ${RESET}`;
const REDBG = '\x1b[41m\x1b[1m\x1b[97m'; // White text on Red bg
const YELBG = '\x1b[43m\x1b[1m\x1b[30m'; // Black text on Yellow bg

// Helper: Human-readable token counts (e.g. 1.2M, 150k)
function human(n) {
  if (n == null || isNaN(n)) return '0';
  if (n >= 1000000) return (n / 1000000).toFixed(1) + 'M';
  if (n >= 1000) return (n / 1000).toFixed(0) + 'k';
  return String(n);
}

// Helper: Color based on percentage thresholds (green < 70, yellow < 90, red >= 90)
function pctColor(p) {
  if (p >= 90) return '\x1b[31m'; // Red
  if (p >= 70) return '\x1b[33m'; // Yellow
  return '\x1b[32m'; // Green
}

// Main logic
function run() {
  let input = '';
  process.stdin.setEncoding('utf8');
  process.stdin.on('data', chunk => input += chunk);
  process.stdin.on('end', () => {
    try {
      const data = JSON.parse(input);

      // 1. Model display name
      const model = data.model?.display_name || 'Gemini';
      let out = `${BOLD}${CYAN}${model}${RESET}`;

      let alert = '';

      // 2. Context Window & Room calculation
      const totalCtx = data.context_window?.total_tokens;
      const remainingPct = data.context_window?.remaining_percentage;

      if (totalCtx > 0 && remainingPct != null) {
        const usedPct = Math.round(100 - remainingPct);
        const usedTokens = Math.round((usedPct / 100) * totalCtx);
        const remainTokens = Math.max(0, totalCtx - usedTokens);
        const wordsEst = Math.round(remainTokens * 0.75);

        const c = pctColor(usedPct);
        out += `${SEP}${DIM}ctx${RESET} ${c}${human(usedTokens)}/${human(totalCtx)} (${usedPct}%)${RESET}`;
        out += `${DIM} · room ${human(remainTokens)} tok (~${human(wordsEst)} words)${RESET}`;

        // Guardrail alert for context usage
        if (usedPct >= 95) {
          alert = `${REDBG} ⛔ CONTEXT ${usedPct}% — run /compact or /clear before typing more ${RESET}`;
        } else if (usedPct >= 85) {
          alert = `${YELBG} ⚠ CONTEXT ${usedPct}% — getting tight, consider /compact soon ${RESET}`;
        }
      } else {
        out += `${SEP}${DIM}ctx —${RESET}`;
      }

      // 3. Subscription limits (if present in payload)
      const fiveHour = data.rate_limits?.five_hour;
      const sevenDay = data.rate_limits?.seven_day;

      if (fiveHour && fiveHour.used_percentage != null) {
        const p = Math.round(fiveHour.used_percentage);
        const c = pctColor(p);
        let lbl = `5h ${p}%`;
        if (fiveHour.resets_at) {
          const resetDate = new Date(fiveHour.resets_at * 1000);
          lbl += ` (reset ${resetDate.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })})`;
        }
        out += `${SEP}${c}${lbl}${RESET}`;

        if (p >= 95) {
          alert = `${alert ? alert + ' ' : ''}${REDBG} ⛔ USAGE LIMIT 5h ${p}% — near cap ${RESET}`;
        } else if (p >= 85) {
          alert = `${alert ? alert + ' ' : ''}${YELBG} ⚠ usage high 5h ${p}% ${RESET}`;
        }
      }

      if (sevenDay && sevenDay.used_percentage != null) {
        const p = Math.round(sevenDay.used_percentage);
        const c = pctColor(p);
        let lbl = `week ${p}%`;
        if (sevenDay.resets_at) {
          const resetDate = new Date(sevenDay.resets_at * 1000);
          lbl += ` (reset ${resetDate.toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' })})`;
        }
        out += `${SEP}${c}${lbl}${RESET}`;
      }

      // 4. Session cost (if present)
      const cost = data.cost?.total_cost_usd;
      if (cost != null) {
        out += `${SEP}${DIM}$${cost.toFixed(2)}${RESET}`;
      }

      // 5. GSD Task / State (integrating with original GSD hook)
      const dir = data.workspace?.current_dir || process.cwd();
      const session = data.session_id || '';
      
      let task = '';
      const homeDir = os.homedir();
      const claudeDir = process.env.CLAUDE_CONFIG_DIR || path.join(homeDir, '.gemini');
      const todosDir = path.join(claudeDir, 'todos');
      
      if (session && fs.existsSync(todosDir)) {
        try {
          let latest = null;
          for (const entry of fs.readdirSync(todosDir)) {
            if (!entry.startsWith(session) || !entry.includes('-agent-') || !entry.endsWith('.json')) continue;
            const mtime = fs.statSync(path.join(todosDir, entry)).mtime;
            if (!latest || mtime > latest.mtime) latest = { name: entry, mtime };
          }
          if (latest) {
            const todos = JSON.parse(fs.readFileSync(path.join(todosDir, latest.name), 'utf8'));
            const inProgress = todos.find(t => t.status === 'in_progress');
            if (inProgress) task = inProgress.activeForm || '';
          }
        } catch (e) {}
      }

      const middle = task;

      if (middle) {
        out += `${SEP}${BOLD}${middle}${RESET}`;
      }

      // 6. Current Directory Basename
      const dirname = path.basename(dir);
      out += `${SEP}${DIM}${dirname}${RESET}`;

      // Assemble final statusline with alert at the very front
      const finalOutput = alert ? `${alert}  ${out}` : out;
      process.stdout.write(finalOutput);
    } catch (e) {
      // Fail silently
    }
  });
}

run();
