const fs = require("fs");
const path = require("path");

const root = path.resolve(__dirname, "..");
const assetRoot = path.join(root, "assets");

const dirs = [
  "Characters",
  "Environments",
  "Clues",
  "UI",
  "Animations",
  "SFX",
  "Music",
  "Licenses"
];

for (const dir of dirs) {
  fs.mkdirSync(path.join(assetRoot, dir), { recursive: true });
}

function write(rel, content, binary = false) {
  const file = path.join(root, rel);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, content, binary ? undefined : "utf8");
}

function svg(width, height, body, defs = "") {
  return `<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
<defs>
${defs}
</defs>
${body}
</svg>
`;
}

function commonDefs(id, a = "#17d8ff", b = "#ff2f7d", c = "#7f5cff") {
  return `
<linearGradient id="${id}Bg" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#060913"/>
  <stop offset="0.48" stop-color="#10162a"/>
  <stop offset="1" stop-color="#05040a"/>
</linearGradient>
<linearGradient id="${id}Neon" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="${a}"/>
  <stop offset="0.52" stop-color="${c}"/>
  <stop offset="1" stop-color="${b}"/>
</linearGradient>
<radialGradient id="${id}Glow" cx="50%" cy="45%" r="60%">
  <stop offset="0" stop-color="${a}" stop-opacity="0.95"/>
  <stop offset="1" stop-color="${a}" stop-opacity="0"/>
</radialGradient>`;
}

