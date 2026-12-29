import * as THREE from "three";

const KEY = 3.6;
const GAP = 0.38;
const UNIT = KEY + GAP;
const KEY_H = 1.55;
const ROWS = [
  ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
  ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
  ["Z", "X", "C", "V", "B", "N", "M"],
];
const THEMES = {
  choco: { base: 0x5c341c, top: 0x8a522e, text: "#301a0e" },
  candy: { base: 0xe8709e, top: 0xffb0ce, text: "#5c2440" },
  cream: { base: 0xd6c4b0, top: 0xfff6ec, text: "#2a201c" },
};
const STAGES = [
  { name: "Stage 1", wins: 1, rows: 14, width: 8, gapEvery: 0, theme: "choco", recommend: 0 },
  { name: "Stage 2", wins: 3, rows: 16, width: 8, gapEvery: 7, theme: "candy", recommend: 40 },
  { name: "Stage 3", wins: 10, rows: 16, width: 7, gapEvery: 5, theme: "choco", moving: true, recommend: 90 },
  { name: "Stage 4", wins: 20, rows: 15, width: 6, gapEvery: 4, theme: "candy", recommend: 150 },
  { name: "Stage 5", wins: 50, rows: 18, width: 7, gapEvery: 4, theme: "cream", recommend: 220 },
];

const canvas = document.getElementById("view");
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.outputColorSpace = THREE.SRGBColorSpace;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0xffc4d6);
scene.fog = new THREE.Fog(0xffc4d6, 90, 240);

const camera = new THREE.PerspectiveCamera(58, innerWidth / innerHeight, 0.1, 600);
scene.add(new THREE.HemisphereLight(0xfff1e4, 0x8a4a32, 1.15));
const sun = new THREE.DirectionalLight(0xfff6ea, 1.45);
sun.position.set(30, 50, 12);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -70;
sun.shadow.camera.right = 70;
sun.shadow.camera.top = 70;
sun.shadow.camera.bottom = -70;
scene.add(sun);

const keys = [];
const pads = [];
const treadmills = [];
const stageStarts = [0];
let worldEndZ = 40;

function labelAt(row, col) {
  const line = ROWS[row % ROWS.length];
  return line[col % line.length];
}

function labelTexture(text, color) {
  const c = document.createElement("canvas");
  c.width = 256;
  c.height = 256;
  const ctx = c.getContext("2d");
  ctx.fillStyle = color;
  ctx.font = "900 118px Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, 128, 138);
  const tex = new THREE.CanvasTexture(c);
  tex.colorSpace = THREE.SRGBColorSpace;
  return tex;
}

function makeKey(x, y, z, stage, themeName, label) {
  const theme = THEMES[themeName];
  const group = new THREE.Group();
  group.position.set(x, y, z);

  const base = new THREE.Mesh(
    new THREE.BoxGeometry(KEY + 0.28, KEY_H, KEY + 0.28),
    new THREE.MeshStandardMaterial({ color: theme.base, roughness: 0.48 })
  );
  base.castShadow = true;
  base.receiveShadow = true;
  group.add(base);

  const cap = new THREE.Mesh(
    new THREE.BoxGeometry(KEY - 0.35, 0.28, KEY - 0.35),
    new THREE.MeshStandardMaterial({ color: theme.top, roughness: 0.38 })
  );
  cap.position.y = KEY_H / 2 + 0.08;
  cap.castShadow = true;
  group.add(cap);

  const decal = new THREE.Mesh(
    new THREE.PlaneGeometry(2.15, 2.15),
    new THREE.MeshBasicMaterial({ map: labelTexture(label, theme.text), transparent: true })
  );
  decal.rotation.x = -Math.PI / 2;
  decal.rotation.z = Math.PI;
  decal.position.y = KEY_H / 2 + 0.24;
  group.add(decal);
  scene.add(group);

  const key = { group, stage, restY: y, top: y + KEY_H / 2 + 0.22 };
  keys.push(key);
  return key;
}

