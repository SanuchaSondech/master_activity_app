/**
 * ============================================================================
 * MASTER ACTIVITY - PROFILE SCREEN PROTOTYPE (profile.js)
 * ============================================================================
 * Design System: Cozy Timber Craft • Anti Box-in-Box • 3D Tactile Physics
 * 
 * TABLE OF CONTENTS:
 * 1. ACHIEVEMENT DATA & STATE (Progressive Evolving Tracks)
 * 2. ACHIEVEMENT CABINET & DRAWER RENDERING (1 SVG per Track + Dynamic Tiers)
 * 3. THEME & COLOR PALETTE SELECTION (Strategic Dev Focus & Coming Soon)
 * 4. BARN DOOR MEMBERSHIP ACCORDION
 * 5. PROFILE IDENTITY & EDIT MODALS
 * 6. CUPERTINO 3-COLUMN BIRTHDAY PICKER (Day / Thai Month / Year BE)
 * 7. GLOBAL MODAL UTILITIES & EVENT HANDLERS
 * ============================================================================
 */

document.addEventListener("DOMContentLoaded", () => {

  // ==========================================================================
  // 1. ACHIEVEMENT DATA & STATE (3 Active Tracks, 4 Tiers per Track)
  // ==========================================================================
  const questTracks = [
    {
      track_id: "todo_quest",
      track_name: "To-do List",
      current_value: 50, // Simulated user progress: completed 50 items (Gold Tier)
      unit: "รายการ",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 5,
          title: "ก้าวแรกของความสำเร็จ",
          icon: "assets/svg/medal_todo.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 20,
          title: "ก้าวหน้าสม่ำเสมอ",
          icon: "assets/svg/medal_todo.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 50,
          title: "ยอดนักจัดการเวลา",
          icon: "assets/svg/medal_todo.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 100,
          title: "ปรมาจารย์แห่งเป้าหมาย",
          icon: "assets/svg/medal_todo.svg"
        }
      ]
    },
    {
      track_id: "focus_quest",
      track_name: "กระดาษโน้ตบนบอร์ด",
      current_value: 4, // Simulated user progress: completed 4 items (Below Bronze)
      unit: "แผ่น",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 5,
          title: "จุดประกายไอเดีย",
          icon: "assets/svg/medal_focus.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 15,
          title: "ผู้จัดระเบียบความคิด",
          icon: "assets/svg/medal_focus.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 30,
          title: "สถาปนิกทางความคิด",
          icon: "assets/svg/medal_focus.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 50,
          title: "อัจฉริยะนักเชื่อมโยง",
          icon: "assets/svg/medal_focus.svg"
        }
      ]
    },
    {
      track_id: "streak_quest",
      track_name: "เช็คอินต่อเนื่อง",
      current_value: 14, // Simulated user progress: completed 14 days (Gold Tier)
      unit: "วัน",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 3,
          title: "หนึ่งสัปดาห์แสนอบอุ่น",
          icon: "assets/svg/medal_streak.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 7,
          title: "ครึ่งเดือนแห่งวินัย",
          icon: "assets/svg/medal_streak.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 14,
          title: "ยอดนักเช็คอิน",
          icon: "assets/svg/medal_streak.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 30,
          title: "ความมุ่งมั่นไร้ที่สิ้นสุด",
          icon: "assets/svg/medal_streak.svg"
        }
      ]
    }
  ];

  let currentEquippedTitle = "ยอดนักจัดการเวลา";

  // ==========================================================================
  // 2. ACHIEVEMENT CABINET & DRAWER RENDERING
  // ==========================================================================

  /**
   * Calculates progressive status, unlock state, progress percentage and CSS classes for a quest track.
   * @param {Object} quest - The quest track object.
   * @returns {Object} Computed display state.
   */
  function calculateQuestDisplay(quest) {
    const val = quest.current_value;
    const achievedTiers = quest.tiers.filter(t => val >= t.required);
    const highestTier = achievedTiers.length > 0 ? achievedTiers[achievedTiers.length - 1] : null;
    const nextTier = quest.tiers.find(t => val < t.required) || null;

    let displayIcon = "assets/svg/badge_locked.svg";
    let displayTitle = "";
    let displayTierTag = "";
    let tierPillClass = "tier-locked";
    let progressCurrent = val;
    let progressTarget = 0;
    let progressPercent = 0;
    let descText = "";
    let isUnlocked = false;
    let isMax = false;
    let fillClass = "fill-gold";

    if (highestTier) {
      isUnlocked = true;
      displayIcon = highestTier.icon;
      displayTitle = highestTier.title;
      displayTierTag = highestTier.tier_name;
      tierPillClass = `tier-${highestTier.tier}`;

      if (highestTier.tier === "diamond") {
        fillClass = "fill-diamond";
      } else if (highestTier.tier === "gold") {
        fillClass = "fill-gold";
      } else if (highestTier.tier === "silver") {
        fillClass = "fill-silver";
      } else {
        fillClass = "fill-bronze";
      }

      if (nextTier) {
        progressTarget = nextTier.required;
        progressPercent = Math.min(100, Math.round((val / progressTarget) * 100));
        descText = `ทำ${quest.track_name} สำเร็จแล้ว ${val} ${quest.unit}`;
      } else {
        isMax = true;
        progressTarget = highestTier.required;
        progressPercent = 100;
        displayTierTag = `${highestTier.tier_name}`;
        descText = `ทำ${quest.track_name} สำเร็จครบถ้วนแล้ว`;
      }
    } else {
      isUnlocked = false;
      displayIcon = "assets/svg/badge_locked.svg";
      displayTitle = nextTier ? nextTier.title : quest.track_name;
      displayTierTag = "ยังไม่ปลดล็อก";
      tierPillClass = "tier-locked";
      progressTarget = nextTier ? nextTier.required : 10;
      progressPercent = Math.min(100, Math.round((val / progressTarget) * 100));
      descText = `ทำ${quest.track_name} ไปแล้ว ${val} ${quest.unit}`;
      fillClass = "fill-bronze";
    }

    let tierClass = "medal-tier-bronze";
    if (highestTier) {
      tierClass = `medal-tier-${highestTier.tier}`;
    }

    return {
      quest,
      isUnlocked,
      isMax,
      displayIcon,
      displayTitle,
      displayTierTag,
      tierPillClass,
      tierClass,
      progressCurrent,
      progressTarget,
      progressPercent,
      descText,
      fillClass,
      isEquipped: isUnlocked && (currentEquippedTitle === displayTitle)
    };
  }

  // Populate Medals in Cabinet Velvet Drawer
  const medalCatalogList = document.getElementById("medalCatalogList");
  function renderDrawerQuestCards() {
    if (!medalCatalogList) return;
    medalCatalogList.innerHTML = "";
    questTracks.forEach(quest => {
      const data = calculateQuestDisplay(quest);
      const card = document.createElement("div");
      card.className = `drawer-quest-card ${data.isMax ? "max-unlocked" : ""} ${data.isUnlocked ? "" : "locked"}`;

      let actionHtml = "";
      if (data.isEquipped) {
        actionHtml = `<span class="card-equipped-tag">กำลังใช้</span>`;
      } else if (data.isUnlocked) {
        actionHtml = `<button class="card-equip-btn" onclick="installTitle('${data.displayTitle}')">ใช้ฉายา</button>`;
      } else {
        actionHtml = `<span class="card-locked-tag">ล็อกอยู่</span>`;
      }

      card.innerHTML = `
        <div class="card-medal-stage">
          <img src="${data.displayIcon}" alt="${data.displayTitle}" class="card-medal-img ${data.tierClass}">
          <div class="card-medal-pedestal"></div>
        </div>
        <div class="card-quest-body">
          <div class="card-quest-title">${data.displayTitle}</div>
          <div class="card-quest-desc">${data.descText}</div>
          <div class="card-progress-row">
            <div class="card-progress-channel">
              <div class="card-progress-fill ${data.fillClass}" style="width: ${data.progressPercent}%;"></div>
            </div>
            <span class="card-progress-count">${data.progressCurrent}/${data.progressTarget}</span>
          </div>
        </div>
        <div class="card-action-col">
          ${actionHtml}
        </div>
      `;
      medalCatalogList.appendChild(card);
    });
  }

  // Initial render of achievement drawer
  renderDrawerQuestCards();

  // Install Title Handler (Dynamic real-time badge equip)
  window.installTitle = (title) => {
    currentEquippedTitle = title;
    const titleLabel = document.getElementById("titleLabelText");
    if (titleLabel) titleLabel.textContent = `ฉายา: ${title}`;
    renderDrawerQuestCards();
  };

  // Cabinet Click to Open Velvet Drawer Modal
  const cabinetBtn = document.getElementById("trophyCabinetBtn");
  const cabinetModal = document.getElementById("cabinetModalBackdrop");
  if (cabinetBtn && cabinetModal) {
    cabinetBtn.addEventListener("click", () => {
      cabinetModal.classList.add("active");
    });
    window.closeCabinetModal = () => {
      cabinetModal.classList.remove("active");
    };
    cabinetModal.addEventListener("click", (e) => {
      if (e.target === cabinetModal) window.closeCabinetModal();
    });
  }

  // ==========================================================================
  // 3. THEME & COLOR PALETTE SELECTION (Strategic Development Focus)
  // ==========================================================================

  // Theme Character Pill Click
  document.querySelectorAll(".theme-capsule-btn[data-theme]").forEach(btn => {
    btn.addEventListener("click", () => {
      const themeId = btn.getAttribute("data-theme");
      if (themeId !== "cat") {
        openActionModal("Coming Soon", `
          <div style="text-align:center; padding:10px 0;">
            <div style="font-size:13px; font-weight:700; color:#7A5230; line-height:1.6; margin-bottom:16px;">
              ระบบเปลี่ยนธีมแอปพลิเคชั่นและพาเลทสีกำลังอยู่ในกระบวนการพัฒนา อดใจรอสักครู่นะครับ
            </div>
            <button class="barn-submit-button" onclick="closeActionModal()" style="width:100%;">ตกลง</button>
          </div>
        `);
        return;
      }
      document.querySelectorAll(".theme-capsule-btn[data-theme]").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");
    });
  });

  // Color Palette Swatch Click
  document.querySelectorAll(".swatch-capsule[data-palette]").forEach(swatch => {
    swatch.addEventListener("click", () => {
      const paletteId = swatch.getAttribute("data-palette");
      if (paletteId !== "toast") {
        openActionModal("Coming Soon", `
          <div style="text-align:center; padding:10px 0;">
            <div style="font-size:13px; font-weight:700; color:#7A5230; line-height:1.6; margin-bottom:16px;">
              ระบบเปลี่ยนธีมแอปพลิเคชั่นและพาเลทสีกำลังอยู่ในกระบวนการพัฒนา อดใจรอสักครู่นะครับ
            </div>
            <button class="barn-submit-button" onclick="closeActionModal()" style="width:100%;">ตกลง</button>
          </div>
        `);
        return;
      }
      document.querySelectorAll(".swatch-capsule[data-palette]").forEach(s => s.classList.remove("active"));
      swatch.classList.add("active");
    });
  });

  // ==========================================================================
  // 4. BARN DOOR MEMBERSHIP ACCORDION
  // ==========================================================================
  const barnBox = document.getElementById("barnDoorAccordion");
  const barnToggleBtn = document.getElementById("barnDoorToggleBtn");
  const barnCloseBtn = document.getElementById("barnDoorCloseBtn");

  function toggleBarn(forceClose = false) {
    if (!barnBox) return;
    if (forceClose || barnBox.classList.contains("open")) {
      barnBox.classList.remove("open");
    } else {
      barnBox.classList.add("open");
    }
  }

  if (barnToggleBtn) {
    barnToggleBtn.addEventListener("click", () => toggleBarn());
  }
  if (barnCloseBtn) {
    barnCloseBtn.addEventListener("click", (e) => {
      e.stopPropagation();
      toggleBarn(true);
    });
  }

  // ==========================================================================
  // 5. PROFILE IDENTITY & EDIT MODALS
  // ==========================================================================
  const actionModal = document.getElementById("actionModalBackdrop");
  const actionTitle = document.getElementById("actionModalTitle");
  const actionContent = document.getElementById("actionModalContent");

  function openActionModal(title, html) {
    if (!actionModal || !actionTitle || !actionContent) return;
    actionTitle.textContent = title;
    actionContent.innerHTML = html;
    actionModal.classList.add("active");
  }

  function closeActionModal() {
    if (actionModal) actionModal.classList.remove("active");
  }

  if (actionModal) {
    actionModal.addEventListener("click", (e) => {
      if (e.target === actionModal) closeActionModal();
    });
  }

  // Edit Display Name
  const editNameBtn = document.getElementById("editNameBtn");
  if (editNameBtn) {
    editNameBtn.addEventListener("click", () => {
      const cur = document.getElementById("profileDisplayName")?.textContent || "Sanucha Sondech";
      openActionModal("แก้ไขชื่อผู้ใช้", `
        <input type="text" id="nameInputBox" value="${cur}" style="width:100%; padding:12px; font-size:15px; font-weight:800; border:2.5px solid #452E1E; border-radius:14px; background:#FAF5E8; margin-bottom:14px;">
        <button class="barn-submit-button" onclick="saveName()">บันทึก</button>
      `);
    });
  }

  // Avatar Picker
  const avatarBtn = document.getElementById("avatarBtn");
  if (avatarBtn) {
    avatarBtn.addEventListener("click", () => {
      openActionModal("เลือกรูปโปรไฟล์", `
        <div style="display:flex; justify-content:center; gap:16px; margin-bottom:18px;">
          <img src="assets/svg/avatar_cat.svg" style="width:68px; height:68px; border:3px solid #452E1E; border-radius:20px; background:#FAF5E8; cursor:pointer;" onclick="selectAvatar('assets/svg/avatar_cat.svg')">
        </div>
        <button class="barn-submit-button" onclick="alert('จำลอง: เลือกรูปจากโทรศัพท์ของคุณ'); closeActionModal();">อัปโหลดจากเครื่อง</button>
        <button class="barn-close-button" onclick="closeActionModal()" style="margin-top:8px;">ยกเลิก</button>
      `);
    });
  }

  // ==========================================================================
  // 6. CUPERTINO 3-COLUMN BIRTHDAY DATE WHEEL PICKER
  // ==========================================================================
  const thaiMonths = [
    "มกราคม", "กุมภาพันธ์", "มีนาคม", "เมษายน", "พฤษภาคม", "มิถุนายน",
    "กรกฎาคม", "สิงหาคม", "กันยายน", "ตุลาคม", "พฤศจิกายน", "ธันวาคม"
  ];
  let selectedDay = 15;
  let selectedMonthIndex = 4; // พฤษภาคม
  let selectedYearBE = 2541;  // พ.ศ. 2541 (1998)

  const wheelModal = document.getElementById("birthdayWheelModalBackdrop");
  const wheelColDay = document.getElementById("wheelColDay");
  const wheelColMonth = document.getElementById("wheelColMonth");
  const wheelColYear = document.getElementById("wheelColYear");
  const wheelCancelBtn = document.getElementById("wheelCancelBtn");
  const wheelConfirmBtn = document.getElementById("wheelConfirmBtn");

  // Populate Day Column (1 - 31)
  if (wheelColDay) {
    for (let d = 1; d <= 31; d++) {
      const item = document.createElement("div");
      item.className = `wheel-item ${d === selectedDay ? "selected" : ""}`;
      item.textContent = d;
      item.dataset.val = d;
      item.addEventListener("click", () => {
        selectedDay = d;
        updateWheelSelection(wheelColDay, d);
      });
      wheelColDay.appendChild(item);
    }
  }

  // Populate Month Column (12 Thai Months)
  if (wheelColMonth) {
    thaiMonths.forEach((m, idx) => {
      const item = document.createElement("div");
      item.className = `wheel-item ${idx === selectedMonthIndex ? "selected" : ""}`;
      item.textContent = m;
      item.dataset.val = idx;
      item.addEventListener("click", () => {
        selectedMonthIndex = idx;
        updateWheelSelection(wheelColMonth, idx);
      });
      wheelColMonth.appendChild(item);
    });
  }

  // Populate Year Column (พ.ศ. 2510 - 2570)
  if (wheelColYear) {
    for (let y = 2570; y >= 2510; y--) {
      const item = document.createElement("div");
      item.className = `wheel-item ${y === selectedYearBE ? "selected" : ""}`;
      item.textContent = y;
      item.dataset.val = y;
      item.addEventListener("click", () => {
        selectedYearBE = y;
        updateWheelSelection(wheelColYear, y);
      });
      wheelColYear.appendChild(item);
    }
  }

  function updateWheelSelection(col, val) {
    if (!col) return;
    col.querySelectorAll(".wheel-item").forEach(item => {
      if (parseInt(item.dataset.val) === val) {
        item.classList.add("selected");
        item.scrollIntoView({ behavior: "smooth", block: "center" });
      } else {
        item.classList.remove("selected");
      }
    });
  }

  const birthdayBtn = document.getElementById("birthdayBtn");
  if (birthdayBtn && wheelModal) {
    birthdayBtn.addEventListener("click", () => {
      wheelModal.classList.add("active");
      setTimeout(() => {
        updateWheelSelection(wheelColDay, selectedDay);
        updateWheelSelection(wheelColMonth, selectedMonthIndex);
        updateWheelSelection(wheelColYear, selectedYearBE);
      }, 50);
    });

    if (wheelCancelBtn) {
      wheelCancelBtn.addEventListener("click", () => wheelModal.classList.remove("active"));
    }
    if (wheelConfirmBtn) {
      wheelConfirmBtn.addEventListener("click", () => {
        const bText = document.getElementById("birthdayText");
        if (bText) {
          bText.textContent = `${selectedDay} ${thaiMonths[selectedMonthIndex]} ${selectedYearBE}`;
        }
        wheelModal.classList.remove("active");
      });
    }
    wheelModal.addEventListener("click", (e) => {
      if (e.target === wheelModal) wheelModal.classList.remove("active");
    });
  }

  // ==========================================================================
  // 7. GLOBAL UTILITIES & EVENT HANDLERS
  // ==========================================================================
  window.closeActionModal = closeActionModal;

  window.saveName = () => {
    const val = document.getElementById("nameInputBox")?.value.trim();
    if (val) {
      const nameElem = document.getElementById("profileDisplayName");
      if (nameElem) nameElem.textContent = val;
    }
    closeActionModal();
  };

  window.selectAvatar = (src) => {
    const avDisplay = document.getElementById("avatarDisplay");
    if (avDisplay) avDisplay.src = src;
    closeActionModal();
  };

  const backBtn = document.getElementById("backBtn");
  if (backBtn) {
    backBtn.addEventListener("click", () => {
      alert("ย้อนกลับหน้าหลัก Master Activity");
    });
  }

});
