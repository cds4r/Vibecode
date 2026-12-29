const canvas = document.getElementById("game");
const hint = document.getElementById("hint");
const ctx = canvas.getContext("2d");

const BEST_KEY = "turtle-run-best";

let viewW = 390;
let viewH = 844;
let groundY = 640;
let lastTime = 0;
let state = "ready";
let score = 0;
let best = Number(localStorage.getItem(BEST_KEY) || 0);
let speed = 280;
let distance = 0;
let spawnIn = 420;
let night = 0;
let shake = 0;
let runCycle = 0;
let clouds = [];
let pebbles = [];
let obstacles = [];
let audioCtx = null;

const turtle = {
  x: 72,
  y: 0,
  vy: 0,
  onGround: true,
  shell: false,
  blink: 0,
};

function resize() {
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  viewW = window.innerWidth;
  viewH = window.innerHeight;
  canvas.width = Math.floor(viewW * dpr);
  canvas.height = Math.floor(viewH * dpr);
  canvas.style.width = viewW + "px";
  canvas.style.height = viewH + "px";
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  groundY = Math.round(viewH * (viewW > viewH ? 0.7 : 0.6));
  turtle.x = Math.max(64, Math.round(viewW * 0.16));
  if (turtle.onGround) turtle.y = 0;
  seedDecor();
}

function seedDecor() {
  clouds = [];
  pebbles = [];
  for (let i = 0; i < 5; i++) {
    clouds.push({
      x: (i * viewW) / 4 + 20,
      y: 48 + (i % 3) * 28,
      s: 0.7 + (i % 3) * 0.25,
    });
  }
  for (let i = 0; i < 18; i++) {
    pebbles.push({
      x: (i * 73) % (viewW + 40),
      y: 10 + (i % 4) * 7,
      r: 1.4 + (i % 3),
    });
  }
}

function beep(freq, dur, type) {
  if (!audioCtx) return;
  const osc = audioCtx.createOscillator();
  const gain = audioCtx.createGain();
  osc.type = type || "square";
  osc.frequency.value = freq;
  gain.gain.value = 0.04;
  osc.connect(gain);
  gain.connect(audioCtx.destination);
  osc.start();
  gain.gain.exponentialRampToValueAtTime(0.0001, audioCtx.currentTime + dur);
  osc.stop(audioCtx.currentTime + dur);
}

function unlockAudio() {
  if (audioCtx) return;
  const Ctx = window.AudioContext || window.webkitAudioContext;
  if (!Ctx) return;
  audioCtx = new Ctx();
}

function resetRun() {
  state = "run";
  score = 0;
  speed = Math.min(340, viewW * 0.72);
  distance = 0;
  spawnIn = 380;
  night = 0;
  shake = 0;
  obstacles = [];
  turtle.y = 0;
  turtle.vy = 0;
  turtle.onGround = true;
  turtle.shell = false;
  hint.classList.remove("show");
}

function jump() {
  unlockAudio();
  if (state === "ready" || state === "dead") {
    resetRun();
    beep(520, 0.08);
    return;
  }
  if (state !== "run" || !turtle.onGround || turtle.shell) return;
  turtle.vy = -Math.min(760, viewH * 1.05);
  turtle.onGround = false;
  beep(640, 0.07);
}

function setShell(on) {
  if (state !== "run") return;
  if (on && !turtle.onGround) return;
  turtle.shell = on;
}

function turtleBox() {
  const h = turtle.shell ? 30 : 52;
  const w = turtle.shell ? 60 : 56;
  const bottom = groundY + turtle.y;
  return { x: turtle.x - w * 0.42, y: bottom - h, w, h };
}

function hits(a, b) {
  return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
}

function spawnObstacle() {
  const canFly = score > 140;
  if (canFly && Math.random() < 0.3) {
    const low = Math.random() < 0.55;
    obstacles.push({
      kind: "gull",
      x: viewW + 30,
      y: groundY - (low ? 46 : 92),
      w: 46,
      h: 28,
      flap: Math.random() * 6,
    });
    return;
  }
  const roll = Math.random();
  if (roll < 0.34) {
    obstacles.push({ kind: "rock", x: viewW + 20, y: groundY - 28, w: 30, h: 28 });
  } else if (roll < 0.62) {
    obstacles.push({ kind: "wood", x: viewW + 20, y: groundY - 22, w: 54, h: 22 });
  } else if (roll < 0.84) {
    obstacles.push({ kind: "crab", x: viewW + 20, y: groundY - 24, w: 36, h: 24, step: 0 });
  } else {
    obstacles.push({ kind: "rocks", x: viewW + 20, y: groundY - 34, w: 48, h: 34 });
  }
}