function makeSign(text, x, y, z) {
  const c = document.createElement("canvas");
  c.width = 640;
  c.height = 140;
  const ctx = c.getContext("2d");
  ctx.fillStyle = "#3e2016";
  ctx.fillRect(0, 0, 640, 140);
  ctx.strokeStyle = "#ffc448";
  ctx.lineWidth = 10;
  ctx.strokeRect(6, 6, 628, 128);
  ctx.fillStyle = "#ffe7b0";
  ctx.font = "800 40px Segoe UI, sans-serif";
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
  ctx.fillText(text, 320, 74);
  const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: new THREE.CanvasTexture(c), transparent: true }));
  sprite.scale.set(11, 2.4, 1);
  sprite.position.set(x, y, z);
  scene.add(sprite);
}

function candyCane(x, z) {
  const pole = new THREE.Mesh(
    new THREE.CylinderGeometry(0.35, 0.35, 10, 10),
    new THREE.MeshStandardMaterial({ color: 0xfff8f8 })
  );
  pole.position.set(x, 4, z);
  scene.add(pole);
  for (let i = 0; i < 5; i++) {
    const stripe = new THREE.Mesh(
      new THREE.CylinderGeometry(0.4, 0.4, 0.7, 10),
      new THREE.MeshStandardMaterial({ color: 0xdc3040 })
    );
    stripe.position.set(x, 0.6 + i * 1.8, z);
    scene.add(stripe);
  }
}

function lollipop(x, z, color) {
  const stick = new THREE.Mesh(
    new THREE.CylinderGeometry(0.16, 0.16, 8, 8),
    new THREE.MeshStandardMaterial({ color: 0xfff4e6 })
  );
  stick.position.set(x, 3, z);
  scene.add(stick);
  const candy = new THREE.Mesh(
    new THREE.SphereGeometry(1.6, 18, 18),
    new THREE.MeshStandardMaterial({ color, roughness: 0.35 })
  );
  candy.position.set(x, 8.2, z);
  scene.add(candy);
}

function addTreadmill(x, z, title, color = 0x4e2a18, mult = 1, pass = null) {
  const pad = new THREE.Mesh(
    new THREE.BoxGeometry(7, 1.1, 12),
    new THREE.MeshStandardMaterial({ color, roughness: 0.55 })
  );
  pad.position.set(x, 0.4, z);
  pad.receiveShadow = true;
  scene.add(pad);
  const belt = new THREE.Mesh(
    new THREE.BoxGeometry(5.6, 0.18, 10.2),
    new THREE.MeshStandardMaterial({ color: 0x301a10 })
  );
  belt.position.set(x, 1.02, z);
  scene.add(belt);
  makeSign(title, x, 5.4, z);
  treadmills.push({ x, z, mult, pass });
}