function labelSafe(text) {
  return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function portrait(file, name, role, emotion, colors) {
  const mouth = {
    neutral: "M88 158 Q128 172 168 158",
    nervous: "M92 160 Q128 153 164 160",
    angry: "M92 166 Q128 148 164 166",
    broken: "M94 168 Q128 188 162 168"
  }[emotion];
  const browLeft = emotion === "angry" ? "M74 100 L112 91" : emotion === "broken" ? "M74 91 L112 105" : "M74 96 L112 98";
  const browRight = emotion === "angry" ? "M144 91 L182 100" : emotion === "broken" ? "M144 105 L182 91" : "M144 98 L182 96";
  const tear = emotion === "broken" ? `<path d="M176 126 C188 146 188 158 176 166 C164 158 164 146 176 126Z" fill="#34e7ff" opacity="0.72"/>` : "";
  const sweat = emotion === "nervous" ? `<path d="M188 86 C198 102 198 112 188 120 C178 112 178 102 188 86Z" fill="#34e7ff" opacity="0.74"/>` : "";
  const crack = emotion === "broken" ? `<path d="M62 62 L72 80 L66 96 L82 114" stroke="#ff2f7d" stroke-width="5" fill="none" opacity="0.75"/>` : "";
  const body = `
<rect width="256" height="320" rx="28" fill="url(#pBg)"/>
<circle cx="128" cy="114" r="104" fill="url(#pGlow)" opacity="0.28"/>
<path d="M52 288 C62 222 88 190 128 190 C168 190 194 222 204 288Z" fill="${colors.suit}"/>
<path d="M88 194 L128 260 L168 194" fill="${colors.accent}" opacity="0.65"/>
<ellipse cx="128" cy="122" rx="70" ry="82" fill="${colors.skin}"/>
<path d="M58 114 C62 54 95 28 136 28 C176 28 201 61 197 118 C176 90 157 80 128 78 C98 78 78 88 58 114Z" fill="${colors.hair}"/>
<path d="${browLeft}" stroke="#08101c" stroke-width="7" stroke-linecap="round"/>
<path d="${browRight}" stroke="#08101c" stroke-width="7" stroke-linecap="round"/>
<ellipse cx="96" cy="124" rx="8" ry="10" fill="#08101c"/>
<ellipse cx="160" cy="124" rx="8" ry="10" fill="#08101c"/>
<path d="M128 127 L118 148 L137 148" stroke="#401a2c" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
<path d="${mouth}" stroke="${emotion === "angry" ? "#2b0611" : "#501a30"}" stroke-width="5" fill="none" stroke-linecap="round"/>
${sweat}
${tear}
${crack}
<rect x="18" y="236" width="220" height="62" rx="18" fill="#070a13" opacity="0.78"/>
<text x="128" y="263" text-anchor="middle" fill="#edf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">${labelSafe(name)}</text>
<text x="128" y="286" text-anchor="middle" fill="${colors.accent}" font-size="13" font-family="Arial, sans-serif" letter-spacing="1">${labelSafe(role.toUpperCase())}</text>
<rect x="4" y="4" width="248" height="312" rx="28" fill="none" stroke="${colors.accent}" stroke-width="3" opacity="0.75"/>`;
  write(`assets/Characters/${file}_${emotion}.svg`, svg(256, 320, body, commonDefs("p", colors.accent, "#ff2f7d", colors.suit)));
}

function specialPortrait(file, name, role, colors) {
  const body = `
<rect width="256" height="320" rx="28" fill="url(#pBg)"/>
<circle cx="128" cy="115" r="104" fill="url(#pGlow)" opacity="0.35"/>
<path d="M52 286 C58 216 92 184 128 184 C164 184 198 216 204 286Z" fill="${colors.suit}"/>
<ellipse cx="128" cy="116" rx="66" ry="80" fill="${colors.skin}"/>
<path d="M58 120 C58 58 94 30 132 30 C172 30 199 64 198 124 C176 96 157 84 128 82 C98 84 78 96 58 120Z" fill="${colors.hair}"/>
<circle cx="99" cy="124" r="8" fill="#06101c"/>
<circle cx="157" cy="124" r="8" fill="#06101c"/>
<path d="M96 160 Q128 178 160 160" stroke="#47152b" stroke-width="5" fill="none" stroke-linecap="round"/>
<path d="M48 86 L24 68 L44 140" fill="${colors.accent}" opacity="0.32"/>
<path d="M208 86 L232 68 L212 140" fill="${colors.accent}" opacity="0.32"/>
<rect x="18" y="236" width="220" height="62" rx="18" fill="#070a13" opacity="0.78"/>
<text x="128" y="263" text-anchor="middle" fill="#edf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">${labelSafe(name)}</text>
<text x="128" y="286" text-anchor="middle" fill="${colors.accent}" font-size="13" font-family="Arial, sans-serif" letter-spacing="1">${labelSafe(role.toUpperCase())}</text>
<rect x="4" y="4" width="248" height="312" rx="28" fill="none" stroke="${colors.accent}" stroke-width="3" opacity="0.75"/>`;
  write(`assets/Characters/${file}.svg`, svg(256, 320, body, commonDefs("p", colors.accent, "#ff2f7d", colors.suit)));
}

const suspects = [
  ["victor_hale", "Victor Hale", "Gallery Manager", { skin: "#d5ad86", hair: "#171018", suit: "#162035", accent: "#28d7ff" }],
  ["mira_vale", "Mira Vale", "Ex-Lover", { skin: "#c99382", hair: "#2b1028", suit: "#39162f", accent: "#ff4d9a" }],
  ["rayan_knox", "Rayan Knox", "Rival Artist", { skin: "#a87c62", hair: "#09090d", suit: "#251e35", accent: "#9a6bff" }],
  ["elias_reed", "Elias Reed", "Security Guard", { skin: "#9f735f", hair: "#2d2828", suit: "#122524", accent: "#21e7b2" }]
];
for (const [file, name, role, colors] of suspects) {
  for (const emotion of ["neutral", "nervous", "angry", "broken"]) {
    portrait(file, name, role, emotion, colors);
  }
}
specialPortrait("nova_assistant", "Nova", "Detective Assistant", { skin: "#b8d8ff", hair: "#071a2a", suit: "#071a2d", accent: "#29ecff" });
specialPortrait("adrian_sol_photo", "Adrian Sol", "Victim", { skin: "#cda17d", hair: "#1f1522", suit: "#17172a", accent: "#ffca5a" });
write("assets/Characters/detective_silhouette.svg", svg(256, 320, `
<rect width="256" height="320" rx="28" fill="url(#pBg)"/>
<circle cx="128" cy="106" r="92" fill="url(#pGlow)" opacity="0.32"/>
<path d="M48 282 C58 214 86 184 128 184 C170 184 198 214 208 282Z" fill="#05070c"/>
<path d="M56 96 C84 48 172 48 200 96 L186 112 C160 94 96 94 70 112Z" fill="#05070c"/>
<ellipse cx="128" cy="124" rx="60" ry="76" fill="#070a11"/>
<path d="M68 190 L188 190 L160 258 L96 258Z" fill="#0d1526"/>
<path d="M92 134 L164 134" stroke="#34e7ff" stroke-width="5" stroke-linecap="round" opacity="0.82"/>
<text x="128" y="286" text-anchor="middle" fill="#34e7ff" font-size="16" font-family="Arial, sans-serif" font-weight="700">DETECTIVE</text>
<rect x="4" y="4" width="248" height="312" rx="28" fill="none" stroke="#34e7ff" stroke-width="3" opacity="0.65"/>`, commonDefs("p", "#34e7ff", "#ff2f7d", "#0d1526")));

function galleryEnv() {
  return svg(960, 540, `
<rect width="960" height="540" fill="url(#eBg)"/>
<path d="M0 0 H960 V182 C742 138 218 138 0 184Z" fill="#111b31"/>
<rect x="38" y="42" width="194" height="132" rx="12" fill="#111827" stroke="#28d7ff" stroke-width="3"/>
<rect x="728" y="42" width="194" height="132" rx="12" fill="#191326" stroke="#ff2f7d" stroke-width="3"/>
<path d="M410 42 L545 42 L582 176 L374 176Z" fill="#120c1e" stroke="#8c6aff" stroke-width="4"/>
<path d="M0 540 L266 202 H694 L960 540Z" fill="#121723"/>
<path d="M128 540 L320 202 M326 540 L430 202 M632 540 L530 202 M832 540 L640 202" stroke="#2cf2ff" opacity="0.22" stroke-width="3"/>
<path d="M258 334 C292 314 350 314 380 334 C344 356 294 356 258 334Z" fill="#e7edf7" opacity="0.7"/>
<path d="M554 304 L630 238 L698 340 L622 374Z" fill="#cfd6e4" opacity="0.52"/>
<path d="M584 344 C620 372 666 370 702 344" stroke="#8b0b24" stroke-width="12" fill="none" opacity="0.8"/>
<path d="M516 260 L544 214 L572 260 Z" fill="#bbc6d8"/>
<rect x="498" y="260" width="92" height="24" rx="6" fill="#c0c8d7"/>
<g opacity="0.92"><circle cx="188" cy="332" r="20" fill="#1ee9ff"/><circle cx="212" cy="330" r="13" fill="#ff2f7d"/><path d="M178 352 L230 352" stroke="#fff" stroke-width="3"/></g>
<rect x="810" y="192" width="62" height="36" rx="8" fill="#0a0d15" stroke="#34e7ff" stroke-width="3"/>
<circle cx="854" cy="211" r="9" fill="#ff2f7d"/>
<path d="M342 70 C378 140 446 120 468 70" stroke="#34e7ff" stroke-width="7" fill="none"/>
<path d="M476 70 C498 128 572 142 616 70" stroke="#ff2f7d" stroke-width="7" fill="none"/>
<text x="480" y="510" text-anchor="middle" fill="#eaf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">MAIN GALLERY HALL</text>`, commonDefs("e"));
}

function officeEnv() {
  return svg(960, 540, `
<rect width="960" height="540" fill="url(#eBg)"/>
<rect x="0" y="0" width="960" height="220" fill="#10172a"/>
<path d="M0 540 L218 220 H742 L960 540Z" fill="#15101b"/>
<rect x="152" y="228" width="658" height="134" rx="18" fill="#1b2435" stroke="#6f8dff" stroke-width="4"/>
<rect x="228" y="178" width="214" height="96" rx="12" fill="#0a0e18" stroke="#29e7ff" stroke-width="3"/>
<rect x="254" y="198" width="162" height="44" fill="#16324a"/>
<path d="M534 174 H720 V272 H534Z" fill="#201a24" stroke="#ff2f7d" stroke-width="3"/>
<rect x="616" y="210" width="54" height="32" rx="6" fill="#09111c" stroke="#ffca5a" stroke-width="3"/>
<rect x="476" y="198" width="66" height="42" rx="6" fill="#251e2e"/>
<circle cx="508" cy="220" r="12" fill="#5e4b42"/>
<path d="M330 360 L392 336 L430 378 L356 402Z" fill="#efe5d0"/>
<path d="M590 350 L666 350 L678 392 L578 392Z" fill="#0b111d" stroke="#33e2ff" stroke-width="3"/>
<path d="M186 126 H312 V168 H186Z" fill="#111827" stroke="#ff2f7d" stroke-width="3"/>
<text x="480" y="510" text-anchor="middle" fill="#eaf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">BACK OFFICE</text>`, commonDefs("e", "#29e7ff", "#ff2f7d", "#6f8dff"));
}

function securityEnv() {
  let monitors = "";
  for (let row = 0; row < 2; row++) {
    for (let col = 0; col < 4; col++) {
      const x = 142 + col * 170;
      const y = 70 + row * 104;
      monitors += `<rect x="${x}" y="${y}" width="134" height="74" rx="10" fill="#07111e" stroke="${(row + col) % 2 ? "#ff2f7d" : "#27dfff"}" stroke-width="3"/><path d="M${x + 10} ${y + 42} L${x + 50} ${y + 20} L${x + 92} ${y + 52} L${x + 124} ${y + 24}" stroke="#d7f9ff" stroke-width="3" opacity="0.45" fill="none"/>`;
    }
  }
  return svg(960, 540, `
<rect width="960" height="540" fill="url(#eBg)"/>
<rect x="80" y="42" width="800" height="250" rx="24" fill="#0c1320" stroke="#273a63" stroke-width="5"/>
${monitors}
<path d="M0 540 L260 300 H700 L960 540Z" fill="#111827"/>
<rect x="212" y="320" width="240" height="82" rx="16" fill="#1b2130" stroke="#34e7ff" stroke-width="3"/>
<rect x="512" y="316" width="236" height="100" rx="16" fill="#1b111a" stroke="#ff2f7d" stroke-width="3"/>
<circle cx="668" cy="366" r="18" fill="#ff2f7d"/>
<rect x="548" y="346" width="84" height="38" rx="8" fill="#0a0d15"/>
<path d="M242 358 H414 M242 382 H394" stroke="#edf8ff" stroke-width="5" opacity="0.38"/>
<text x="480" y="510" text-anchor="middle" fill="#eaf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">SECURITY ROOM</text>`, commonDefs("e", "#27dfff", "#ff2f7d", "#2fe8a3"));
}

function rooftopEnv() {
  let skyline = "";
  for (let i = 0; i < 16; i++) {
    const x = i * 64;
    const h = 90 + (i % 5) * 34;
    skyline += `<rect x="${x}" y="${250 - h}" width="54" height="${h}" fill="${i % 2 ? "#10182b" : "#151123"}"/><rect x="${x + 12}" y="${248 - h}" width="8" height="${h - 20}" fill="#34e7ff" opacity="0.2"/>`;
  }
  return svg(960, 540, `
<rect width="960" height="540" fill="url(#eBg)"/>
${skyline}
<path d="M0 540 L246 284 H728 L960 540Z" fill="#151822"/>
<path d="M108 470 C188 430 244 426 320 452" stroke="#1ee9ff" stroke-width="4" opacity="0.25" fill="none"/>
<rect x="686" y="246" width="126" height="188" rx="12" fill="#14101b" stroke="#ff2f7d" stroke-width="4"/>
<path d="M704 334 H794" stroke="#ff2f7d" stroke-width="5"/>
<path d="M386 374 C438 358 484 360 530 382" stroke="#e9f0ff" stroke-width="5" opacity="0.5" fill="none"/>
<path d="M418 392 C458 380 492 382 526 398" stroke="#e9f0ff" stroke-width="5" opacity="0.38" fill="none"/>
<path d="M258 410 L308 388 L322 420 L276 436Z" fill="#ff4d9a"/>
<rect x="594" y="386" width="52" height="10" rx="5" fill="#e0d4c6"/>
<circle cx="650" cy="390" r="8" fill="#ff7b2c"/>
<text x="480" y="510" text-anchor="middle" fill="#eaf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">ROOFTOP EXIT</text>`, commonDefs("e", "#34e7ff", "#ff2f7d", "#7469ff"));
}

function boardEnv() {
  return svg(960, 540, `
<rect width="960" height="540" fill="url(#eBg)"/>
<rect x="78" y="48" width="804" height="414" rx="26" fill="#261b18" stroke="#ff2f7d" stroke-width="5"/>
<rect x="104" y="74" width="752" height="362" rx="18" fill="#161015"/>
<path d="M192 150 L382 260 L642 134 L748 336 L506 370" stroke="#ff2f7d" stroke-width="4" fill="none" opacity="0.78"/>
<g fill="#eef4ff">
<rect x="142" y="118" width="110" height="132" rx="12"/><rect x="344" y="206" width="110" height="132" rx="12"/>
<rect x="604" y="90" width="110" height="132" rx="12"/><rect x="690" y="292" width="110" height="96" rx="12"/><rect x="454" y="326" width="110" height="78" rx="12"/>
</g>
<g fill="#ffca5a">
<circle cx="192" cy="150" r="10"/><circle cx="382" cy="260" r="10"/><circle cx="642" cy="134" r="10"/><circle cx="748" cy="336" r="10"/><circle cx="506" cy="370" r="10"/>
</g>
<text x="480" y="510" text-anchor="middle" fill="#eaf8ff" font-size="20" font-family="Arial, sans-serif" font-weight="700">DETECTIVE BOARD ROOM</text>`, commonDefs("e", "#34e7ff", "#ff2f7d", "#ffca5a"));
}

write("assets/Environments/main_gallery_hall.svg", galleryEnv());
write("assets/Environments/back_office.svg", officeEnv());
write("assets/Environments/security_room.svg", securityEnv());
write("assets/Environments/rooftop_exit.svg", rooftopEnv());
write("assets/Environments/detective_board_room.svg", boardEnv());

function clueIcon(file, title, kind, accent = "#34e7ff") {
  const art = {
    glass: `<path d="M54 20 H90 L82 72 Q80 88 72 92 V108 H94 V118 H50 V108 H72 V92 Q64 88 62 72Z" fill="#dff8ff" opacity="0.86"/><path d="M84 34 L112 54 M42 58 L66 76" stroke="#dff8ff" stroke-width="5" opacity="0.65"/>`,
    blood: `<path d="M66 18 C104 58 114 86 82 110 C50 128 22 94 42 62 C50 48 58 34 66 18Z" fill="#970c26"/><circle cx="92" cy="86" r="14" fill="#c11236"/>`,
    sculpture: `<path d="M30 104 H108 V120 H22 Z" fill="#c7d0dc"/><path d="M56 102 L80 32 L104 102Z" fill="#edf4ff"/><path d="M72 80 L102 40" stroke="#ff2f7d" stroke-width="7"/>`,
    cctv: `<rect x="24" y="36" width="84" height="50" rx="10" fill="#0b1220" stroke="#34e7ff" stroke-width="5"/><circle cx="66" cy="61" r="19" fill="#101b2e" stroke="#edf8ff" stroke-width="4"/><path d="M108 50 L126 36 V76 L108 64Z" fill="#34e7ff"/>`,
    card: `<rect x="24" y="34" width="88" height="68" rx="10" fill="#eaf8ff"/><rect x="34" y="48" width="48" height="8" fill="#111827"/><rect x="34" y="66" width="66" height="8" fill="#34e7ff"/><circle cx="92" cy="88" r="9" fill="#ff2f7d"/>`,
    paper: `<path d="M34 18 H92 L112 38 V118 H34Z" fill="#efe5d0"/><path d="M92 18 V38 H112" fill="#cdbf9d"/><path d="M48 56 H98 M48 72 H88 M48 88 H102" stroke="#111827" stroke-width="5"/>`,
    usb: `<rect x="34" y="48" width="76" height="42" rx="10" fill="#101827" stroke="#34e7ff" stroke-width="5"/><rect x="110" y="58" width="16" height="22" rx="3" fill="#d7e5f4"/><path d="M58 68 H86" stroke="#ffca5a" stroke-width="6"/>`,
    email: `<rect x="20" y="34" width="98" height="68" rx="10" fill="#eaf8ff"/><path d="M20 40 L69 78 L118 40" stroke="#111827" stroke-width="6" fill="none"/><path d="M36 92 H104" stroke="#ff2f7d" stroke-width="5"/>`,
    bracelet: `<circle cx="70" cy="70" r="42" fill="none" stroke="#ff4d9a" stroke-width="12"/><path d="M94 42 L116 20" stroke="#ffca5a" stroke-width="7"/><circle cx="104" cy="30" r="8" fill="#ffca5a"/>`,
    cigarette: `<rect x="28" y="66" width="72" height="14" rx="7" fill="#e6d8c6"/><rect x="96" y="66" width="18" height="14" rx="4" fill="#ff7b2c"/><path d="M52 54 C44 40 70 40 62 24" stroke="#8aa3b8" stroke-width="4" fill="none"/>`,
    glitch: `<rect x="24" y="28" width="88" height="72" rx="8" fill="#0a111d" stroke="#34e7ff" stroke-width="5"/><path d="M36 48 H96 M30 66 H68 M72 82 H108" stroke="#ff2f7d" stroke-width="6"/>`,
    log: `<rect x="30" y="22" width="80" height="96" rx="10" fill="#eaf8ff"/><path d="M50 48 H94 M50 68 H94 M50 88 H86" stroke="#111827" stroke-width="6"/><circle cx="42" cy="48" r="5" fill="#ff2f7d"/><circle cx="42" cy="68" r="5" fill="#34e7ff"/>`,
    prints: `<ellipse cx="64" cy="76" rx="22" ry="34" fill="#dff8ff" opacity="0.86"/><circle cx="36" cy="38" r="8" fill="#dff8ff"/><circle cx="54" cy="28" r="8" fill="#dff8ff"/><circle cx="74" cy="28" r="8" fill="#dff8ff"/><circle cx="92" cy="38" r="8" fill="#dff8ff"/>`,
    phone: `<rect x="42" y="16" width="52" height="100" rx="12" fill="#0b111d" stroke="#34e7ff" stroke-width="5"/><rect x="50" y="34" width="36" height="58" fill="#15253a"/><circle cx="68" cy="104" r="5" fill="#eaf8ff"/>`,
    blackout: `<path d="M70 12 L32 76 H66 L56 122 L104 54 H72Z" fill="#ffca5a"/><path d="M24 106 H112" stroke="#ff2f7d" stroke-width="8"/>`
  }[kind];
  write(`assets/Clues/${file}.svg`, svg(128, 128, `
<rect width="128" height="128" rx="24" fill="#07101b"/>
<circle cx="64" cy="62" r="58" fill="url(#cGlow)" opacity="0.28"/>
${art}
<rect x="4" y="4" width="120" height="120" rx="24" fill="none" stroke="${accent}" stroke-width="3"/>
<text x="64" y="124" text-anchor="middle" fill="#eaf8ff" font-size="8" font-family="Arial, sans-serif">${labelSafe(title.slice(0, 18).toUpperCase())}</text>`, commonDefs("c", accent, "#ff2f7d", "#7f5cff")));
}

const clues = [
  ["broken_wine_glass", "Broken Wine Glass", "glass"],
  ["blood_mark", "Blood Mark", "blood", "#ff2f7d"],
  ["metal_sculpture_base", "Metal Sculpture Base", "sculpture"],
  ["cctv_shadow", "CCTV Shadow", "cctv"],
  ["access_card_log", "Access Card Log", "card"],
  ["torn_contract", "Torn Contract", "paper", "#ffca5a"],
  ["hidden_usb_drive", "Hidden USB Drive", "usb"],
  ["threatening_email", "Threatening Email", "email", "#ff2f7d"],
  ["bracelet_piece", "Bracelet Piece", "bracelet", "#ff4d9a"],
  ["cigarette_butt", "Cigarette Butt", "cigarette", "#ffca5a"],
  ["deleted_cctv_segment", "Deleted CCTV", "glitch"],
  ["manual_deletion_system_log", "System Log", "log"],
  ["fingerprints_on_sculpture", "Fingerprints", "prints"],
  ["victims_phone_message", "Victim Phone", "phone"],
  ["gallery_blackout_report", "Blackout Report", "blackout", "#ffca5a"]
];
for (const item of clues) clueIcon(...item);

function uiAsset(file, title, accent, bodyExtra) {
  write(`assets/UI/${file}.svg`, svg(360, 220, `
<rect width="360" height="220" rx="28" fill="#060913"/>
<rect x="12" y="12" width="336" height="196" rx="24" fill="#0d1320" stroke="${accent}" stroke-width="3"/>
<circle cx="300" cy="54" r="54" fill="url(#uGlow)" opacity="0.3"/>
${bodyExtra}
<text x="28" y="46" fill="#eaf8ff" font-size="22" font-family="Arial, sans-serif" font-weight="700">${labelSafe(title)}</text>`, commonDefs("u", accent, "#ff2f7d", "#7f5cff")));
}

uiAsset("evidence_card_template", "Evidence Card", "#34e7ff", `<rect x="28" y="70" width="126" height="112" rx="18" fill="#111827"/><path d="M184 82 H316 M184 116 H294 M184 150 H316" stroke="#dcefff" stroke-width="8" opacity="0.42"/>`);
uiAsset("chat_screen", "Detective Phone", "#34e7ff", `<rect x="42" y="62" width="276" height="124" rx="22" fill="#08111d"/><rect x="62" y="86" width="120" height="28" rx="14" fill="#15304a"/><rect x="156" y="126" width="134" height="30" rx="15" fill="#3d1430"/>`);
uiAsset("suspect_profile_card", "Suspect Profile", "#ff2f7d", `<circle cx="88" cy="124" r="48" fill="#1a2234"/><path d="M166 92 H306 M166 128 H278 M166 164 H306" stroke="#eaf8ff" stroke-width="8" opacity="0.42"/>`);
uiAsset("pressure_meter", "Pressure Meter", "#ffca5a", `<rect x="38" y="96" width="284" height="34" rx="17" fill="#151a25"/><rect x="42" y="100" width="210" height="26" rx="13" fill="url(#uNeon)"/>`);
uiAsset("contradiction_popup", "Contradiction", "#ff2f7d", `<path d="M182 78 L236 166 H128Z" fill="#ff2f7d"/><rect x="177" y="104" width="10" height="36" fill="#fff"/><circle cx="182" cy="152" r="6" fill="#fff"/>`);
uiAsset("investigation_board", "Case Board", "#ff2f7d", `<path d="M68 158 L152 98 L238 154 L302 90" stroke="#ff2f7d" stroke-width="5" fill="none"/><g fill="#ffca5a"><circle cx="68" cy="158" r="7"/><circle cx="152" cy="98" r="7"/><circle cx="238" cy="154" r="7"/><circle cx="302" cy="90" r="7"/></g>`);
uiAsset("final_accusation_screen", "Final Accusation", "#ff2f7d", `<path d="M72 168 L174 78 L288 168" stroke="#ff2f7d" stroke-width="10" fill="none"/><circle cx="174" cy="78" r="24" fill="#ffca5a"/>`);
uiAsset("case_solved_screen", "Case Solved", "#22e7a5", `<circle cx="180" cy="124" r="58" fill="none" stroke="#22e7a5" stroke-width="10"/><path d="M142 122 L170 150 L224 96" stroke="#22e7a5" stroke-width="12" fill="none" stroke-linecap="round" stroke-linejoin="round"/>`);
uiAsset("pins", "Board Pins", "#ffca5a", `<g fill="#ffca5a"><circle cx="92" cy="114" r="18"/><circle cx="180" cy="96" r="18"/><circle cx="268" cy="132" r="18"/></g>`);
uiAsset("red_string_lines", "Red Strings", "#ff2f7d", `<path d="M38 170 L138 92 L242 150 L322 72" stroke="#ff2f7d" stroke-width="6" fill="none"/>`);
uiAsset("timeline_markers", "Timeline", "#34e7ff", `<path d="M42 128 H318" stroke="#34e7ff" stroke-width="6"/><g fill="#ffca5a"><circle cx="84" cy="128" r="12"/><circle cx="164" cy="128" r="12"/><circle cx="244" cy="128" r="12"/></g>`);
uiAsset("final_accusation_button", "Accuse", "#ff2f7d", `<rect x="72" y="88" width="216" height="72" rx="36" fill="url(#uNeon)"/><text x="180" y="134" text-anchor="middle" fill="#fff" font-size="24" font-family="Arial, sans-serif" font-weight="700">ACCUSE</text>`);
uiAsset("dungeon_route_map", "Gallery Dungeon", "#34e7ff", `<path d="M180 64 L86 94 L180 134 L274 94Z" stroke="#34e7ff" stroke-width="5" fill="none"/><path d="M86 94 L86 152 M274 94 L274 152 M180 134 L180 176" stroke="#ff2f7d" stroke-width="4"/><g fill="#ffca5a"><circle cx="180" cy="64" r="12"/><circle cx="86" cy="94" r="12"/><circle cx="274" cy="94" r="12"/><circle cx="86" cy="152" r="12"/><circle cx="274" cy="152" r="12"/><circle cx="180" cy="176" r="12"/></g>`);

function animationAsset(file, title, accent, lines) {
  write(`assets/Animations/${file}.svg`, svg(240, 160, `
<rect width="240" height="160" rx="22" fill="#060913"/>
<circle cx="120" cy="76" r="72" fill="url(#aGlow)" opacity="0.28"/>
${lines}
<text x="120" y="146" text-anchor="middle" fill="#eaf8ff" font-size="12" font-family="Arial, sans-serif">${labelSafe(title.toUpperCase())}</text>`, commonDefs("a", accent, "#ff2f7d", "#7f5cff")));
}
animationAsset("rain", "Rain", "#34e7ff", `<g stroke="#9befff" stroke-width="3" opacity="0.65"><path d="M42 8 L20 72"/><path d="M92 4 L70 82"/><path d="M148 8 L120 86"/><path d="M206 12 L184 84"/></g>`);
animationAsset("neon_flicker", "Neon Flicker", "#ff2f7d", `<path d="M34 88 C82 24 158 24 206 88" stroke="#ff2f7d" stroke-width="12" fill="none"/><path d="M46 100 H194" stroke="#34e7ff" stroke-width="7"/>`);
animationAsset("evidence_glow", "Evidence Glow", "#34e7ff", `<rect x="74" y="34" width="92" height="82" rx="16" fill="#0e1a2e" stroke="#34e7ff" stroke-width="5"/><circle cx="120" cy="75" r="42" fill="#34e7ff" opacity="0.22"/>`);
animationAsset("cctv_glitch", "CCTV Glitch", "#34e7ff", `<rect x="44" y="36" width="152" height="76" rx="12" fill="#08111d" stroke="#34e7ff" stroke-width="5"/><path d="M58 58 H150 M74 78 H192 M50 96 H132" stroke="#ff2f7d" stroke-width="6"/>`);
animationAsset("contradiction_flash", "Contradiction Flash", "#ff2f7d", `<path d="M120 18 L188 118 H52Z" fill="#ff2f7d"/><rect x="114" y="54" width="12" height="42" fill="#fff"/><circle cx="120" cy="108" r="7" fill="#fff"/>`);
animationAsset("red_string_connection", "String Connection", "#ff2f7d", `<path d="M24 112 L88 54 L150 100 L214 42" stroke="#ff2f7d" stroke-width="6" fill="none"/><g fill="#ffca5a"><circle cx="24" cy="112" r="8"/><circle cx="88" cy="54" r="8"/><circle cx="150" cy="100" r="8"/><circle cx="214" cy="42" r="8"/></g>`);
animationAsset("case_solved_stamp", "Case Solved Stamp", "#22e7a5", `<circle cx="120" cy="78" r="52" fill="none" stroke="#22e7a5" stroke-width="9"/><path d="M88 78 L112 102 L154 56" stroke="#22e7a5" stroke-width="10" fill="none" stroke-linecap="round" stroke-linejoin="round"/>`);

function rng(seed) {
  let value = seed >>> 0;
  return () => {
    value = (value * 1664525 + 1013904223) >>> 0;
    return value / 4294967296;
  };
}

function makeWav(seconds, sampleFn, sampleRate = 22050) {
  const count = Math.floor(seconds * sampleRate);
  const data = Buffer.alloc(count * 2);
  for (let i = 0; i < count; i++) {
    const t = i / sampleRate;
    const sample = Math.max(-1, Math.min(1, sampleFn(t, i, sampleRate)));
    data.writeInt16LE(Math.floor(sample * 32767), i * 2);
  }

  const header = Buffer.alloc(44);
  header.write("RIFF", 0);
  header.writeUInt32LE(36 + data.length, 4);
  header.write("WAVE", 8);
  header.write("fmt ", 12);
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20);
  header.writeUInt16LE(1, 22);
  header.writeUInt32LE(sampleRate, 24);
  header.writeUInt32LE(sampleRate * 2, 28);
  header.writeUInt16LE(2, 32);
  header.writeUInt16LE(16, 34);
  header.write("data", 36);
  header.writeUInt32LE(data.length, 40);
  return Buffer.concat([header, data]);
}

