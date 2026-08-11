/**
 * Master Activity App Prototype Logic (js/app.js)
 * Clean, modular Lego-like JavaScript component logic including Authentication Flow.
 */

// --- 0. Authentication & View Switcher ---
function loginWithGoogle() {
  showToast("🐱 เข้าสู่ระบบด้วย Google สำเร็จ!");
  setTimeout(() => {
    const loginScreen = document.getElementById('login-screen');
    if (loginScreen) loginScreen.classList.add('hidden');
  }, 600);
}

function loginAsGuest() {
  showToast("🐾 เข้าใช้งานในฐานะ Guest!");
  setTimeout(() => {
    const loginScreen = document.getElementById('login-screen');
    if (loginScreen) loginScreen.classList.add('hidden');
  }, 400);
}

function logout() {
  const loginScreen = document.getElementById('login-screen');
  if (loginScreen) loginScreen.classList.remove('hidden');
  showToast("🍵 ออกจากระบบเรียบร้อย");
}

function showToast(message) {
  let toast = document.getElementById('app-toast');
  if (!toast) return;
  toast.innerText = message;
  toast.classList.add('show');
  setTimeout(() => {
    toast.classList.remove('show');
  }, 2200);
}

// --- 1. Shelf Calendars Data & Dynamic Renderer ---
const shelfCalendars = [
  { id: 1, name: 'ส่วนตัว', hasStand: true, styleType: 'desk', headerColor: '#F6A68A', iconEmoji: '🐾' },
  { id: 2, name: 'ที่ทำงาน', hasStand: true, styleType: 'wall', headerColor: '#A3C9A8', iconEmoji: '💼' },
];

let activeCalendarIndex = 0; // Default first calendar active

function renderShelf() {
  const container = document.getElementById('shelf-calendars-container');
  if (!container) return;

  let html = '';
  
  shelfCalendars.forEach((cal, index) => {
    const svgContent = createCalendarItemSVG({
      hasStand: cal.hasStand,
      styleType: cal.styleType,
      headerColor: cal.headerColor,
      iconEmoji: cal.iconEmoji
    });

    const isActive = (index === activeCalendarIndex);

    html += `
      <div class="cal-item ${isActive ? 'active' : ''}" onclick="toggleCalendarSelection(this, ${index})">
        <!-- Calendar SVG Icon -->
        <div class="cal-svg-wrapper">${svgContent}</div>
        
        <!-- Base Wooden Plaque -->
        <div class="shelf-nameplate-plate"></div>

        <!-- Plaque Text Label with Cute Paw Badge -->
        <div class="shelf-nameplate-text">
          ${isActive ? '<span class="active-cat-paw">🐾</span>' : ''}
          ${cal.name}
        </div>
      </div>
    `;
  });

  // Add Calendar (+) Button
  html += `
    <button class="cal-add-btn" onclick="addNewCalendarPrompt()">
      <i class="fa-solid fa-plus"></i>
    </button>
  `;

  container.innerHTML = html;
}

function toggleCalendarSelection(element, index) {
  if (activeCalendarIndex === index) {
    activeCalendarIndex = -1;
  } else {
    activeCalendarIndex = index;
  }
  renderShelf();
}

function addNewCalendarPrompt() {
  const name = prompt("ชื่อปฏิทินใหม่:", "ทริปเที่ยว");
  if (!name) return;
  
  const isDeskChoice = confirm("กด OK สำหรับปฏิทินแบบตั้งโต๊ะ (Desk) หรือ Cancel สำหรับแบบแขวน (Wall)");
  const colors = ['#F6A68A', '#A3C9A8', '#BEE1E6', '#FFF1C5', '#E8DFF5'];
  const emojis = ['🏖️', '🎮', '⚽', '🎨', '🍕'];
  
  const randomColor = colors[shelfCalendars.length % colors.length];
  const randomEmoji = emojis[shelfCalendars.length % emojis.length];

  shelfCalendars.push({
    id: Date.now(),
    name: name,
    hasStand: true,
    styleType: isDeskChoice ? 'desk' : 'wall',
    headerColor: randomColor,
    iconEmoji: randomEmoji
  });

  activeCalendarIndex = shelfCalendars.length - 1;
  renderShelf();
}