function buildWorld() {
  const river = new THREE.Mesh(
    new THREE.PlaneGeometry(90, 520),
    new THREE.MeshStandardMaterial({ color: 0x4a2616, roughness: 0.18, metalness: 0.25 })
  );
  river.rotation.x = -Math.PI / 2;
  river.position.set(0, -2.2, 180);
  scene.add(river);

  const lobbyRows = 7;
  const lobbyCols = 10;
  const originX = -(lobbyCols - 1) * UNIT / 2;
  const originZ = -(lobbyRows - 1) * UNIT / 2;
  for (let row = 0; row < lobbyRows; row++) {
    for (let col = 0; col < lobbyCols; col++) {
      makeKey(originX + col * UNIT, KEY_H / 2, originZ + row * UNIT, 0, col < lobbyCols / 2 ? "choco" : "candy", labelAt(row, col));
    }
  }

  const hub = new THREE.Mesh(
    new THREE.BoxGeometry(lobbyCols * UNIT + 18, 1.4, lobbyRows * UNIT + 16),
    new THREE.MeshStandardMaterial({ color: 0xffa8c4, roughness: 0.6 })
  );
  hub.position.set(0, -0.9, -2);
  hub.receiveShadow = true;
  scene.add(hub);

  const wallMat = new THREE.MeshStandardMaterial({ color: 0xff96bc, roughness: 0.55 });
  const back = new THREE.Mesh(new THREE.BoxGeometry(70, 16, 2), wallMat);
  back.position.set(0, 8, -lobbyRows * UNIT / 2 - 10);
  scene.add(back);
  for (const x of [-36, 36]) {
    const side = new THREE.Mesh(new THREE.BoxGeometry(2, 16, 48), wallMat);
    side.position.set(x, 8, -2);
    scene.add(side);
  }

  const sprinkleColors = [0xff5a6e, 0x5ac878, 0x5096ff, 0xffd246, 0xb464ff];
  for (let i = 0; i < 28; i++) {
    const sprinkle = new THREE.Mesh(
      new THREE.BoxGeometry(0.7, 0.28, 1.4),
      new THREE.MeshStandardMaterial({ color: sprinkleColors[i % sprinkleColors.length] })
    );
    sprinkle.position.set(-28 + (i * 7) % 56, 4 + (i % 5) * 2.2, -lobbyRows * UNIT / 2 - 8.8);
    sprinkle.rotation.z = ((i * 37) % 180) * Math.PI / 180;
    scene.add(sprinkle);
  }

  candyCane(-22, -16);
  candyCane(22, -16);
  lollipop(-26, 8, 0xff78aa);
  lollipop(26, 8, 0x78d2ff);
  addTreadmill(-24, 2, "Chocolate Treadmill");
  addTreadmill(24, 2, "Candy Treadmill");
  addTreadmill(-24, 16, "Diamond x9", 0x78d2ff, 9, "diamond");
  addTreadmill(24, 16, "Admin x100", 0xffd648, 100, "admin");

  const donate = new THREE.Mesh(
    new THREE.BoxGeometry(8, 1.2, 8),
    new THREE.MeshStandardMaterial({ color: 0xffc448, emissive: 0xaa7700, emissiveIntensity: 0.35 })
  );
  donate.position.set(0, 0.7, -16);
  scene.add(donate);
  makeSign("DONATE  ·  SHOP", 0, 5.2, -16);

  let cursorZ = (lobbyRows * UNIT) / 2 + 12;
  STAGES.forEach((stage, index) => {
    const stageNo = index + 1;
    const startZ = cursorZ;
    stageStarts[stageNo] = startZ;
    const pathOrigin = -(stage.width - 1) * UNIT / 2;
    makeSign(`${stage.name}   Speed ${stage.recommend}   +${stage.wins}`, 0, 7, startZ - 2.4);

    for (let row = 0; row < stage.rows; row++) {
      const gap = stage.gapEvery > 0 && row > 1 && row < stage.rows - 1 && row % stage.gapEvery === 0;
      if (gap) continue;
      for (let col = 0; col < stage.width; col++) {
        const y = KEY_H / 2 + (stage.moving && row % 4 === 2 ? 1.6 : 0);
        makeKey(pathOrigin + col * UNIT, y, startZ + row * UNIT, stageNo, stage.theme, labelAt(row, col));
      }
    }

    const wallColor = stage.theme === "candy" ? 0xff96bc : 0x704026;
    const midZ = startZ + stage.rows * UNIT / 2;
    for (const x of [-(stage.width * UNIT) / 2 - 6, (stage.width * UNIT) / 2 + 6]) {
      const wall = new THREE.Mesh(
        new THREE.BoxGeometry(2, 12, stage.rows * UNIT + 4),
        new THREE.MeshStandardMaterial({ color: wallColor, roughness: 0.6 })
      );
      wall.position.set(x, 4, midZ);
      scene.add(wall);
    }

    const endZ = startZ + stage.rows * UNIT + 5;
    const safe = new THREE.Mesh(
      new THREE.BoxGeometry(stage.width * UNIT + 8, 1.5, 14),
      new THREE.MeshStandardMaterial({ color: 0xffecd6, roughness: 0.5 })
    );
    safe.position.set(0, 0.75, endZ);
    scene.add(safe);

    const win = new THREE.Mesh(
      new THREE.CylinderGeometry(3.6, 3.6, 1.1, 28),
      new THREE.MeshStandardMaterial({ color: 0xffd630, emissive: 0xaa8800, emissiveIntensity: 0.4 })
    );
    win.position.set(0, 1.7, endZ);
    scene.add(win);
    makeSign(`+${stage.wins} Wins`, 0, 6.4, endZ);
    addTreadmill(-(stage.width * UNIT) / 2 - 12, endZ, "Safe Zone");
    pads.push({ stage: stageNo, wins: stage.wins, x: 0, z: endZ, claimed: false });
    cursorZ = endZ + 12;
  });

  worldEndZ = cursorZ;
}

