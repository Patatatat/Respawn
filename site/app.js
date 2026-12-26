(function () {
  const canvas = document.getElementById("echo-demo-canvas");
  const playBtn = document.getElementById("demo-play-btn");
  const phaseLabel = document.getElementById("demo-phase-label");
  const motionBtn = document.getElementById("reduced-motion-btn");
  const ctx = canvas ? canvas.getContext("2d") : null;

  const W = 960;
  const H = 360;
  const FLOOR_Y = 300;
  const TOTAL_FRAMES = 420; // 7s loop @ 60fps

  const prefersReduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let reducedMotion = prefersReduced;
  let isPlaying = !prefersReduced;
  let frame = prefersReduced ? 270 : 0;

  function applyMotionUI() {
    document.body.classList.toggle("reduced-motion", reducedMotion);
    if (motionBtn) {
      motionBtn.setAttribute("aria-pressed", String(reducedMotion));
      motionBtn.textContent = reducedMotion ? "Motion: Reduced" : "Motion: Full";
    }
    if (playBtn) {
      playBtn.setAttribute("aria-pressed", String(!isPlaying));
      playBtn.textContent = isPlaying ? "Pause Demo" : "Play Demo";
    }
  }

  function lerp(a, b, t) {
    return a + (b - a) * Math.max(0, Math.min(1, t));
  }

  function drawActor(x, y, color, label, isGhost, progress) {
    const bw = 22;
    const bh = 36;
    ctx.save();
    ctx.translate(x, y - bh / 2);

    if (isGhost) {
      ctx.fillStyle = color + "44";
      ctx.strokeStyle = color;
      ctx.lineWidth = 2;
      ctx.setLineDash([4, 3]);
      ctx.fillRect(-bw / 2, -bh / 2, bw, bh);
      ctx.strokeRect(-bw / 2, -bh / 2, bw, bh);
      ctx.setLineDash([]);

      // Progress bar
      ctx.fillStyle = "#0f172a";
      ctx.fillRect(-13, -bh / 2 - 9, 26, 4);
      ctx.fillStyle = color;
      ctx.fillRect(-13, -bh / 2 - 9, 26 * Math.max(0, 1 - progress), 4);
    } else {
      ctx.fillStyle = "#f8fafc";
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 2;
      ctx.fillRect(-bw / 2, -bh / 2, bw, bh);
      ctx.strokeRect(-bw / 2, -bh / 2, bw, bh);
      // Visor
      ctx.fillStyle = "#0ea5e9";
      ctx.fillRect(2, -bh / 2 + 6, 8, 5);
      // Chevron
      ctx.fillStyle = "#38bdf8";
      ctx.beginPath();
      ctx.moveTo(-5, -bh / 2 - 11);
      ctx.lineTo(5, -bh / 2 - 11);
      ctx.lineTo(0, -bh / 2 - 5);
      ctx.closePath();
      ctx.fill();
    }

    ctx.fillStyle = color;
    ctx.font = "bold 11px system-ui, sans-serif";
    ctx.textAlign = "center";
    ctx.fillText(label, 0, -bh / 2 - 14);
    ctx.restore();
  }

  function render() {
    if (!ctx) return;

    // Background & grid
    ctx.fillStyle = "#0f172a";
    ctx.fillRect(0, 0, W, H);

    ctx.strokeStyle = "#1e293b";
    ctx.lineWidth = 1;
    for (let x = 30; x < W - 30; x += 30) {
      ctx.beginPath();
      ctx.moveTo(x, 24);
      ctx.lineTo(x, FLOOR_Y);
      ctx.stroke();
    }
    for (let y = 24; y < FLOOR_Y; y += 30) {
      ctx.beginPath();
      ctx.moveTo(30, y);
      ctx.lineTo(W - 30, y);
      ctx.stroke();
    }

    // Echo & Live positions for cooperative Attempt 3
    const pE1 = frame / 340;
    const e1x = frame < 90 ? lerp(84, 210, frame / 90) : (frame < 300 ? 210 : lerp(210, 290, (frame - 300) / 40));
    const e1Visible = frame < 345;
    const plateAActive = e1Visible && Math.abs(e1x - 210) < 32;

    const pE2 = frame / 380;
    let e2x = 84;
    let e2y = FLOOR_Y;
    if (frame < 180) {
      const t = frame / 180;
      e2x = lerp(84, 570, t);
      if (e2x > 240 && e2x < 340) {
        e2y = FLOOR_Y - Math.sin(((e2x - 240) / 100) * Math.PI) * 62;
      }
    } else if (frame < 340) {
      e2x = 570;
    } else {
      e2x = lerp(570, 660, (frame - 340) / 40);
    }
    const e2Visible = frame < 385;
    const plateBActive = e2Visible && Math.abs(e2x - 570) < 32;

    let lx = 84;
    let ly = FLOOR_Y;
    if (frame < 80) {
      lx = lerp(84, 240, frame / 80);
    } else if (frame < 130) {
      const t = (frame - 80) / 50;
      lx = lerp(240, 340, t);
      ly = FLOOR_Y - Math.sin(t * Math.PI) * 64;
    } else if (frame < 190) {
      lx = lerp(340, 480, (frame - 130) / 60);
    } else if (frame < 245) {
      const t = (frame - 190) / 55;
      lx = lerp(480, 570, t);
      ly = lerp(FLOOR_Y, 232, Math.sin(t * Math.PI * 0.5)) - Math.sin(t * Math.PI) * 26;
    } else if (frame < 275) {
      lx = 570;
      ly = 232;
    } else if (frame < 325) {
      const t = (frame - 275) / 50;
      lx = lerp(570, 695, t);
      ly = lerp(232, FLOOR_Y, t) - Math.sin(t * Math.PI) * 42;
    } else {
      lx = lerp(695, 855, Math.min(1, (frame - 325) / 80));
    }
    const relayActive = frame >= 255;

    // Conduit wires
    function wire(pts, on, col) {
      ctx.strokeStyle = on ? col : "#334155";
      ctx.lineWidth = on ? 3 : 2;
      ctx.beginPath();
      ctx.moveTo(pts[0][0], pts[0][1]);
      for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]);
      ctx.stroke();
    }
    wire([[210, 304], [210, 326], [460, 326], [460, 300]], plateAActive, "#2dd4bf");
    wire([[570, 304], [570, 340], [730, 340], [730, 300]], plateBActive, "#a78bfa");
    wire([[570, 212], [570, 152], [855, 152], [855, 224]], relayActive, "#10b981");

    // Walls / Floor / Platforms
    ctx.fillStyle = "#1e293b";
    ctx.strokeStyle = "#475569";
    ctx.lineWidth = 2;
    const blocks = [
      [0, FLOOR_Y, W, H - FLOOR_Y],
      [0, 0, W, 24],
      [0, 0, 30, H],
      [W - 30, 0, 30, H],
      [350, 246, 68, 15],
      [450, 24, 20, 160],
      [518, 232, 106, 14],
      [720, 24, 20, 180],
    ];
    for (const [bx, by, bw, bh] of blocks) {
      ctx.fillRect(bx, by, bw, bh);
      ctx.strokeRect(bx, by, bw, bh);
    }

    // Plates
    ctx.fillStyle = plateAActive ? "#2dd4bf" : "#115e59";
    ctx.fillRect(182, plateAActive ? 297 : 292, 56, plateAActive ? 4 : 8);
    ctx.fillStyle = plateBActive ? "#a78bfa" : "#4c1d95";
    ctx.fillRect(542, plateBActive ? 297 : 292, 56, plateBActive ? 4 : 8);

    // Hazards
    function spikes(cx) {
      ctx.fillStyle = "#ef4444";
      for (let i = -2; i < 2; i++) {
        const x0 = cx + i * 11;
        ctx.beginPath();
        ctx.moveTo(x0, FLOOR_Y);
        ctx.lineTo(x0 + 5.5, FLOOR_Y - 14);
        ctx.lineTo(x0 + 11, FLOOR_Y);
        ctx.closePath();
        ctx.fill();
      }
    }
    spikes(290);
    spikes(660);

    // Gates
    function gate(x, yTop, open, col, label) {
      if (open) {
        ctx.fillStyle = col + "18";
        ctx.fillRect(x, yTop, 20, FLOOR_Y - yTop);
        ctx.fillStyle = col;
        ctx.fillRect(x - 2, yTop, 24, 8);
      } else {
        ctx.fillStyle = "#1e293b";
        ctx.strokeStyle = col;
        ctx.lineWidth = 2;
        ctx.fillRect(x, yTop, 20, FLOOR_Y - yTop);
        ctx.strokeRect(x, yTop, 20, FLOOR_Y - yTop);
      }
      ctx.fillStyle = col;
      ctx.font = "bold 11px system-ui, sans-serif";
      ctx.textAlign = "center";
      ctx.fillText(label, x + 10, yTop - 6);
    }
    gate(450, 184, plateAActive, "#2dd4bf", "A");
    gate(720, 204, plateBActive, "#a78bfa", "B");

    // Relay Switch
    ctx.fillStyle = "#1e293b";
    ctx.strokeStyle = relayActive ? "#10b981" : "#64748b";
    ctx.fillRect(556, 200, 28, 24);
    ctx.strokeRect(556, 200, 28, 24);
    ctx.fillStyle = relayActive ? "#10b981" : "#f59e0b";
    ctx.beginPath();
    ctx.arc(570, 212, 5, 0, Math.PI * 2);
    ctx.fill();

    // Exit Portal
    ctx.fillStyle = relayActive ? "#10b98155" : "#0f172a";
    ctx.strokeStyle = relayActive ? "#10b981" : "#64748b";
    ctx.lineWidth = 3;
    ctx.fillRect(835, 224, 40, 76);
    ctx.strokeRect(835, 224, 40, 76);
    ctx.fillStyle = relayActive ? "#34d399" : "#94a3b8";
    ctx.font = "bold 10px system-ui, sans-serif";
    ctx.textAlign = "center";
    ctx.fillText(relayActive ? "OPEN" : "LOCKED", 855, 216);

    // Actors
    if (e1Visible) drawActor(e1x, FLOOR_Y, "#2dd4bf", "E1", true, pE1);
    if (e2Visible) drawActor(e2x, e2y, "#a78bfa", "E2", true, pE2);
    drawActor(lx, ly, "#38bdf8", "LIVE", false, 0);

    // Phase label update
    if (phaseLabel) {
      if (frame < 120) {
        phaseLabel.textContent = "Step 1: E1 holds Plate A so Gate A opens for E2 and LIVE.";
      } else if (frame < 255) {
        phaseLabel.textContent = "Step 2: E2 holds Plate B while LIVE jumps to the center Relay.";
      } else if (frame < 370) {
        phaseLabel.textContent = "Step 3: Relay powers Exit for 10s — LIVE crosses Gate B to escape!";
      } else {
        phaseLabel.textContent = "Chamber 01 complete — looping cooperative replay schematic.";
      }
    }
  }

  function tick() {
    if (isPlaying && !reducedMotion) {
      frame = (frame + 1) % TOTAL_FRAMES;
    }
    render();
    window.requestAnimationFrame(tick);
  }

  if (playBtn) {
    playBtn.addEventListener("click", function () {
      if (reducedMotion) {
        reducedMotion = false;
      }
      isPlaying = !isPlaying;
      applyMotionUI();
    });
  }

  if (motionBtn) {
    motionBtn.addEventListener("click", function () {
      reducedMotion = !reducedMotion;
      if (reducedMotion) {
        isPlaying = false;
      }
      applyMotionUI();
      render();
    });
  }

  applyMotionUI();
  render();
  window.requestAnimationFrame(tick);
})();
