const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

const revealItems = document.querySelectorAll("[data-reveal]");
if (reduceMotion || !("IntersectionObserver" in window)) {
  revealItems.forEach((item) => item.classList.add("is-visible"));
} else {
  const revealObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
          revealObserver.unobserve(entry.target);
        }
      });
    },
    { threshold: 0.18 }
  );
  revealItems.forEach((item) => revealObserver.observe(item));
}

const navLinks = Array.from(document.querySelectorAll(".site-nav a"));
const sections = navLinks
  .map((link) => document.querySelector(link.getAttribute("href")))
  .filter(Boolean);

if ("IntersectionObserver" in window) {
  const navObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        navLinks.forEach((link) => {
          link.classList.toggle("is-current", link.getAttribute("href") === `#${entry.target.id}`);
        });
      });
    },
    { rootMargin: "-35% 0px -55% 0px" }
  );
  sections.forEach((section) => navObserver.observe(section));
}

const tabs = Array.from(document.querySelectorAll("[role='tab']"));
const panels = Array.from(document.querySelectorAll("[role='tabpanel']"));

tabs.forEach((tab) => {
  tab.addEventListener("click", () => {
    const target = tab.dataset.tab;
    tabs.forEach((item) => {
      const isActive = item === tab;
      item.classList.toggle("is-active", isActive);
      item.setAttribute("aria-selected", String(isActive));
    });
    panels.forEach((panel) => {
      const isActive = panel.dataset.panel === target;
      panel.classList.toggle("is-active", isActive);
      panel.hidden = !isActive;
    });
  });
});

const canvas = document.getElementById("signalCanvas");
if (canvas) {
  const ctx = canvas.getContext("2d");
  const nodes = [
    { x: 0.15, y: 0.33, vx: 0.002, vy: 0.001, color: "#0aa6a6" },
    { x: 0.34, y: 0.53, vx: -0.001, vy: 0.0015, color: "#ff5a3d" },
    { x: 0.52, y: 0.34, vx: 0.0012, vy: -0.001, color: "#d6ff64" },
    { x: 0.68, y: 0.62, vx: -0.0014, vy: 0.001, color: "#0aa6a6" },
    { x: 0.82, y: 0.42, vx: 0.001, vy: -0.0013, color: "#ff5a3d" }
  ];
  const links = [
    [0, 1],
    [1, 2],
    [2, 3],
    [3, 4],
    [0, 2],
    [1, 3]
  ];

  function resizeCanvas() {
    const rect = canvas.getBoundingClientRect();
    const ratio = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.max(1, Math.floor(rect.width * ratio));
    canvas.height = Math.max(1, Math.floor(rect.height * ratio));
    ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  }

  function draw(time = 0) {
    const rect = canvas.getBoundingClientRect();
    ctx.clearRect(0, 0, rect.width, rect.height);
    const drift = reduceMotion ? 0 : Math.sin(time / 1100) * 8;

    ctx.lineWidth = 2;
    links.forEach(([aIndex, bIndex], index) => {
      const a = nodes[aIndex];
      const b = nodes[bIndex];
      const ax = a.x * rect.width + drift * a.vx * 700;
      const ay = a.y * rect.height + drift * a.vy * 700;
      const bx = b.x * rect.width - drift * b.vx * 700;
      const by = b.y * rect.height - drift * b.vy * 700;
      ctx.strokeStyle = index % 2 ? "rgba(255, 90, 61, 0.45)" : "rgba(10, 166, 166, 0.45)";
      ctx.beginPath();
      ctx.moveTo(ax, ay);
      ctx.lineTo(bx, by);
      ctx.stroke();
    });

    nodes.forEach((node, index) => {
      const x = node.x * rect.width + Math.sin(time / 900 + index) * 5;
      const y = node.y * rect.height + Math.cos(time / 1000 + index) * 5;
      ctx.fillStyle = node.color;
      ctx.strokeStyle = "#11120f";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.rect(x - 8, y - 8, 16, 16);
      ctx.fill();
      ctx.stroke();
    });

    if (!reduceMotion) requestAnimationFrame(draw);
  }

  resizeCanvas();
  window.addEventListener("resize", resizeCanvas);
  draw();
}