function makeAvatar() {
  const group = new THREE.Group();
  const skin = new THREE.MeshStandardMaterial({ color: 0xf5cd30, roughness: 0.45 });
  const shirt = new THREE.MeshStandardMaterial({ color: 0x1c1c1c, roughness: 0.5 });
  const pants = new THREE.MeshStandardMaterial({ color: 0x2f6b3a, roughness: 0.55 });
  const torso = new THREE.Mesh(new THREE.BoxGeometry(2, 2, 1), shirt);
  torso.position.y = 3;
  torso.castShadow = true;
  group.add(torso);
  const head = new THREE.Mesh(new THREE.BoxGeometry(1.2, 1.2, 1.2), skin);
  head.position.y = 4.6;
  head.castShadow = true;
  group.add(head);
  for (const side of [-1, 1]) {
    const arm = new THREE.Mesh(new THREE.BoxGeometry(0.7, 2, 0.7), skin);
    arm.position.set(side * 1.35, 3, 0);
    group.add(arm);
    const leg = new THREE.Mesh(new THREE.BoxGeometry(0.8, 2, 0.8), pants);
    leg.position.set(side * 0.5, 1, 0);
    group.add(leg);
  }
  scene.add(group);
  return group;
}

buildWorld();
const avatar = makeAvatar();

const state = {
  playing: false,
  speed: 0,
  wins: 0,
  stage: 0,
  attempt: 0,
  mult: 1,
  step: 1,
  lastKey: null,
  treadAcc: 0,
  yaw: Math.PI,
  pitch: 0.36,
  vel: new THREE.Vector3(),
  onGround: false,
  shot: null,
  passSpeed: 1,
  passWins: 1,
  passes: {},
  donated: 0,
  codeUsed: false,
  soundOn: true,
  shopLatch: false,
  treadWarn: 0,
};

const keysDown = new Set();
const touchMove = { x: 0, y: 0 };

function levelOf(speed) {
  return 1 + Math.floor(speed / 40);
}

function walkSpeed() {
  return Math.min(90, 16 + state.speed * 0.045);
}

function formatNum(n) {
  const abs = Math.abs(n);
  if (abs >= 1e9) return `${(n / 1e9).toFixed(2)}B`;
  if (abs >= 1e6) return `${(n / 1e6).toFixed(2)}M`;
  if (abs >= 1e3) return `${(n / 1e3).toFixed(2)}K`;
  return String(Math.floor(n));
}

function hud() {
  const level = levelOf(state.speed);
  document.getElementById("wins").textContent = `🏆  ${formatNum(state.wins)}`;
  document.getElementById("level").textContent = `Уровень ${level}`;
  document.getElementById("levelprog").textContent = `${formatNum(state.speed)} / ${formatNum(level * 40)}`;
  document.getElementById("levelfill").style.width = `${Math.max(6, (state.speed % 40) / 40 * 100)}%`;
  document.getElementById("recommend").textContent = `Рекомендуется уровень ${Math.max(1, state.stage + 1)}`;
  document.getElementById("rebirth").lastChild.textContent = level >= 15 ? "Rebirth!" : "Rebirth";
  if (state.passes.speed2) document.getElementById("boost").textContent = "2x Speed ✓";
}

function popup(text) {
  const el = document.getElementById("popup");
  el.textContent = text;
  el.classList.add("show");
  clearTimeout(popup.timer);
  popup.timer = setTimeout(() => el.classList.remove("show"), 450);
}