function update(dt) {
  const scroll = state === "run" ? speed : 40;
  runCycle += dt * (state === "run" ? 10 : 3);

  for (const cloud of clouds) {
    cloud.x -= scroll * 0.18 * dt;
    if (cloud.x < -80) cloud.x = viewW + 40;
  }
  for (const pebble of pebbles) {
    pebble.x -= scroll * dt;
    if (pebble.x < -8) pebble.x += viewW + 40;
  }

  if (state !== "run") return;

  speed = Math.min(620, speed + dt * 8);
  distance += speed * dt;
  score = Math.floor(distance / 12);
  night += ((Math.floor(score / 400) % 2) - night) * Math.min(1, dt * 1.4);

  if (!turtle.onGround) {
    turtle.vy += 2100 * dt;
    turtle.y += turtle.vy * dt;
    if (turtle.y >= 0) {
      turtle.y = 0;
      turtle.vy = 0;
      turtle.onGround = true;
    }
  }

  turtle.blink -= dt;
  if (turtle.blink < -2.4) turtle.blink = 0.12;

  spawnIn -= speed * dt;
  if (spawnIn <= 0) {
    spawnObstacle();
    spawnIn = speed * (0.85 + Math.random() * 0.7);
  }

  const box = turtleBox();
  for (const obstacle of obstacles) {
    obstacle.x -= speed * dt;
    if (obstacle.kind === "gull") obstacle.flap += dt * 10;
    if (obstacle.kind === "crab") obstacle.step += dt * 8;
    if (hits(box, obstacle)) {
      state = "dead";
      shake = 10;
      turtle.shell = false;
      if (score > best) {
        best = score;
        localStorage.setItem(BEST_KEY, String(best));
      }
      beep(140, 0.22, "sawtooth");
      hint.textContent = "Тап — ещё раз";
      hint.classList.add("show");
    }
  }
  obstacles = obstacles.filter((obstacle) => obstacle.x + obstacle.w > -20);
  if (shake > 0) shake = Math.max(0, shake - dt * 28);
}

function lerpColor(a, b, t) {
  const parse = (hex) => [
    parseInt(hex.slice(1, 3), 16),
    parseInt(hex.slice(3, 5), 16),
    parseInt(hex.slice(5, 7), 16),
  ];
  const ca = parse(a);
  const cb = parse(b);
  const mix = ca.map((v, i) => Math.round(v + (cb[i] - v) * t));
  return `rgb(${mix[0]}, ${mix[1]}, ${mix[2]})`;
}

