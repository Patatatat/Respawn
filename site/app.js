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

  function drawCautionStrip(x, y, w, h) {
    ctx.save();
    ctx.beginPath();
    ctx.rect(x, y, w, h);
    ctx.clip();
    ctx.fillStyle = "#1e293b";
    ctx.fillRect(x, y, w, h);
    ctx.fillStyle = "#f59e0b";
    for (let sx = x - h; sx < x + w + h; sx += 16) {
      ctx.beginPath();
      ctx.moveTo(sx, y + h);
      ctx.lineTo(sx + 6, y);
      ctx.lineTo(sx + 14, y);
      ctx.lineTo(sx + 8, y + h);
      ctx.closePath();
      ctx.fill();
    }
    ctx.restore();
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 1.5;
    ctx.strokeRect(x, y, w, h);
  }

  function drawPill(x, y, text, color) {
    ctx.save();
    ctx.font = "bold 10px system-ui, sans-serif";
    const tw = Math.max(24, ctx.measureText(text).width + 10);
    ctx.fillStyle = "rgba(15, 23, 42, 0.92)";
    ctx.fillRect(x - tw / 2, y - 10, tw, 13);
    ctx.fillStyle = color;
    ctx.textAlign = "center";
    ctx.fillText(text, x, y);
    ctx.restore();
  }

  function drawActor(x, y, color, label, isGhost, progress) {
    const bw = 22;
    const bh = 36;
    ctx.save();
    ctx.translate(x, y - bh / 2);

    if (isGhost) {
      ctx.fillStyle = color + "55";
      ctx.strokeStyle = color;
      ctx.lineWidth = 2;
      ctx.setLineDash([4, 3]);
      ctx.fillRect(-bw / 2, -bh / 2, bw, bh);
      ctx.strokeRect(-bw / 2, -bh / 2, bw, bh);
      ctx.setLineDash([]);

      // Horizontal holographic scanlines
      ctx.strokeStyle = "rgba(255,255,255,0.55)";
      ctx.lineWidth = 1.2;
      for (let sy = -bh / 2 + 6; sy < bh / 2 - 4; sy += 7) {
        ctx.beginPath();
        ctx.moveTo(-bw / 2 + 2, sy);
        ctx.lineTo(bw / 2 - 2, sy);
        ctx.stroke();
      }

      // High-contrast progress bar pill
      ctx.fillStyle = "#0f172a";
      ctx.fillRect(-15, -bh / 2 - 11, 30, 6);
      ctx.fillStyle = color;
      ctx.fillRect(-13, -bh / 2 - 9, 26 * Math.max(0, 1 - progress), 2.5);
    } else {
      // Option A1 solid charcoal runner with glowing cyan visor
      ctx.fillStyle = "rgba(15, 23, 42, 0.25)";
      ctx.fillRect(-bw / 2 - 2, bh / 2 - 2, bw + 4, 4);

      ctx.fillStyle = "#334155";
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 2.2;
      ctx.fillRect(-bw / 2, -bh / 2, bw, bh);
      ctx.strokeRect(-bw / 2, -bh / 2, bw, bh);
      // Helmet highlight
      ctx.fillStyle = "#475569";
      ctx.fillRect(-bw / 2 + 2, -bh / 2 + 2, bw - 4, 11);
      // Glowing cyan visor
      ctx.fillStyle = "#0f172a";
      ctx.fillRect(1, -bh / 2 + 5, 10, 7);
      ctx.fillStyle = "#22d3ee";
      ctx.fillRect(2.5, -bh / 2 + 6.5, 7, 4);
      // Cyan core
      ctx.fillStyle = "#38bdf8";
      ctx.fillRect(-3, 0, 6, 4);
      // Overhead chevron
      ctx.fillStyle = "#22d3ee";
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 1.4;
      ctx.beginPath();
      ctx.moveTo(-6, -bh / 2 - 12);
      ctx.lineTo(6, -bh / 2 - 12);
      ctx.lineTo(0, -bh / 2 - 5);
      ctx.closePath();
      ctx.fill();
      ctx.stroke();
    }

    ctx.restore();
    drawPill(x, y - bh - 16, label, isGhost ? color : "#38bdf8");
  }

  function render() {
    if (!ctx) return;

    // Option A1 bright ceramic calibration lab backdrop
    ctx.fillStyle = "#e2e8f0";
    ctx.fillRect(0, 0, W, H);

    // Subtle 48x48 ceramic wall panel grid
    for (let x = 30; x < W - 30; x += 48) {
      for (let y = 24; y < FLOOR_Y; y += 48) {
        ctx.fillStyle = "#edf2f7";
        ctx.fillRect(x + 1, y + 1, 46, 46);
        ctx.strokeStyle = "#cbd5e1";
        ctx.lineWidth = 1;
        ctx.strokeRect(x + 0.5, y + 0.5, 47, 47);
      }
    }

    // Dado rail
    ctx.fillStyle = "#dbe4ee";
    ctx.fillRect(30, 224, W - 60, FLOOR_Y - 224);
    ctx.strokeStyle = "#94a3b8";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(30, 224);
    ctx.lineTo(W - 30, 224);
    ctx.stroke();

    // Recessed ceiling lights
    for (const lx of [140, 360, 580, 790]) {
      ctx.fillStyle = "#94a3b8";
      ctx.fillRect(lx, 24, 96, 8);
      ctx.fillStyle = "#f8fafc";
      ctx.fillRect(lx + 4, 26, 88, 4);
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

    // Cobalt recessed signal conduits
    function wire(pts, on, col) {
      ctx.beginPath();
      ctx.moveTo(pts[0][0], pts[0][1]);
      for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]);
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 7;
      ctx.stroke();
      ctx.strokeStyle = on ? col : "#94a3b8";
      ctx.lineWidth = 3.5;
      ctx.stroke();
    }
    wire([[210, 304], [210, 326], [460, 326], [460, 300]], plateAActive, "#14b8a6");
    wire([[570, 304], [570, 340], [730, 340], [730, 300]], plateBActive, "#8b5cf6");
    wire([[570, 212], [570, 152], [855, 152], [855, 224]], relayActive, "#10b981");

    // Walls / Floor / Pillars
    const wallBlocks = [
      [0, FLOOR_Y, W, H - FLOOR_Y],
      [0, 0, W, 24],
      [0, 0, 30, H],
      [W - 30, 0, 30, H],
      [450, 24, 20, 160],
      [720, 24, 20, 180],
    ];
    for (const [bx, by, bw, bh] of wallBlocks) {
      ctx.fillStyle = "#cbd5e1";
      ctx.fillRect(bx, by, bw, bh);
      ctx.fillStyle = "#f1f5f9";
      ctx.fillRect(bx + 2, by + 2, bw - 4, 5);
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 2.2;
      ctx.strokeRect(bx, by, bw, bh);
    }

    drawCautionStrip(30, FLOOR_Y, W - 60, 9);
    drawCautionStrip(450, 176, 20, 8);
    drawCautionStrip(720, 196, 20, 8);

    // Floating platform beams
    for (const [px, py, pw, ph] of [[350, 246, 68, 15], [518, 232, 106, 14]]) {
      ctx.fillStyle = "#cbd5e1";
      ctx.fillRect(px, py, pw, ph);
      ctx.fillStyle = "#f8fafc";
      ctx.fillRect(px + 1, py + 1, pw - 2, 4);
      drawCautionStrip(px, py + ph - 6, pw, 6);
      ctx.strokeStyle = "#0f172a";
      ctx.lineWidth = 1.8;
      ctx.strokeRect(px, py, pw, ph);
    }

    // Spawn marker
    ctx.fillStyle = "#0f172a";
    ctx.fillRect(62, FLOOR_Y - 4, 44, 5);
    ctx.fillStyle = "#0284c7";
    ctx.fillRect(65, FLOOR_Y - 3, 38, 3);

    // Plates
    ctx.fillStyle = "#1e293b";
    ctx.fillRect(178, FLOOR_Y - 3, 64, 6);
    ctx.fillStyle = plateAActive ? "#14b8a6" : "#0f766e";
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 1.6;
    ctx.fillRect(182, plateAActive ? 295 : 290, 56, plateAActive ? 5 : 9);
    ctx.strokeRect(182, plateAActive ? 295 : 290, 56, plateAActive ? 5 : 9);

    ctx.fillStyle = "#1e293b";
    ctx.fillRect(538, FLOOR_Y - 3, 64, 6);
    ctx.fillStyle = plateBActive ? "#8b5cf6" : "#5b21b6";
    ctx.fillRect(542, plateBActive ? 295 : 290, 56, plateBActive ? 5 : 9);
    ctx.strokeRect(542, plateBActive ? 295 : 290, 56, plateBActive ? 5 : 9);

    // Cel-shaded plasma spikes
    function spikes(cx) {
      for (let i = -2; i < 2; i++) {
        const x0 = cx + i * 11;
        ctx.fillStyle = "#ef4444";
        ctx.strokeStyle = "#7f1d1d";
        ctx.lineWidth = 1.6;
        ctx.beginPath();
        ctx.moveTo(x0, FLOOR_Y - 2);
        ctx.lineTo(x0 + 5.5, FLOOR_Y - 17);
        ctx.lineTo(x0 + 11, FLOOR_Y - 2);
        ctx.closePath();
        ctx.fill();
        ctx.stroke();
        ctx.fillStyle = "#fef2f2";
        ctx.beginPath();
        ctx.moveTo(x0 + 3.5, FLOOR_Y - 2);
        ctx.lineTo(x0 + 5.5, FLOOR_Y - 11);
        ctx.lineTo(x0 + 7.5, FLOOR_Y - 2);
        ctx.closePath();
        ctx.fill();
      }
      ctx.fillStyle = "#1e293b";
      ctx.fillRect(cx - 24, FLOOR_Y - 4, 48, 5);
    }
    spikes(290);
    spikes(660);

    // Laser gates
    function gate(x, yTop, open, col, label) {
      if (open) {
        ctx.fillStyle = col + "22";
        ctx.fillRect(x, yTop, 20, FLOOR_Y - yTop);
      } else {
        ctx.fillStyle = col + "55";
        ctx.fillRect(x, yTop, 20, FLOOR_Y - yTop);
        ctx.fillStyle = col;
        ctx.fillRect(x + 4, yTop + 6, 4, FLOOR_Y - yTop - 10);
        ctx.fillRect(x + 12, yTop + 6, 4, FLOOR_Y - yTop - 10);
        ctx.strokeStyle = "#0f172a";
        ctx.lineWidth = 1.8;
        ctx.strokeRect(x, yTop, 20, FLOOR_Y - yTop);
      }
      ctx.fillStyle = "#1e293b";
      ctx.fillRect(x - 3, yTop, 26, 9);
      drawPill(x + 10, yTop - 6, label, col);
    }
    gate(450, 184, plateAActive, "#14b8a6", "A");
    gate(720, 204, plateBActive, "#8b5cf6", "B");

    // Relay console
    ctx.fillStyle = "#475569";
    ctx.fillRect(565, 220, 10, 12);
    ctx.fillStyle = "#1e293b";
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 2;
    ctx.fillRect(554, 198, 32, 24);
    ctx.strokeRect(554, 198, 32, 24);
    ctx.fillStyle = relayActive ? "#10b981" : "#f59e0b";
    ctx.beginPath();
    ctx.arc(570, 210, 5.5, 0, Math.PI * 2);
    ctx.fill();

    // Exit portal arch
    ctx.fillStyle = "#cbd5e1";
    ctx.strokeStyle = "#0f172a";
    ctx.lineWidth = 2.4;
    ctx.fillRect(830, 218, 50, 82);
    ctx.strokeRect(830, 218, 50, 82);
    ctx.fillStyle = relayActive ? "#10b981" : "#1e293b";
    ctx.fillRect(836, 228, 38, 72);
    if (relayActive) {
      ctx.fillStyle = "#6ee7b7";
      ctx.beginPath();
      ctx.ellipse(855, 264, 12, 24, 0, 0, Math.PI * 2);
      ctx.fill();
    }
    drawPill(855, 212, relayActive ? "OPEN" : "LOCKED", relayActive ? "#34d399" : "#cbd5e1");

    // Actors
    if (e1Visible) drawActor(e1x, FLOOR_Y, "#14b8a6", "E1", true, pE1);
    if (e2Visible) drawActor(e2x, e2y, "#8b5cf6", "E2", true, pE2);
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