function addSpeed(amount = 1) {
  const gained = Math.max(1, Math.floor(amount * state.mult * state.step * state.passSpeed));
  state.speed += gained;
  popup(`+${gained}`);
  hud();
}

function resetAvatar(stage = state.attempt) {
  // Even rows leave a gap on x = 0, so land on the nearest key.
  const standX = UNIT / 2;
  if (stage <= 0) avatar.position.set(standX, KEY_H + 0.3, -4);
  else avatar.position.set(standX, KEY_H + 0.3, stageStarts[stage] || 0);
  state.vel.set(0, 0, 0);
}

function keyAt(x, z) {
  for (const key of keys) {
    if (Math.abs(x - key.group.position.x) <= (KEY + 0.28) / 2 && Math.abs(z - key.group.position.z) <= (KEY + 0.28) / 2) {
      return key;
    }
  }
  return null;
}

function treadmillAt(x, z) {
  return treadmills.find((t) => Math.abs(x - t.x) < 3.5 && Math.abs(z - t.z) < 6) || null;
}

function groundAt(x, z) {
  if (treadmillAt(x, z)) return 1.15;
  if (Math.abs(x) < 4 && Math.abs(z + 16) < 4) return 1.3;
  for (const pad of pads) {
    if (Math.hypot(x - pad.x, z - pad.z) < 7) return 1.5;
  }
  const key = keyAt(x, z);
  return key ? key.top : null;
}

function start() {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  resetAvatar(0);
  hud();
  syncTouch();
}

resetAvatar(0);
hud();

addEventListener("keydown", (e) => {
  keysDown.add(e.code);
  if (e.code === "Space") e.preventDefault();
});
addEventListener("keyup", (e) => keysDown.delete(e.code));

let dragging = false;
let lastX = 0;
let lastY = 0;
canvas.addEventListener("pointerdown", (e) => {
  dragging = true;
  lastX = e.clientX;
  lastY = e.clientY;
});
addEventListener("pointerup", () => { dragging = false; });
addEventListener("pointermove", (e) => {
  if (!dragging) return;
  state.yaw -= (e.clientX - lastX) * 0.005;
  state.pitch = Math.min(1.15, Math.max(0.12, state.pitch + (e.clientY - lastY) * 0.004));
  lastX = e.clientX;
  lastY = e.clientY;
});

const stick = document.getElementById("stick");
const knob = document.getElementById("knob");
function setStick(clientX, clientY) {
  const rect = stick.getBoundingClientRect();
  const radius = Math.max(28, rect.width * 0.32);
  const knobSize = knob.offsetWidth || 48;
  let dx = clientX - (rect.left + rect.width / 2);
  let dy = clientY - (rect.top + rect.height / 2);
  const len = Math.hypot(dx, dy) || 1;
  if (len > radius) {
    dx = (dx / len) * radius;
    dy = (dy / len) * radius;
  }
  knob.style.left = `${rect.width / 2 - knobSize / 2 + dx}px`;
  knob.style.top = `${rect.height / 2 - knobSize / 2 + dy}px`;
  touchMove.x = dx / radius;
  touchMove.y = dy / radius;
}
stick.addEventListener("pointerdown", (e) => {
  stick.setPointerCapture(e.pointerId);
  setStick(e.clientX, e.clientY);
});
stick.addEventListener("pointermove", (e) => {
  if (stick.hasPointerCapture(e.pointerId)) setStick(e.clientX, e.clientY);
});
stick.addEventListener("pointerup", () => {
  touchMove.x = 0;
  touchMove.y = 0;
  knob.style.left = "";
  knob.style.top = "";
});
document.getElementById("jump").addEventListener("pointerdown", () => keysDown.add("Space"));
document.getElementById("jump").addEventListener("pointerup", () => keysDown.delete("Space"));

const shotView = new URLSearchParams(location.search).get("view");
function syncTouch() {
  const mobileShot = shotView === "phone" || shotView === "tablet" || shotView === "phone-shop";
  const narrow = innerWidth < 900 || innerHeight < 520;
  const touchUi = mobileShot || narrow || matchMedia("(pointer: coarse)").matches;
  const menuOpen = !document.getElementById("overlay").classList.contains("hidden");
  document.getElementById("touch").classList.toggle("hidden", !touchUi || menuOpen);
}
syncTouch();
addEventListener("resize", syncTouch);

