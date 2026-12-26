/* =========================================
   UmrahConnect - Database Project
   Prepared & Developed by: Ayah Khalil Hijjo
   2026
   ========================================= */

document.addEventListener("DOMContentLoaded", () => {
  // Mobile sidebar
  const menuToggle = document.getElementById("menuToggle");
  const sidebar = document.getElementById("sidebar");
  const overlay = document.getElementById("sidebarOverlay");

  const closeSidebar = () => {
    sidebar?.classList.remove("open");
    overlay?.classList.remove("active");
    menuToggle?.setAttribute("aria-expanded", "false");
  };

  menuToggle?.addEventListener("click", () => {
    const isOpen = Boolean(sidebar?.classList.toggle("open"));
    overlay?.classList.toggle("active", isOpen);
    menuToggle.setAttribute("aria-expanded", String(isOpen));
  });
  overlay?.addEventListener("click", closeSidebar);

  // Active link highlight
  const navLinks = document.querySelectorAll(".nav-link");
  navLinks.forEach((link) => {
    link.addEventListener("click", () => {
      navLinks.forEach((item) => item.classList.remove("active"));
      link.classList.add("active");
      closeSidebar();
    });
  });

  // Copy SQL code
  document.querySelectorAll(".copy-button").forEach((btn) => {
    const label = btn.textContent;
    btn.addEventListener("click", async () => {
      const codeEl = document.getElementById(btn.dataset.copy);
      if (!codeEl) return;
      try {
        await navigator.clipboard.writeText(codeEl.textContent);
        btn.textContent = "Copied!";
      } catch {
        btn.textContent = "Copy failed";
      }
      setTimeout(() => (btn.textContent = label), 1600);
    });
  });

  // ERD & Schema diagrams
  const loadDiagram = (containerId, src, alt) => {
    const container = document.getElementById(containerId);
    if (!container) return;

    const img = new Image();
    img.alt = alt;
    img.style.cssText = "width:100%;border-radius:10px;cursor:zoom-in";
    img.addEventListener("click", () => openLightbox(src, alt));
    img.addEventListener("load", () => container.replaceChildren(img));
    img.addEventListener("error", () => {
      const title = container.querySelector("h3");
      if (title) title.textContent = "Diagram not found";
    });
    img.src = src;
  };

  loadDiagram("erdContainer", "images/ERD.png", "UmrahConnect ER Diagram");
  loadDiagram(
    "schemaContainer",
    "images/Schema.png",
    "UmrahConnect Relational Schema",
  );
});

// Lightbox
function openLightbox(src, caption) {
  const modal = document.getElementById("screenshotLightbox");
  const img = document.getElementById("lightboxImg");
  const text = document.getElementById("lightboxCaption");
  if (!modal || !img || !text) return;

  img.src = src;
  img.alt = caption;
  text.textContent = caption;
  modal.classList.add("active");
}

function closeLightbox(event) {
  const modal = document.getElementById("screenshotLightbox");
  if (
    event.target === modal ||
    event.target.classList.contains("lightbox-close")
  ) {
    modal.classList.remove("active");
  }
}

document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    document.getElementById("screenshotLightbox")?.classList.remove("active");
  }
});