function env(t, attack = 0.02, release = 0.1, duration = 1) {
  if (t < attack) return t / attack;
  if (t > duration - release) return Math.max(0, (duration - t) / release);
  return 1;
}

function sine(freq, t) {
  return Math.sin(2 * Math.PI * freq * t);
}

function musicNoir(t) {
  const bar = t % 4;
  const bass = 0.22 * sine(55, t) + 0.11 * sine(82.4, t);
  const drone = 0.08 * sine(110, t) + 0.07 * sine(146.8, t);
  const noteTimes = [0.2, 1.15, 2.05, 3.25];
  let piano = 0;
  for (let i = 0; i < noteTimes.length; i++) {
    const dt = bar - noteTimes[i];
    if (dt >= 0 && dt < 0.52) {
      const freq = [293.66, 349.23, 440, 392][i];
      piano += 0.34 * sine(freq, t) * Math.exp(-dt * 5.5);
    }
  }
  return (bass + drone + piano) * 0.45;
}

function musicTension(t) {
  const pulse = (sine(72, t) + sine(36, t)) * 0.18;
  const tick = (t % 0.5 < 0.03 ? 0.32 * env(t % 0.5, 0.004, 0.025, 0.03) : 0);
  return (pulse + 0.12 * sine(233, t) + tick) * 0.55;
}