document.getElementById("start").addEventListener("click", start);
document.getElementById("shopbtn").addEventListener("click", () => {
  document.getElementById("shop").classList.toggle("hidden");
});
document.getElementById("shopclose").addEventListener("click", () => {
  document.getElementById("shop").classList.add("hidden");
});
document.querySelectorAll(".buy").forEach((btn) => {
  btn.addEventListener("click", () => {
    const kind = btn.dataset.kind;
    if (kind === "donate") {
      state.donated += Number(btn.dataset.robux);
      popup("Спасибо за донат!");
    } else if (kind === "speed") {
      state.speed += Number(btn.dataset.amount);
      popup(`+${btn.dataset.amount}`);
    } else if (kind === "wins") {
      state.wins += Number(btn.dataset.amount);
      popup(`+${btn.dataset.amount} Wins`);
    } else if (kind === "pass") {
      const pass = btn.dataset.pass;
      state.passes[pass] = true;
      state.passSpeed = 1;
      state.passWins = 1;
      if (state.passes.speed2) state.passSpeed *= 2;
      if (state.passes.vip) {
        state.passSpeed *= 1.5;
        state.passWins *= 1.5;
      }
      if (state.passes.wins2) state.passWins *= 2;
      popup(btn.childNodes[0].textContent.trim());
    }
    hud();
  });
});
document.getElementById("trail").addEventListener("click", () => {
  if (state.wins >= 5 && state.mult < 1.5) {
    state.wins -= 5;
    state.mult = 1.5;
    hud();
  }
});
document.getElementById("step").addEventListener("click", () => {
  if (state.wins >= 8 && state.step < 2) {
    state.wins -= 8;
    state.step = 2;
    hud();
  }
});
document.getElementById("tp").addEventListener("click", () => {
  const next = Math.min(STAGES.length, state.stage + 1);
  const cost = next * 2;
  if (state.wins < cost) {
    popup(`Нужно ${cost} Wins`);
    return;
  }
  state.wins -= cost;
  state.attempt = next;
  resetAvatar(next);
  hud();
});
function buyPack(amount, cost) {
  if (state.wins < cost) {
    popup(`Нужно ${cost} Wins`);
    return;
  }
  state.wins -= cost;
  state.speed += amount;
  popup(`+${amount}`);
  hud();
}
document.getElementById("pack150").addEventListener("click", () => buyPack(150, 2));
document.getElementById("pack1k").addEventListener("click", () => buyPack(1000, 8));
document.getElementById("pack10k").addEventListener("click", () => buyPack(10000, 25));
document.getElementById("plus").addEventListener("click", () => {
  state.speed += 10000;
  popup("+10000");
  hud();
});
document.getElementById("boost").addEventListener("click", () => {
  state.passes.speed2 = true;
  state.passSpeed = Math.max(state.passSpeed, 2);
  popup("2x Speed");
  hud();
});
document.getElementById("custom").addEventListener("click", () => {
  state.speed += 1000;
  popup("+1000");
  hud();
});
document.getElementById("skip").addEventListener("click", () => document.getElementById("tp").click());
document.getElementById("free").addEventListener("click", () => {
  document.getElementById("codes").classList.remove("hidden");
});
document.getElementById("codesclose").addEventListener("click", () => {
  document.getElementById("codes").classList.add("hidden");
});
document.getElementById("codeok").addEventListener("click", () => {
  const code = document.getElementById("codeinput").value.trim().toUpperCase();
  const status = document.getElementById("codestatus");
  if (state.codeUsed) status.textContent = "Награда уже получена.";
  else if (code !== "CANDYRUN") status.textContent = "Неверный код";
  else {
    state.codeUsed = true;
    state.speed += 500;
    status.textContent = "Запрос отправлен. +500 Speed";
    popup("+500");
    hud();
  }
});
document.getElementById("sound").addEventListener("click", () => {
  state.soundOn = !state.soundOn;
  document.getElementById("sound").querySelector("span").textContent = state.soundOn ? "🔊" : "🔇";
});
document.getElementById("inv").addEventListener("click", () => {
  document.getElementById("inventory").classList.toggle("hidden");
});
document.getElementById("adminbtn").addEventListener("click", () => {
  document.getElementById("admin").classList.toggle("hidden");
});
document.getElementById("adminclose").addEventListener("click", () => {
  document.getElementById("admin").classList.add("hidden");
});
document.querySelectorAll("[data-admin]").forEach((btn) => {
  btn.addEventListener("click", () => {
    const action = btn.dataset.admin;
    const amount = Math.max(1, Math.floor(Number(document.getElementById("adminamount").value) || 0));
    if (action === "speed") {
      state.speed += amount;
      popup(`+${amount}`);
    } else if (action === "wins") {
      state.wins += amount;
      popup(`+${amount} Wins`);
    } else if (action === "stage") {
      state.attempt = Math.min(STAGES.length, amount);
      resetAvatar(state.attempt);
      popup(`Этап ${state.attempt}`);
    } else if (action === "passes") {
      state.passes = { speed2: true, wins2: true, diamond: true, vip: true, admin: true };
      state.passSpeed = 2 * 1.5;
      state.passWins = 2 * 1.5;
      popup("Все геймпассы");
    } else if (action === "reset") {
      state.speed = 0;
      state.wins = 0;
      state.stage = 0;
      state.attempt = 0;
      resetAvatar(0);
      popup("Сброс");
    } else if (action === "announce") {
      popup(document.getElementById("admintarget").value || "Объявление");
    }
    hud();
  });
});
document.getElementById("rebirth").addEventListener("click", () => {
  if (levelOf(state.speed) < 15) return;
  state.mult += 0.5;
  state.speed = 0;
  state.stage = 0;
  state.attempt = 0;
  pads.forEach((p) => { p.claimed = false; });
  resetAvatar(0);
  popup("Rebirth");
  hud();
});

