(() => {
  "use strict";

  const STORAGE_TASKS = "todoradar_tasks";
  const STORAGE_THEME = "todoradar_theme";
  const SCALE_MAX = 5;

  const THEMES = {
    classic: {
      rank1: "#e5394a", rank2: "#ff9f2e", rank3: "#ffd23f", fallback: "#5bd0c7",
      titlePrefix: "", overlay: null
    },
    christmas: {
      rank1: "#c71427", rank2: "#d9b04a", rank3: "#1c8a4a", fallback: "#c71427cc",
      titlePrefix: "🎄 ", overlay: { symbols: ["❅", "❆"], white: true }
    },
    simple: {
      rank1: "#298c52", rank2: "#5cac72", rank3: "#8dc7a0", fallback: "#8dc7a0",
      titlePrefix: "", overlay: null
    }
  };

  // ---------- State ----------

  let tasks = loadTasks();
  let theme = localStorage.getItem(STORAGE_THEME) || "classic";
  let editingId = null;

  function loadTasks() {
    try {
      const raw = localStorage.getItem(STORAGE_TASKS);
      const parsed = raw ? JSON.parse(raw) : [];
      parsed.forEach((t) => {
        if (!t.createdDate) t.createdDate = todayString();
      });
      return parsed;
    } catch {
      return [];
    }
  }

  function saveTasks() {
    localStorage.setItem(STORAGE_TASKS, JSON.stringify(tasks));
  }

  function todayString() {
    const d = new Date();
    const mm = String(d.getMonth() + 1).padStart(2, "0");
    const dd = String(d.getDate()).padStart(2, "0");
    return `${d.getFullYear()}-${mm}-${dd}`;
  }

  function shortDate(dateStr) {
    const parts = dateStr.split("-");
    if (parts.length !== 3) return dateStr;
    return `${Number(parts[1])}/${Number(parts[2])}`;
  }

  function easiness(difficulty) {
    return SCALE_MAX + 1 - difficulty;
  }

  function score(task) {
    const sinTheta = Math.sin((2 * Math.PI) / 3);
    const e = easiness(task.difficulty);
    return 0.5 * sinTheta * (task.preference * task.urgency + task.urgency * e + e * task.preference);
  }

  function sortedTasks() {
    return [...tasks].sort((a, b) => score(b) - score(a));
  }

  // ---------- Radar chart ----------

  function drawRadar(canvas, { preference, urgency, difficulty }, { color, showLabels = false }) {
    const ctx = canvas.getContext("2d");
    const dpr = window.devicePixelRatio || 1;
    const cssSize = canvas.clientWidth || parseInt(canvas.getAttribute("width"), 10);
    canvas.width = cssSize * dpr;
    canvas.height = cssSize * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

    const size = cssSize;
    const center = { x: size / 2, y: size / 2 };
    const radius = size / 2 - (showLabels ? 26 : 4);
    const startAngle = -Math.PI / 2;
    const step = (2 * Math.PI) / 3;
    const values = [preference, urgency, easiness(difficulty)];
    const labels = ["선호", "긴급", "쉬움"];

    ctx.clearRect(0, 0, size, size);

    function vertex(r, i) {
      const a = startAngle + step * i;
      return { x: center.x + r * Math.cos(a), y: center.y + r * Math.sin(a) };
    }

    // grid rings
    ctx.strokeStyle = "rgba(150,150,150,0.28)";
    ctx.lineWidth = 1;
    for (let ring = 1; ring <= 4; ring++) {
      const rr = (radius * ring) / 4;
      ctx.beginPath();
      for (let i = 0; i < 3; i++) {
        const p = vertex(rr, i);
        if (i === 0) ctx.moveTo(p.x, p.y); else ctx.lineTo(p.x, p.y);
      }
      ctx.closePath();
      ctx.stroke();
    }

    // axis lines
    for (let i = 0; i < 3; i++) {
      const p = vertex(radius, i);
      ctx.beginPath();
      ctx.moveTo(center.x, center.y);
      ctx.lineTo(p.x, p.y);
      ctx.stroke();
    }

    // data polygon
    ctx.beginPath();
    values.forEach((v, i) => {
      const r = radius * (Math.max(0, Math.min(v, SCALE_MAX)) / SCALE_MAX);
      const p = vertex(r, i);
      if (i === 0) ctx.moveTo(p.x, p.y); else ctx.lineTo(p.x, p.y);
    });
    ctx.closePath();
    ctx.fillStyle = color + "59"; // ~35% alpha
    ctx.fill();
    ctx.strokeStyle = color;
    ctx.lineWidth = 2;
    ctx.stroke();

    // vertex dots
    values.forEach((v, i) => {
      const r = radius * (Math.max(0, Math.min(v, SCALE_MAX)) / SCALE_MAX);
      const p = vertex(r, i);
      ctx.beginPath();
      ctx.arc(p.x, p.y, 3, 0, Math.PI * 2);
      ctx.fillStyle = color;
      ctx.fill();
    });

    if (showLabels) {
      ctx.fillStyle = "rgba(150,150,150,0.9)";
      ctx.font = "12px -apple-system, sans-serif";
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      labels.forEach((label, i) => {
        const p = vertex(radius + 16, i);
        ctx.fillText(label, p.x, p.y);
      });
    }
  }

  // ---------- Form ----------

  const el = (id) => document.getElementById(id);
  const titleInput = el("titleInput");
  const preferenceInput = el("preference");
  const urgencyInput = el("urgency");
  const difficultyInput = el("difficulty");
  const previewCanvas = el("previewRadar");
  const previewScoreEl = el("previewScore");
  const saveBtn = el("saveBtn");
  const cancelBtn = el("cancelBtn");
  const formTitle = el("formTitle");

  function currentFormValues() {
    return {
      title: titleInput.value.trim(),
      preference: Number(preferenceInput.value),
      urgency: Number(urgencyInput.value),
      difficulty: Number(difficultyInput.value)
    };
  }

  function updatePreview() {
    const v = currentFormValues();
    el("preferenceVal").textContent = v.preference;
    el("urgencyVal").textContent = v.urgency;
    el("difficultyVal").textContent = v.difficulty;
    drawRadar(previewCanvas, v, { color: THEMES[theme].rank1 });
    previewScoreEl.textContent = score(v).toFixed(1);
    saveBtn.disabled = v.title.length === 0;
  }

  function resetForm() {
    editingId = null;
    titleInput.value = "";
    preferenceInput.value = 3;
    urgencyInput.value = 3;
    difficultyInput.value = 3;
    formTitle.textContent = THEMES[theme].titlePrefix + "오늘 할일 추가";
    saveBtn.textContent = "+ 추가하기";
    cancelBtn.hidden = true;
    updatePreview();
  }

  function beginEditing(task) {
    editingId = task.id;
    titleInput.value = task.title;
    preferenceInput.value = task.preference;
    urgencyInput.value = task.urgency;
    difficultyInput.value = task.difficulty;
    formTitle.textContent = THEMES[theme].titlePrefix + "할일 수정";
    saveBtn.textContent = "수정하기";
    cancelBtn.hidden = false;
    updatePreview();
    titleInput.scrollIntoView({ behavior: "smooth", block: "center" });
  }

  function saveTask() {
    const v = currentFormValues();
    if (!v.title) return;
    if (editingId) {
      const t = tasks.find((x) => x.id === editingId);
      if (t) Object.assign(t, v);
    } else {
      tasks.push({
        id: crypto.randomUUID ? crypto.randomUUID() : String(Date.now() + Math.random()),
        isDone: false,
        createdDate: todayString(),
        ...v
      });
    }
    saveTasks();
    resetForm();
    renderList();
  }

  [preferenceInput, urgencyInput, difficultyInput].forEach((input) =>
    input.addEventListener("input", updatePreview)
  );
  titleInput.addEventListener("input", updatePreview);
  saveBtn.addEventListener("click", saveTask);
  cancelBtn.addEventListener("click", resetForm);
  titleInput.addEventListener("keydown", (e) => {
    if (e.key === "Enter") saveTask();
  });

  // ---------- List ----------

  const taskListEl = el("taskList");
  const emptyStateEl = el("emptyState");
  const listCountEl = el("listCount");
  const listTitleEl = el("listTitle");

  function renderList() {
    const sorted = sortedTasks();
    listCountEl.textContent = `${tasks.length}개 · 점수 높은 순`;
    listTitleEl.textContent = THEMES[theme].titlePrefix + "할일 목록";
    el("exportBtn").disabled = tasks.length === 0;

    taskListEl.innerHTML = "";
    emptyStateEl.style.display = sorted.length === 0 ? "block" : "none";

    sorted.forEach((task, index) => {
      const rank = index + 1;
      const rankColor = rankColorFor(rank);

      const row = document.createElement("div");
      row.className = "task-row" + (rank === 1 ? " rank-1" : "") + (task.isDone ? " done" : "");
      row.style.setProperty("--rank-color", rankColor);

      const checkBtn = document.createElement("button");
      checkBtn.className = "checkbox-btn" + (task.isDone ? " checked" : "");
      checkBtn.textContent = task.isDone ? "●" : "○";
      checkBtn.setAttribute("aria-label", "완료 표시");
      checkBtn.addEventListener("click", (e) => {
        e.stopPropagation();
        task.isDone = !task.isDone;
        saveTasks();
        renderList();
      });

      const badge = document.createElement("div");
      badge.className = "rank-badge";
      badge.textContent = rank;

      const radarCanvas = document.createElement("canvas");
      radarCanvas.className = "task-radar";
      radarCanvas.width = 48;
      radarCanvas.height = 48;

      const body = document.createElement("div");
      body.className = "task-body";
      const titleRow = document.createElement("div");
      titleRow.className = "task-title-row";
      const titleEl = document.createElement("span");
      titleEl.className = "task-title" + (task.isDone ? " done" : "");
      titleEl.textContent = task.title;
      const dateEl = document.createElement("span");
      dateEl.className = "task-date";
      dateEl.textContent = shortDate(task.createdDate || todayString());
      titleRow.append(titleEl, dateEl);
      const tags = document.createElement("div");
      tags.className = "task-tags";
      tags.innerHTML = `
        <span class="tag pink">선호 ${task.preference}</span>
        <span class="tag orange">긴급 ${task.urgency}</span>
        <span class="tag purple">난이도 ${task.difficulty}</span>`;
      body.append(titleRow, tags);

      const scoreEl = document.createElement("div");
      scoreEl.className = "task-score";
      scoreEl.innerHTML = `${score(task).toFixed(1)}<small>점</small>`;

      const deleteBtn = document.createElement("button");
      deleteBtn.className = "delete-btn";
      deleteBtn.textContent = "🗑";
      deleteBtn.setAttribute("aria-label", "삭제");
      deleteBtn.addEventListener("click", (e) => {
        e.stopPropagation();
        tasks = tasks.filter((t) => t.id !== task.id);
        if (editingId === task.id) resetForm();
        saveTasks();
        renderList();
      });

      row.addEventListener("click", () => beginEditing(task));
      row.append(checkBtn, badge, radarCanvas, body, scoreEl, deleteBtn);
      taskListEl.appendChild(row);

      drawRadar(radarCanvas, task, { color: rankColor });
    });
  }

  function rankColorFor(rank) {
    const t = THEMES[theme];
    if (rank === 1) return t.rank1;
    if (rank === 2) return t.rank2;
    if (rank === 3) return t.rank3;
    return t.fallback;
  }

  // ---------- Theme ----------

  function applyTheme() {
    document.documentElement.setAttribute("data-theme", theme);
    document.querySelectorAll(".theme-btn").forEach((btn) => {
      btn.classList.toggle("active", btn.dataset.theme === theme);
    });
    renderSnow();
    resetForm();
    renderList();
  }

  document.querySelectorAll(".theme-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      theme = btn.dataset.theme;
      localStorage.setItem(STORAGE_THEME, theme);
      applyTheme();
    });
  });

  // ---------- Snow / decoration overlay ----------

  function renderSnow() {
    const layer = el("snowLayer");
    layer.innerHTML = "";
    const overlay = THEMES[theme].overlay;
    if (!overlay) return;
    for (let i = 0; i < 24; i++) {
      const span = document.createElement("span");
      span.className = "snow-flake";
      span.textContent = overlay.symbols[i % overlay.symbols.length];
      span.style.left = Math.random() * 100 + "%";
      span.style.fontSize = 12 + Math.random() * 10 + "px";
      span.style.animationDuration = 7 + Math.random() * 8 + "s";
      span.style.animationDelay = Math.random() * 6 + "s";
      if (overlay.white) span.style.color = "rgba(255,255,255,0.6)";
      layer.appendChild(span);
    }
  }

  // ---------- Export ----------

  function buildCSV() {
    const sorted = sortedTasks();
    let csv = "날짜,순위,할일,선호도,긴급성,난이도,점수\n";
    sorted.forEach((task, i) => {
      const t = task.title.replace(/"/g, '""');
      csv += `${task.createdDate || todayString()},${i + 1},"${t}",${task.preference},${task.urgency},${task.difficulty},${score(task).toFixed(1)}\n`;
    });
    return csv;
  }

  el("exportBtn").addEventListener("click", async () => {
    const csv = buildCSV();
    const today = todayString();
    const filename = `오늘의 할일_${today}.csv`;
    const blob = new Blob(["﻿" + csv], { type: "text/csv;charset=utf-8" });

    if (navigator.canShare && navigator.canShare({ files: [new File([blob], filename, { type: "text/csv" })] })) {
      try {
        await navigator.share({ files: [new File([blob], filename, { type: "text/csv" })], title: filename });
        return;
      } catch {
        // 사용자가 취소했거나 공유 실패 -> 아래 다운로드 방식으로 대체
      }
    }

    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  });

  // ---------- Init ----------

  applyTheme();
})();
