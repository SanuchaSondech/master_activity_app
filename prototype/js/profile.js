// Authentic Master Activity Profile Prototype JS
document.addEventListener("DOMContentLoaded", () => {
  // 1. Trophy Cabinet Drawer: Progressive Evolving Achievement Tracks
  const questTracks = [
    {
      track_id: "todo_quest",
      track_name: "To-do List",
      current_value: 50, // User currently completed 50! (Gold tier, aiming for Diamond 100)
      unit: "รายการ",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 5,
          title: "ก้าวแรกของความสำเร็จ",
          icon: "assets/svg/badge_bronze.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 20,
          title: "ก้าวหน้าสม่ำเสมอ",
          icon: "assets/svg/badge_silver.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 50,
          title: "ยอดนักจัดการเวลา",
          icon: "assets/svg/badge_gold.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 100,
          title: "ปรมาจารย์แห่งเป้าหมาย",
          icon: "assets/svg/badge_diamond.svg"
        }
      ]
    },
    {
      track_id: "calendar_quest",
      track_name: "สมุดปฏิทิน",
      current_value: 3,
      unit: "เล่ม",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 2,
          title: "ผู้ริเริ่มจดบันทึก",
          icon: "assets/svg/badge_bronze.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 5,
          title: "นักสะสมความทรงจำ",
          icon: "assets/svg/badge_silver.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 10,
          title: "หอสมุดส่วนตัว",
          icon: "assets/svg/badge_gold.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 20,
          title: "ปราชญ์แห่งกาลเวลา",
          icon: "assets/svg/badge_diamond.svg"
        }
      ]
    },
    {
      track_id: "focus_quest",
      track_name: "กระดาษโน้ตบนบอร์ด",
      current_value: 4,
      unit: "แผ่น",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 5,
          title: "จุดประกายไอเดีย",
          icon: "assets/svg/badge_bronze.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 15,
          title: "ผู้จัดระเบียบความคิด",
          icon: "assets/svg/badge_silver.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 30,
          title: "สถาปนิกทางความคิด",
          icon: "assets/svg/badge_gold.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 50,
          title: "อัจฉริยะนักเชื่อมโยง",
          icon: "assets/svg/badge_diamond.svg"
        }
      ]
    },
    {
      track_id: "streak_quest",
      track_name: "เช็คอินต่อเนื่อง",
      current_value: 14,
      unit: "วัน",
      tiers: [
        {
          tier: "bronze",
          tier_name: "ระดับทองแดง",
          required: 3,
          title: "หนึ่งสัปดาห์แสนอบอุ่น",
          icon: "assets/svg/badge_bronze.svg"
        },
        {
          tier: "silver",
          tier_name: "ระดับเงิน",
          required: 7,
          title: "ครึ่งเดือนแห่งวินัย",
          icon: "assets/svg/badge_silver.svg"
        },
        {
          tier: "gold",
          tier_name: "ระดับทอง",
          required: 14,
          title: "ยอดนักเช็คอิน",
          icon: "assets/svg/badge_gold.svg"
        },
        {
          tier: "diamond",
          tier_name: "ระดับเพชร",
          required: 30,
          title: "ความมุ่งมั่นไร้ที่สิ้นสุด",
          icon: "assets/svg/badge_diamond.svg"
        }
      ]
    }
  ];

  let currentEquippedTitle = "ยอดนักจัดการเวลา";

  // Calculate dynamic display state for each quest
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
        // Has achieved tier, but has next tier to reach
        progressTarget = nextTier.required;
        progressPercent = Math.min(100, Math.round((val / progressTarget) * 100));
        descText = `ทำ${quest.track_name} สำเร็จแล้ว ${val} ${quest.unit}`;
      } else {
        // Reached MAX tier
        isMax = true;
        progressTarget = highestTier.required;
        progressPercent = 100;
        displayTierTag = `${highestTier.tier_name}`;
        descText = `ทำ${quest.track_name} สำเร็จครบถ้วนแล้ว`;
      }
    } else {
      // Below bronze - locked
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

    return {
      quest,
      isUnlocked,
      isMax,
      displayIcon,
      displayTitle,
      displayTierTag,
      tierPillClass,
      progressCurrent,
      progressTarget,
      progressPercent,
      descText,
      fillClass,
      isEquipped: isUnlocked && (currentEquippedTitle === displayTitle)
    };
  }

  // Populate Medals in Cabinet Drawer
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
          <img src="${data.displayIcon}" alt="${data.displayTitle}" class="card-medal-img">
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

  // Initial render
  renderDrawerQuestCards();

  // Install Title Handler
  window.installTitle = (title) => {
    currentEquippedTitle = title;
    const titleLabel = document.getElementById("titleLabelText");
    if (titleLabel) titleLabel.textContent = `ฉายา: ${title}`;
    renderDrawerQuestCards();
  };

  // Cabinet Click to Open Drawer Modal
  const cabinetBtn = document.getElementById("trophyCabinetBtn");
  const cabinetModal = document.getElementById("cabinetModalBackdrop");
  cabinetBtn.addEventListener("click", () => {
    cabinetModal.classList.add("active");
  });
  window.closeCabinetModal = () => {
    cabinetModal.classList.remove("active");
  };
  cabinetModal.addEventListener("click", (e) => {
    if (e.target === cabinetModal) window.closeCabinetModal();
  });

  // 2. Expandable Theme & Palette Drawers ("..." button)
  const moreThemesBtn = document.getElementById("moreThemesBtn");
  const moreThemesDrawer = document.getElementById("moreThemesDrawer");
  if (moreThemesBtn && moreThemesDrawer) {
    moreThemesBtn.addEventListener("click", () => {
      moreThemesDrawer.classList.toggle("open");
    });
  }

  const morePalettesBtn = document.getElementById("morePalettesBtn");
  const morePalettesDrawer = document.getElementById("morePalettesDrawer");
  const allPaletteCapsules = document.querySelectorAll(".swatch-capsule[data-palette]");

  // Dynamic Threshold: Hide '···' button if palettes <= 5, show if > 5
  if (morePalettesBtn) {
    if (allPaletteCapsules.length <= 5) {
      morePalettesBtn.style.display = "none";
    } else {
      morePalettesBtn.style.display = "inline-flex";
    }

    if (morePalettesDrawer) {
      morePalettesBtn.addEventListener("click", () => {
        const isOpen = morePalettesDrawer.classList.toggle("open");
        morePalettesBtn.classList.toggle("open", isOpen);
        const iconSpan = morePalettesBtn.querySelector(".more-btn-icon");
        if (iconSpan) {
          iconSpan.innerHTML = isOpen ? "&times;" : "&bull;&bull;&bull;";
        }
        morePalettesBtn.setAttribute("title", isOpen ? "พับเก็บชุดสี" : "ดูชุดสีเพิ่มเติม");
      });
    }
  }

  // 3. Dynamic Unlock Modal for Locked Themes & Palettes
  const actionModal = document.getElementById("actionModalBackdrop");
  const actionTitle = document.getElementById("actionModalTitle");
  const actionContent = document.getElementById("actionModalContent");

  function showUnlockModal(item) {
    if (!actionModal || !actionTitle || !actionContent) return;

    actionTitle.textContent = item.title;

    let previewHtml = "";
    if (item.type === "theme") {
      previewHtml = `
        <div style="text-align:center; padding:10px 0;">
          <img src="assets/svg/theme_${item.themeId}.svg" style="width:52px; height:52px; filter:drop-shadow(0 2px 4px rgba(0,0,0,0.15));">
        </div>
      `;
    } else {
      const stripes = item.swatchElement ? item.swatchElement.innerHTML : "";
      previewHtml = `
        <div style="height:32px; border-radius:10px; overflow:hidden; border:2px solid #3A1C0B; display:flex; margin:10px 0 14px 0; box-shadow:0 2.5px 0 #3A1C0B; position:relative;">
          ${stripes}
        </div>
      `;
    }

    let detailHtml = "";
    if (item.unlockType === "purchase") {
      detailHtml = `
        <div class="unlock-modal-body">
          <div class="rustic-unlock-tag purchase-tag">
            <svg class="unlock-tag-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
              <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
            </svg>
            <span>ซื้อครั้งเดียว ปลดล็อกตลอดไป</span>
          </div>
          ${previewHtml}
          <div class="unlock-desc-text">
            ปลดล็อก <strong>${item.title}</strong> ถาวร<br>
            ใช้งานได้ตลอดไป ไม่มีค่าบริการรายเดือน
          </div>
          <button class="barn-submit-button" id="confirmPurchaseBtn" style="margin-bottom:4px; width:100%;">
            ปลดล็อกถาวร (${item.price} บาท)
          </button>
        </div>
      `;
    } else {
      let reqText = "ทำ To-do List ครบ 50 รายการ (ระดับทอง)";
      if (item.req === "diamond_todo") {
        reqText = "ทำ To-do List ครบ 100 รายการ (เหรียญเพชร 'ปรมาจารย์แห่งเป้าหมาย')";
      } else if (item.req === "gold_calendar") {
        reqText = "จดสมุดปฏิทิน ครบ 10 เล่ม (เหรียญทอง 'หอสมุดส่วนตัว')";
      }
      detailHtml = `
        <div class="unlock-modal-body">
          <div class="rustic-unlock-tag achievement-tag">
            <svg class="unlock-tag-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
              <path d="M6 9H18V12C18 15.3137 15.3137 18 12 18C8.68629 18 6 15.3137 6 12V9Z"/>
              <path d="M6 10H4C2.89543 10 2 10.8954 2 12C2 13.1046 2.89543 14 4 14H6"/>
              <path d="M18 10H20C21.1046 10 22 10.8954 22 12C22 13.1046 21.1046 14 20 14H18"/>
              <path d="M12 18V21"/>
              <path d="M8 21H16"/>
            </svg>
            <span>รางวัลจากการสะสมความสำเร็จ</span>
          </div>
          ${previewHtml}
          <div class="rustic-requirement-box">
            <div class="req-box-title">เงื่อนไขการปลดล็อก:</div>
            <div class="req-box-desc">${reqText}</div>
          </div>
          <button class="barn-submit-button secondary-wood-btn" id="openCabinetFromModalBtn" style="margin-bottom:4px; width:100%;">
            เปิดตู้เหรียญรางวัลความสำเร็จ
          </button>
        </div>
      `;
    }

    actionContent.innerHTML = detailHtml;
    actionModal.classList.add("active");

    const confirmBtn = document.getElementById("confirmPurchaseBtn");
    if (confirmBtn) {
      confirmBtn.addEventListener("click", () => {
        alert(`จำลองการสั่งซื้อสำเร็จ! ปลดล็อก ${item.title} ถาวรเรียบร้อยแล้ว`);
        if (item.btnElement) {
          item.btnElement.classList.remove("locked");
          item.btnElement.querySelector(".item-lock-icon")?.remove();
          item.btnElement.click();
        }
        if (item.swatchElement) {
          item.swatchElement.classList.remove("locked");
          item.swatchElement.querySelector(".palette-lock-badge")?.remove();
          item.swatchElement.click();
        }
        actionModal.classList.remove("active");
      });
    }

    const openCabinetBtn = document.getElementById("openCabinetFromModalBtn");
    if (openCabinetBtn) {
      openCabinetBtn.addEventListener("click", () => {
        actionModal.classList.remove("active");
        setTimeout(() => {
          const cabinetModal = document.getElementById("cabinetModalBackdrop");
          if (cabinetModal) cabinetModal.classList.add("active");
        }, 200);
      });
    }
  }

  if (actionModal) {
    actionModal.addEventListener("click", (e) => {
      if (e.target === actionModal) actionModal.classList.remove("active");
    });
  }

  // Theme Pill Click
  document.querySelectorAll(".theme-capsule-btn[data-theme]").forEach(btn => {
    btn.addEventListener("click", () => {
      if (btn.classList.contains("locked")) {
        const themeId = btn.getAttribute("data-theme");
        const unlockType = btn.getAttribute("data-unlock");
        const price = btn.getAttribute("data-price") || "19";
        const themeNames = {
          hamster: "ธีมแฮมสเตอร์",
          dog: "ธีมเจ้าหมา"
        };
        showUnlockModal({
          title: themeNames[themeId] || "ธีมพิเศษ",
          type: "theme",
          unlockType: unlockType,
          price: price,
          themeId: themeId,
          btnElement: btn,
          req: btn.getAttribute("data-req")
        });
        return;
      }
      document.querySelectorAll(".theme-capsule-btn[data-theme]").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");
    });
  });

  // Swatch Click
  document.querySelectorAll(".swatch-capsule[data-palette]").forEach(swatch => {
    swatch.addEventListener("click", () => {
      if (swatch.classList.contains("locked")) {
        const paletteId = swatch.getAttribute("data-palette");
        const unlockType = swatch.getAttribute("data-unlock");
        const price = swatch.getAttribute("data-price") || "9";
        const paletteNames = {
          forest: "ชุดสีป่าสน",
          lemon: "ชุดสีเลมอน",
          lavender: "ชุดสีลาเวนเดอร์",
          midnight: "ชุดสีรัตติกาล",
          sakura: "ชุดสีซากุระ",
          matcha: "ชุดสีมัทฉะ",
          sunset: "ชุดสีอาทิตย์อัสดง",
          frosty_ocean: "ชุดสีไอเย็นสายน้ำทะเล",
          sweet_lavender: "ชุดสีละมุนชมพูม่วง"
        };
        showUnlockModal({
          title: paletteNames[paletteId] || "ชุดสีพิเศษ",
          type: "palette",
          unlockType: unlockType,
          price: price,
          paletteId: paletteId,
          swatchElement: swatch,
          req: swatch.getAttribute("data-req")
        });
        return;
      }
      document.querySelectorAll(".swatch-capsule[data-palette]").forEach(s => s.classList.remove("active"));
      swatch.classList.add("active");
    });
  });

  // 3. Barn Door Membership Accordion
  const barnBox = document.getElementById("barnDoorAccordion");
  const barnToggleBtn = document.getElementById("barnDoorToggleBtn");
  const barnCloseBtn = document.getElementById("barnDoorCloseBtn");
  const barnIndicator = document.getElementById("barnDoorIndicator");

  function toggleBarn(forceClose = false) {
    if (forceClose || barnBox.classList.contains("open")) {
      barnBox.classList.remove("open");
      barnIndicator.innerHTML = "เปิดดู &#9662;";
    } else {
      barnBox.classList.add("open");
      barnIndicator.innerHTML = "ซ่อน &#9652;";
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

  // 4. Action Modal for Name / Birthday / Avatar
  function openActionModal(title, html) {
    if (!actionModal || !actionTitle || !actionContent) return;
    actionTitle.textContent = title;
    actionContent.innerHTML = html;
    actionModal.classList.add("active");
  }
  function closeActionModal() {
    if (actionModal) actionModal.classList.remove("active");
  }

  // Edit Name
  document.getElementById("editNameBtn").addEventListener("click", () => {
    const cur = document.getElementById("profileDisplayName").textContent;
    openActionModal("แก้ไขชื่อผู้ใช้", `
      <input type="text" id="nameInputBox" value="${cur}" style="width:100%; padding:12px; font-size:15px; font-weight:800; border:2.5px solid #452E1E; border-radius:14px; background:#FAF5E8; margin-bottom:14px;">
      <button class="barn-submit-button" onclick="saveName()">บันทึก</button>
    `);
  });

  // 5. Birthday Picker: Interactive Cupertino 3-Column Scroll Wheel (วัน, เดือน, ปี พ.ศ.)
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

  // Populate Month Column (12 Thai Months)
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

  // Populate Year Column (พ.ศ. 2510 - 2570)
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

  function updateWheelSelection(col, val) {
    col.querySelectorAll(".wheel-item").forEach(item => {
      if (parseInt(item.dataset.val) === val) {
        item.classList.add("selected");
        item.scrollIntoView({ behavior: "smooth", block: "center" });
      } else {
        item.classList.remove("selected");
      }
    });
  }

  // Birthday Click Opens Wheel Modal
  document.getElementById("birthdayBtn").addEventListener("click", () => {
    wheelModal.classList.add("active");
    setTimeout(() => {
      updateWheelSelection(wheelColDay, selectedDay);
      updateWheelSelection(wheelColMonth, selectedMonthIndex);
      updateWheelSelection(wheelColYear, selectedYearBE);
    }, 50);
  });

  // Cancel & Confirm
  wheelCancelBtn.addEventListener("click", () => wheelModal.classList.remove("active"));
  wheelConfirmBtn.addEventListener("click", () => {
    document.getElementById("birthdayText").textContent = `${selectedDay} ${thaiMonths[selectedMonthIndex]} ${selectedYearBE}`;
    wheelModal.classList.remove("active");
  });
  wheelModal.addEventListener("click", (e) => {
    if (e.target === wheelModal) wheelModal.classList.remove("active");
  });
  // Avatar Picker
  document.getElementById("avatarBtn").addEventListener("click", () => {
    openActionModal("เลือกรูปโปรไฟล์", `
      <div style="display:flex; justify-content:center; gap:16px; margin-bottom:18px;">
        <img src="assets/svg/avatar_cat.svg" style="width:68px; height:68px; border:3px solid #452E1E; border-radius:20px; background:#FAF5E8; cursor:pointer;" onclick="selectAvatar('assets/svg/avatar_cat.svg')">
      </div>
      <button class="barn-submit-button" onclick="alert('จำลอง: เลือกรูปจากโทรศัพท์ของคุณ'); closeActionModal();">อัปโหลดจากเครื่อง</button>
      <button class="barn-close-button" onclick="closeActionModal()" style="margin-top:8px;">ยกเลิก</button>
    `);
  });

  // Global Helpers
  window.closeActionModal = closeActionModal;
  window.saveName = () => {
    const val = document.getElementById("nameInputBox").value.trim();
    if (val) document.getElementById("profileDisplayName").textContent = val;
    closeActionModal();
  };
  window.selectAvatar = (src) => {
    document.getElementById("avatarDisplay").src = src;
    closeActionModal();
  };
  document.getElementById("backBtn").addEventListener("click", () => {
    alert("ย้อนกลับหน้าหลัก Master Activity");
  });
});