// --- 2. Master Calendar Grid & Physical Event Markers ---
const svgs = {
  paperclip: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"></path></svg>`,
  pin: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="17" x2="12" y2="22"></line><path d="M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.68V6a3 3 0 0 0-3-3 3 3 0 0 0-3 3v4.68a2 2 0 0 1-1.11 1.87l-1.78.9A2 2 0 0 0 5 15.24Z"></path></svg>`,
  nail: `<svg viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="8" r="4"/><path d="M11 12h2v10h-2z"/></svg>`
};

const mockEvents = {
  8: [
    { title: "ประชุมอัปเดตสถานะ", time: "10:00", marker: "paperclip", color: "#6A8EAE" }
  ],
  9: [ // Today
    { title: "นัดทานกาแฟคุยงาน V2", time: "14:00", marker: "pin", color: "#F6A68A" },
    { title: "เขียน Diary สรุปงานวันนี้", time: "18:00", marker: "diary", color: "#FFDFD3" }
  ],
  15: [
    { title: "ทริปเที่ยวพักผ่อน", time: "ทั้งวัน", marker: "nail", color: "#81B29A" }
  ]
};

function renderCalendar() {
  const grid = document.getElementById('calendar-grid');
  if (!grid) return;

  let html = '';
  
  for(let i=26; i<=31; i++) {
    html += `<div class="day-cell other-month"><span class="day-number">${i}</span></div>`;
  }

  for(let i=1; i<=31; i++) {
    const isToday = (i === 9);
    const events = mockEvents[i];
    
    let markersHtml = '';
    let hasDiary = false;

    if (events) {
      markersHtml += '<div class="markers-area">';
      events.forEach((ev, idx) => {
        if (ev.marker === 'diary') {
          hasDiary = true;
        } else if (svgs[ev.marker]) {
          const offset = idx * 6;
          markersHtml += `<div class="marker ${ev.marker}" style="color: ${ev.color}; margin-left: ${offset}px">${svgs[ev.marker]}</div>`;
        }
      });
      markersHtml += '</div>';
    }

    const diaryHtml = hasDiary ? `<div class="tiny-postit"></div>` : '';

    html += `
      <div class="day-cell ${isToday ? 'today' : ''}" onclick="selectDate(this, ${i})">
        <span class="day-number">${i}</span>
        ${markersHtml}
        ${diaryHtml}
      </div>
    `;
  }
  grid.innerHTML = html;
}

function selectDate(element, day) {
  const wasActive = element.classList.contains('active');
  document.querySelectorAll('.day-cell').forEach(el => el.classList.remove('active'));
  
  const greetingView = document.getElementById('view-greeting');
  const inspectorView = document.getElementById('view-inspector');

  if (wasActive) {
    greetingView.classList.add('active');
    inspectorView.classList.remove('active');
  } else {
    element.classList.add('active');
    greetingView.classList.remove('active');
    inspectorView.classList.add('active');

    document.getElementById('inspector-date-title').innerText = `📌 วันที่ ${day} สิงหาคม 2026`;
    
    const events = mockEvents[day] || [];
    document.getElementById('inspector-event-count').innerText = events.length > 0 ? `มี ${events.length} รายการ` : `ไม่มีรายการ`;
    
    let listHtml = '';
    if (events.length > 0) {
      events.forEach(ev => {
        const iconHtml = svgs[ev.marker] || '📝';
        listHtml += `
          <div class="event-card">
            <div class="event-time">${ev.time}</div>
            <div class="event-details">
              <div class="event-title">${ev.title}</div>
            </div>
            <div class="event-marker-icon" style="color: ${ev.color}">
              ${ev.marker === 'diary' ? '📝' : iconHtml}
            </div>
          </div>
        `;
      });
    } else {
      listHtml = `<div style="text-align:center; padding: 20px; color: var(--cozy-brown-light); font-size: 13px;">วันว่างๆ สบายๆ แตะปุ่ม + เพื่อเพิ่มกิจกรรม</div>`;
    }
    document.getElementById('inspector-event-list').innerHTML = listHtml;
  }
}

// Initialize on page load
window.addEventListener('DOMContentLoaded', () => {
  renderShelf();
  renderCalendar();
});