function drawBackground() {
  const skyTop = lerpColor("#6eb7dc", "#10203c", night);
  const skyBot = lerpColor("#f3e2b8", "#243656", night);
  const sky = ctx.createLinearGradient(0, 0, 0, groundY);
  sky.addColorStop(0, skyTop);
  sky.addColorStop(1, skyBot);
  ctx.fillStyle = sky;
  ctx.fillRect(0, 0, viewW, viewH);

  ctx.fillStyle = night > 0.5 ? "#f4f0d8" : "#ffe08a";
  ctx.beginPath();
  ctx.arc(78, 72, night > 0.5 ? 16 : 22, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = night > 0.5 ? "rgba(230,236,255,0.8)" : "rgba(255,255,255,0.82)";
  for (const cloud of clouds) {
    ctx.beginPath();
    ctx.ellipse(cloud.x, cloud.y, 28 * cloud.s, 12 * cloud.s, 0, 0, Math.PI * 2);
    ctx.ellipse(cloud.x + 18 * cloud.s, cloud.y + 2, 20 * cloud.s, 10 * cloud.s, 0, 0, Math.PI * 2);
    ctx.fill();
  }

  const shore = groundY - 58;
  const seaTop = shore - 42;
  ctx.fillStyle = lerpColor("#2f8fbf", "#16324f", night);
  ctx.fillRect(0, seaTop, viewW, 42);
  ctx.strokeStyle = "rgba(255,255,255,0.35)";
  ctx.lineWidth = 2;
  ctx.beginPath();
  for (let x = 0; x <= viewW; x += 16) {
    const y = seaTop + 12 + Math.sin(x * 0.04 + runCycle) * 3;
    if (x === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  }
  ctx.stroke();

  ctx.fillStyle = lerpColor("#e2c07a", "#8d7348", night);
  ctx.fillRect(0, shore, viewW, viewH - shore);
  ctx.fillStyle = lerpColor("#c9a45e", "#6e5834", night);
  ctx.fillRect(0, shore, viewW, 4);
  ctx.fillStyle = "rgba(90, 60, 24, 0.28)";
  for (const pebble of pebbles) {
    ctx.beginPath();
    ctx.arc(pebble.x, groundY + pebble.y, pebble.r, 0, Math.PI * 2);
    ctx.fill();
  }
}

function drawTurtle() {
  const x = turtle.x;
  const y = groundY + turtle.y;
  const bob = turtle.onGround && !turtle.shell ? Math.sin(runCycle) * 1.6 : 0;
  ctx.save();
  ctx.translate(x, y + bob);
  ctx.scale(1.15, 1.15);

  if (turtle.shell) {
    ctx.fillStyle = "#3f8a45";
    ctx.beginPath();
    ctx.ellipse(0, -16, 30, 17, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "#245c2c";
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.fillStyle = "#2f6d36";
    ctx.beginPath();
    ctx.ellipse(-6, -18, 8, 5, 0, 0, Math.PI * 2);
    ctx.ellipse(8, -14, 7, 4, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
    return;
  }

  const leg = Math.sin(runCycle) * (turtle.onGround ? 5 : 2);
  ctx.fillStyle = "#7dae4e";
  ctx.beginPath();
  ctx.ellipse(-18, -7 + leg, 8, 5, 0.35, 0, Math.PI * 2);
  ctx.ellipse(10, -7 - leg, 8, 5, -0.25, 0, Math.PI * 2);
  ctx.ellipse(-6, -5 - leg, 7, 4.5, 0, 0, Math.PI * 2);
  ctx.ellipse(2, -5 + leg, 7, 4.5, 0, 0, Math.PI * 2);
  ctx.fill();

  ctx.fillStyle = "#6a9a40";
  ctx.beginPath();
  ctx.moveTo(-26, -20);
  ctx.quadraticCurveTo(-40, -18, -34, -11);
  ctx.quadraticCurveTo(-26, -15, -22, -18);
  ctx.fill();

  ctx.fillStyle = "#3f8a45";
  ctx.beginPath();
  ctx.ellipse(-2, -26, 26, 18, 0, Math.PI, 0);
  ctx.quadraticCurveTo(24, -14, 22, -16);
  ctx.quadraticCurveTo(-2, -6, -28, -16);
  ctx.closePath();
  ctx.fill();
  ctx.strokeStyle = "#245c2c";
  ctx.lineWidth = 2;
  ctx.stroke();

  ctx.strokeStyle = "#2f6d36";
  ctx.lineWidth = 1.5;
  ctx.beginPath();
  ctx.moveTo(-16, -30);
  ctx.lineTo(-10, -18);
  ctx.moveTo(-2, -40);
  ctx.lineTo(-2, -16);
  ctx.moveTo(12, -30);
  ctx.lineTo(8, -18);
  ctx.stroke();

  ctx.fillStyle = "#8fbf5a";
  ctx.beginPath();
  ctx.ellipse(26, -24, 12, 9, 0.15, 0, Math.PI * 2);
  ctx.fill();
  ctx.fillStyle = "#1d2a16";
  ctx.beginPath();
  ctx.arc(30, -26, turtle.blink > 0 ? 0.7 : 1.8, 0, Math.PI * 2);
  ctx.fill();
  ctx.restore();
}

function drawObstacle(obstacle) {
  ctx.save();
  if (obstacle.kind === "rock" || obstacle.kind === "rocks") {
    ctx.fillStyle = "#6d6258";
    ctx.beginPath();
    ctx.moveTo(obstacle.x, obstacle.y + obstacle.h);
    ctx.lineTo(obstacle.x + 8, obstacle.y + 6);
    ctx.lineTo(obstacle.x + obstacle.w * 0.55, obstacle.y);
    ctx.lineTo(obstacle.x + obstacle.w, obstacle.y + obstacle.h);
    ctx.closePath();
    ctx.fill();
    if (obstacle.kind === "rocks") {
      ctx.fillStyle = "#85786c";
      ctx.beginPath();
      ctx.moveTo(obstacle.x + 18, obstacle.y + obstacle.h);
      ctx.lineTo(obstacle.x + 30, obstacle.y + 10);
      ctx.lineTo(obstacle.x + 46, obstacle.y + obstacle.h);
      ctx.closePath();
      ctx.fill();
    }
  } else if (obstacle.kind === "wood") {
    ctx.fillStyle = "#8a5a32";
    ctx.fillRect(obstacle.x, obstacle.y + 6, obstacle.w, 12);
    ctx.fillStyle = "#6d4324";
    ctx.fillRect(obstacle.x + 6, obstacle.y, 8, obstacle.h);
    ctx.fillRect(obstacle.x + obstacle.w - 16, obstacle.y + 2, 8, obstacle.h - 2);
  } else if (obstacle.kind === "crab") {
    const lift = Math.sin(obstacle.step) * 2;
    ctx.fillStyle = "#d4543c";
    ctx.beginPath();
    ctx.ellipse(obstacle.x + 18, obstacle.y + 14 + lift, 14, 9, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "#d4543c";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(obstacle.x + 6, obstacle.y + 16);
    ctx.lineTo(obstacle.x, obstacle.y + 8);
    ctx.moveTo(obstacle.x + 30, obstacle.y + 16);
    ctx.lineTo(obstacle.x + 36, obstacle.y + 8);
    ctx.stroke();
    ctx.fillStyle = "#1d2a16";
    ctx.fillRect(obstacle.x + 12, obstacle.y + 8 + lift, 2, 2);
    ctx.fillRect(obstacle.x + 22, obstacle.y + 8 + lift, 2, 2);
  } else if (obstacle.kind === "gull") {
    const wing = Math.sin(obstacle.flap) * 8;
    ctx.fillStyle = "#f7f4ee";
    ctx.beginPath();
    ctx.ellipse(obstacle.x + 22, obstacle.y + 14, 16, 7, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "#d9d3c7";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(obstacle.x + 16, obstacle.y + 14);
    ctx.lineTo(obstacle.x + 4, obstacle.y + 8 - wing);
    ctx.moveTo(obstacle.x + 26, obstacle.y + 14);
    ctx.lineTo(obstacle.x + 42, obstacle.y + 8 + wing);
    ctx.stroke();
    ctx.fillStyle = "#e0a23a";
    ctx.beginPath();
    ctx.moveTo(obstacle.x + 36, obstacle.y + 14);
    ctx.lineTo(obstacle.x + 46, obstacle.y + 16);
    ctx.lineTo(obstacle.x + 36, obstacle.y + 18);
    ctx.fill();
  }
  ctx.restore();
}

function drawHud() {
  ctx.fillStyle = night > 0.5 ? "#f4f0d8" : "#1d3a32";
  ctx.font = "700 18px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
  ctx.textAlign = "right";
  const top = 28 + (window.visualViewport ? 0 : 0);
  const safeTop = 36;
  ctx.fillText(String(score).padStart(5, "0"), viewW - 18, safeTop);
  ctx.font = "600 13px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
  ctx.fillText("рекорд " + String(best).padStart(5, "0"), viewW - 18, safeTop + 20);

  if (state === "ready") {
    ctx.textAlign = "center";
    ctx.font = "800 42px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
    ctx.fillText("Черепаха", viewW / 2, viewH * 0.28);
    ctx.font = "600 16px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
    ctx.fillText("Беги, прыгай через камни и прячься от чаек", viewW / 2, viewH * 0.28 + 32);
  }

  if (state === "dead") {
    ctx.textAlign = "center";
    ctx.font = "800 36px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
    ctx.fillText("Столкновение", viewW / 2, viewH * 0.3);
    ctx.font = "600 16px -apple-system, BlinkMacSystemFont, Segoe UI, sans-serif";
    ctx.fillText("Счёт " + score, viewW / 2, viewH * 0.3 + 30);
  }
  ctx.textAlign = "left";
  void top;
}

function draw() {
  ctx.save();
  if (shake > 0) ctx.translate((Math.random() - 0.5) * shake, (Math.random() - 0.5) * shake);
  drawBackground();
  for (const obstacle of obstacles) drawObstacle(obstacle);
  drawTurtle();
  drawHud();
  ctx.restore();
}

function frame(time) {
  const dt = Math.min(0.033, (time - lastTime) / 1000 || 0.016);
  lastTime = time;
  update(dt);
  draw();
  requestAnimationFrame(frame);
}

let touchY = 0;
let touchUsed = false;

canvas.addEventListener("pointerdown", (event) => {
  event.preventDefault();
  touchY = event.clientY;
  touchUsed = false;
  if (event.pointerType === "mouse") jump();
});

canvas.addEventListener("pointermove", (event) => {
  if (event.pointerType === "mouse") return;
  if (event.clientY - touchY > 28) {
    touchUsed = true;
    setShell(true);
  }
});

canvas.addEventListener("pointerup", (event) => {
  if (event.pointerType === "mouse") return;
  if (!touchUsed) jump();
  setShell(false);
});

canvas.addEventListener("pointercancel", () => setShell(false));

window.addEventListener("keydown", (event) => {
  if (event.code === "Space" || event.code === "ArrowUp") {
    event.preventDefault();
    jump();
  }
  if (event.code === "ArrowDown") {
    event.preventDefault();
    setShell(true);
  }
});

window.addEventListener("keyup", (event) => {
  if (event.code === "ArrowDown") setShell(false);
});

window.addEventListener("resize", resize);
window.addEventListener("orientationchange", resize);

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("./sw.js").catch(() => {});
}

resize();
hint.textContent = "Тап — прыжок, вниз — панцирь";
hint.classList.add("show");
requestAnimationFrame(frame);