function noiseRain(seed) {
  const random = rng(seed);
  return (t, i) => {
    const hiss = (random() * 2 - 1) * 0.12;
    const drop = i % 2205 < 16 ? 0.42 * Math.exp(-(i % 2205) / 10) : 0;
    return hiss + drop;
  };
}

const audio = [
  ["assets/Music/noir_background.wav", 16, musicNoir],
  ["assets/Music/interrogation_music.wav", 14, t => musicNoir(t) * 0.75 + 0.07 * sine(196, t)],
  ["assets/Music/confrontation_music.wav", 12, musicTension],
  ["assets/Music/victory_theme.wav", 8, t => (0.22 * sine(220, t) + 0.2 * sine(277.18, t) + 0.18 * sine(329.63, t)) * env(t, 0.25, 1.3, 8)],
  ["assets/SFX/rain_ambience.wav", 10, noiseRain(42)],
  ["assets/SFX/neon_hum.wav", 5, t => (0.24 * sine(60, t) + 0.08 * sine(120, t)) * env(t, 0.2, 0.4, 5)],
  ["assets/SFX/ui_tap.wav", 0.18, t => 0.55 * sine(900 - 2400 * t, t) * env(t, 0.002, 0.16, 0.18)],
  ["assets/SFX/clue_found.wav", 0.8, t => (0.35 * sine(660, t) + 0.3 * sine(990, t) + 0.22 * sine(1320, t)) * env(t, 0.01, 0.58, 0.8)],
  ["assets/SFX/contradiction_found.wav", 1.2, t => (0.42 * sine(140, t) + 0.34 * sine(70, t) + 0.22 * sine(880, t)) * env(t, 0.02, 0.7, 1.2)],
  ["assets/SFX/pressure_rise.wav", 0.95, t => 0.42 * sine(180 + 620 * t, t) * env(t, 0.02, 0.45, 0.95)],
  ["assets/SFX/final_accusation_sting.wav", 1.6, t => (0.42 * sine(55, t) + 0.28 * sine(440, t) * Math.exp(-t * 2.5)) * env(t, 0.03, 0.9, 1.6)],
  ["assets/SFX/cctv_static.wav", 1.2, (() => { const random = rng(11); return () => (random() * 2 - 1) * 0.42; })()],
  ["assets/SFX/footsteps_gallery.wav", 1.6, t => ((t % 0.48) < 0.06 ? 0.38 * Math.exp(-(t % 0.48) * 35) : 0) * sine(95, t)],
  ["assets/SFX/message_notification.wav", 0.55, t => (0.32 * sine(880, t) + 0.26 * sine(1174, t - 0.09)) * env(t, 0.01, 0.3, 0.55)],
  ["assets/SFX/heartbeat.wav", 1.4, t => ((t % 0.7 < 0.08 ? 0.45 * Math.exp(-(t % 0.7) * 34) : 0) + (t % 0.7 > 0.12 && t % 0.7 < 0.2 ? 0.3 * Math.exp(-(t % 0.7 - 0.12) * 38) : 0)) * sine(62, t)]
];

for (const [rel, seconds, fn] of audio) {
  write(rel, makeWav(seconds, fn), true);
}

const licenseText = `Casefile: Neon District Asset Licenses

All assets in this package were procedurally generated for this project on ${new Date().toISOString().slice(0, 10)}.

Visual assets:
- assets/Characters
- assets/Environments
- assets/Clues
- assets/UI
- assets/Animations

Audio assets:
- assets/SFX
- assets/Music

License:
Original project assets created for the Casefile: Neon District MVP. No copyrighted game, film, brand, celebrity, or third-party artwork is included. The project owner may use, modify, and redistribute these assets as part of this game prototype and hackathon demo.

Third-party downloaded assets:
None.

Source links:
None. No external art or audio downloads were used.
`;

write("LICENSES.txt", licenseText);
write("assets/Licenses/LICENSES.txt", licenseText);
write("assets/Licenses/asset_manifest.json", JSON.stringify({
  project: "Casefile: Neon District",
  case: "The Midnight Gallery Murder",
  generatedAt: new Date().toISOString(),
  source: "procedural SVG and WAV generation",
  thirdPartyDownloads: []
}, null, 2));

console.log("Generated Casefile: Neon District assets.");