const clock = new THREE.Clock();

function tick() {
  const dt = Math.min(0.033, clock.getDelta());

  if (state.playing) {
    let ix = 0;
    let iz = 0;
    if (keysDown.has("KeyA") || keysDown.has("ArrowLeft")) ix -= 1;
    if (keysDown.has("KeyD") || keysDown.has("ArrowRight")) ix += 1;
    if (keysDown.has("KeyW") || keysDown.has("ArrowUp")) iz -= 1;
    if (keysDown.has("KeyS") || keysDown.has("ArrowDown")) iz += 1;
    ix += touchMove.x;
    iz += touchMove.y;

    const pace = walkSpeed() * 0.55;
    if (Math.hypot(ix, iz) > 0.08) {
      const len = Math.hypot(ix, iz);
      ix /= len;
      iz /= len;
      const sin = Math.sin(state.yaw);
      const cos = Math.cos(state.yaw);
      const wx = ix * cos + iz * sin;
      const wz = -ix * sin + iz * cos;
      state.vel.x = wx * pace;
      state.vel.z = wz * pace;
      avatar.rotation.y = Math.atan2(wx, wz);
    } else {
      state.vel.x *= 0.78;
      state.vel.z *= 0.78;
    }

    if (keysDown.has("Space") && state.onGround) {
      state.vel.y = 15;
      state.onGround = false;
    }

    state.vel.y -= 42 * dt;
    avatar.position.x += state.vel.x * dt;
    avatar.position.z += state.vel.z * dt;
    avatar.position.y += state.vel.y * dt;

    const ground = groundAt(avatar.position.x, avatar.position.z);
    if (ground != null && avatar.position.y <= ground && state.vel.y <= 0) {
      avatar.position.y = ground;
      state.vel.y = 0;
      state.onGround = true;
    } else {
      state.onGround = false;
    }

    if (avatar.position.y < -6) resetAvatar(state.attempt);

    const tread = state.onGround ? treadmillAt(avatar.position.x, avatar.position.z) : null;
    if (tread) {
      if (tread.pass && !state.passes[tread.pass]) {
        if (performance.now() - state.treadWarn > 1600) {
          state.treadWarn = performance.now();
          popup("Нужен геймпасс");
          document.getElementById("shop").classList.remove("hidden");
        }
      } else {
        state.treadAcc += dt;
        if (state.treadAcc >= 0.22) {
          state.treadAcc = 0;
          addSpeed(tread.mult);
        }
      }
    }

    const onDonate = state.onGround && Math.abs(avatar.position.x) < 4 && Math.abs(avatar.position.z + 16) < 4;
    if (onDonate && !state.shopLatch) {
      state.shopLatch = true;
      document.getElementById("shop").classList.remove("hidden");
    } else if (!onDonate) {
      state.shopLatch = false;
    }

    const standing = state.onGround ? keyAt(avatar.position.x, avatar.position.z) : null;
    for (const key of keys) {
      const want = standing === key ? key.restY - 0.28 : key.restY;
      key.group.position.y += (want - key.group.position.y) * Math.min(1, dt * 16);
    }

    if (standing && standing !== state.lastKey) {
      state.lastKey = standing;
      if (standing.stage > state.stage + 1) resetAvatar(state.attempt);
      else {
        state.attempt = standing.stage;
        addSpeed();
      }
    }

    for (const pad of pads) {
      if (!pad.claimed && pad.stage === state.stage + 1 && Math.hypot(avatar.position.x - pad.x, avatar.position.z - pad.z) < 3.6) {
        pad.claimed = true;
        state.stage = pad.stage;
        const reward = Math.floor(pad.wins * state.passWins);
        state.wins += reward;
        popup(`+${reward} Wins`);
        hud();
        state.attempt = 0;
        resetAvatar(0);
      }
    }
  }

  if (state.shot === "overview") {
    camera.position.set(22, 26, -8);
    camera.lookAt(0, 1, 28);
  } else if (state.shot === "stage") {
    camera.position.set(10, 11, 40);
    camera.lookAt(0, 1.5, 56);
  } else if (state.shot === "hub") {
    camera.position.set(8, 9, -22);
    camera.lookAt(0, 1.4, -4);
  } else {
    const dist = 15;
    camera.position.lerp(new THREE.Vector3(
      avatar.position.x + Math.sin(state.yaw) * Math.cos(state.pitch) * dist,
      avatar.position.y + 3.6 + Math.sin(state.pitch) * dist,
      avatar.position.z + Math.cos(state.yaw) * Math.cos(state.pitch) * dist
    ), 1 - Math.pow(0.001, dt));
    camera.lookAt(avatar.position.x, avatar.position.y + 2.1, avatar.position.z);
  }

  renderer.render(scene, camera);
  requestAnimationFrame(tick);
}

addEventListener("resize", () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});

if (shotView === "admin") {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  document.getElementById("admin").classList.remove("hidden");
  state.speed = 1200;
  state.wins = 20;
  hud();
}

if (shotView === "codes") {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  document.getElementById("codes").classList.remove("hidden");
  state.speed = 270910;
  state.wins = 149;
  hud();
}

if (shotView === "phone" || shotView === "tablet" || shotView === "phone-shop") {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  state.speed = 48;
  state.wins = 6;
  if (shotView === "phone-shop") document.getElementById("shop").classList.remove("hidden");
  hud();
  syncTouch();
}

if (shotView === "shop") {
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  document.getElementById("shop").classList.remove("hidden");
  state.speed = 120;
  state.wins = 8;
  hud();
}

if (shotView === "overview" || shotView === "stage" || shotView === "hub") {
  state.shot = shotView;
  state.playing = true;
  document.getElementById("overlay").classList.add("hidden");
  if (shotView === "stage") {
    avatar.position.set(UNIT / 2, KEY_H + 0.3, 48);
    state.speed = 36;
    state.attempt = 1;
  } else {
    state.speed = 14;
  }
  hud();
}

requestAnimationFrame(tick);