// Database Tables (from UmrahConnect.sql): [column, type, constraints]
const TABLES = {
  Travel_Agency: [
    ["Agency_ID", "NUMBER", "PK"],
    ["Agency_Name", "VARCHAR2(100)", "NOT NULL"],
    ["Phone", "VARCHAR2(20)", "NOT NULL"],
    ["Email", "VARCHAR2(100)", "UNIQUE"],
    ["Address", "VARCHAR2(200)", ""],
  ],
  Pilgrim: [
    ["Pilgrim_ID", "NUMBER", "PK"],
    ["First_Name", "VARCHAR2(50)", "NOT NULL"],
    ["Last_Name", "VARCHAR2(50)", "NOT NULL"],
    ["Gender", "CHAR(1)", "CHECK: M, F"],
    ["Birth_Date", "DATE", ""],
    ["Phone", "VARCHAR2(20)", ""],
    ["Email", "VARCHAR2(100)", "UNIQUE"],
    ["Passport_Number", "VARCHAR2(20)", "NOT NULL, UNIQUE"],
  ],
  Tour_Guide: [
    ["Guide_ID", "NUMBER", "PK"],
    ["Agency_ID", "NUMBER", "FK → Travel_Agency, NOT NULL"],
    ["First_Name", "VARCHAR2(50)", "NOT NULL"],
    ["Last_Name", "VARCHAR2(50)", "NOT NULL"],
    ["Phone", "VARCHAR2(20)", ""],
    ["Language", "VARCHAR2(50)", ""],
  ],
  Hotel: [
    ["Hotel_ID", "NUMBER", "PK"],
    ["Hotel_Name", "VARCHAR2(100)", "NOT NULL"],
    ["City", "VARCHAR2(20)", "CHECK: Makkah, Madinah"],
    ["Address", "VARCHAR2(200)", ""],
    ["Star_Rating", "NUMBER(1)", "CHECK: 1 to 5"],
    ["Distance_To_Haram", "NUMBER", "CHECK: >= 0"],
  ],
  Transportation: [
    ["Transport_ID", "NUMBER", "PK"],
    ["Plate_Number", "VARCHAR2(20)", "NOT NULL, UNIQUE"],
    ["Transport_Type", "VARCHAR2(30)", ""],
    ["Company_Name", "VARCHAR2(100)", ""],
    ["Capacity", "NUMBER", "CHECK: > 0"],
  ],
  Umrah_Package: [
    ["Package_ID", "NUMBER", "PK"],
    ["Agency_ID", "NUMBER", "FK → Travel_Agency, NOT NULL"],
    ["Guide_ID", "NUMBER", "FK → Tour_Guide, NOT NULL"],
    ["Package_Name", "VARCHAR2(100)", "NOT NULL"],
    ["Start_Date", "DATE", "NOT NULL"],
    ["End_Date", "DATE", "NOT NULL, CHECK: > Start_Date"],
    ["Price", "NUMBER(10,2)", "NOT NULL, CHECK: > 0"],
    ["Max_Seats", "NUMBER", "NOT NULL, CHECK: > 0"],
  ],
  Package_Hotel: [
    ["Package_ID", "NUMBER", "PK, FK → Umrah_Package"],
    ["Hotel_ID", "NUMBER", "PK, FK → Hotel"],
    ["Check_In_Date", "DATE", "NOT NULL"],
    ["Nights", "NUMBER", "NOT NULL, CHECK: > 0"],
  ],
  Package_Transport: [
    ["Package_ID", "NUMBER", "PK, FK → Umrah_Package"],
    ["Transport_ID", "NUMBER", "PK, FK → Transportation"],
    ["Trip_Date", "DATE", "PK"],
    ["Route", "VARCHAR2(100)", "NOT NULL"],
  ],
  Booking: [
    ["Booking_ID", "NUMBER", "PK"],
    ["Pilgrim_ID", "NUMBER", "FK → Pilgrim, NOT NULL"],
    ["Package_ID", "NUMBER", "FK → Umrah_Package, NOT NULL"],
    ["Booking_Date", "DATE", "NOT NULL, DEFAULT SYSDATE"],
    ["Agreed_Price", "NUMBER(10,2)", "NOT NULL, CHECK: > 0"],
    [
      "Booking_Status",
      "VARCHAR2(20)",
      "NOT NULL, DEFAULT Pending, CHECK: Pending, Confirmed, Cancelled",
    ],
    ["(Pilgrim_ID, Package_ID)", "—", "UNIQUE"],
  ],
  Payment: [
    ["Payment_ID", "NUMBER", "PK"],
    ["Booking_ID", "NUMBER", "FK → Booking, NOT NULL"],
    ["Payment_Date", "DATE", "NOT NULL, DEFAULT SYSDATE"],
    ["Amount", "NUMBER(10,2)", "NOT NULL, CHECK: > 0"],
    ["Payment_Method", "VARCHAR2(30)", ""],
  ],
  Review: [
    ["Review_ID", "NUMBER", "PK"],
    ["Booking_ID", "NUMBER", "FK → Booking, NOT NULL, UNIQUE"],
    ["Rating", "NUMBER(1)", "NOT NULL, CHECK: 1 to 5"],
    ["Comment_Text", "VARCHAR2(500)", ""],
    ["Review_Date", "DATE", "DEFAULT SYSDATE"],
  ],
};

const tableList = document.getElementById("tableList");
const tableDetails = document.getElementById("tableDetails");

Object.entries(TABLES).forEach(([name, columns]) => {
  const button = document.createElement("button");
  button.type = "button";
  button.textContent = name;
  button.addEventListener("click", () => {
    tableList
      .querySelectorAll("button")
      .forEach((b) => b.classList.toggle("active", b === button));
    const rows = columns
      .map(
        (col) => `<tr>${col.map((v) => `<td>${v || "—"}</td>`).join("")}</tr>`,
      )
      .join("");
    tableDetails.innerHTML = `<h3>${name}</h3><table><thead><tr><th>Column</th><th>Data Type</th><th>Constraints</th></tr></thead><tbody>${rows}</tbody></table>`;
  });
  tableList?.appendChild(button);
});
tableList?.querySelector("button")?.click();
// Highlight the current section while scrolling
const links = document.querySelectorAll(".nav-link");
const sections = document.querySelectorAll("main .section[id]");

function updateActiveLink() {
  let current = sections[0].id;
  sections.forEach((section) => {
    if (section.getBoundingClientRect().top <= 150) current = section.id;
  });
  if (window.innerHeight + window.scrollY >= document.body.scrollHeight - 5) {
    current = sections[sections.length - 1].id;
  }
  links.forEach((link) =>
    link.classList.toggle(
      "active",
      link.getAttribute("href") === `#${current}`,
    ),
  );
}

window.addEventListener("scroll", updateActiveLink, { passive: true });
updateActiveLink();
