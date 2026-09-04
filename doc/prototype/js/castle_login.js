/**
 * ==========================================================================
 * 🏰 STORYBOOK CASTLE AUTH LOGIC (castle_login.js)
 * Master Activity Prototype V12.4
 * Handles: Mode Switching, Peekaboo Mascot Animations, Validation & Mock Auth
 * ==========================================================================
 */

let isSignUp = false;
let isPasswordHidden = true;

/**
 * 🎛️ Mode Switcher: Login (Sunset Terracotta) vs Sign-Up (Morning Meadow Sage / Amber)
 * @param {boolean} signUpMode
 */
function changeMode(signUpMode) {
  isSignUp = signUpMode;
  
  // Toggle tab item active classes
  const tabIn = document.getElementById('tab-in');
  const tabUp = document.getElementById('tab-up');
  if (tabIn) tabIn.classList.toggle('active', !isSignUp);
  if (tabUp) tabUp.classList.toggle('active', isSignUp);
  
  // Toggle whole-canvas atmosphere
  document.body.classList.toggle('mode-signup', isSignUp);

  // Update Castle Door Action Plaque
  const doorLabel = document.getElementById('door-label');
  if (doorLabel) {
    if (isSignUp) {
      doorLabel.innerHTML = '<i class="fa-solid fa-sparkles"></i> <span>เปิดประตูสร้างบัญชีใหม่</span>';
      showToast('สลับสู่: สมัครสมาชิกใหม่ (เปลี่ยนโทนสีทั้งปราสาท)');
    } else {
      doorLabel.innerHTML = '<i class="fa-solid fa-key"></i> <span>เปิดประตูเข้าสู่ระบบ</span>';
      showToast('สลับสู่: เข้าสู่ระบบ (สีส้มคอรัลดินเผา)');
    }
  }

  // Mascot joyful ear twitch on mode change
  const cat = document.getElementById('window-cat');
  if (cat) {
    cat.style.transition = 'transform 0.25s ease';
    cat.style.transform = 'translateY(-3px)';
    setTimeout(() => {
      cat.style.transform = 'translateY(0)';
    }, 250);
  }
}

/**
 * 🐱 Mascot Peekaboo Interactions
 * When entering password, cat raises paws to cover eyes
 */
function onPassFocus() {
  if (isPasswordHidden) {
    document.body.classList.add('cat-hide-eyes');
    document.body.classList.remove('cat-peek-eyes');
  } else {
    document.body.classList.add('cat-peek-eyes');
    document.body.classList.remove('cat-hide-eyes');
  }
}

function onPassBlur() {
  document.body.classList.remove('cat-hide-eyes', 'cat-peek-eyes');
}

function onEmailFocus() {
  document.body.classList.add('cat-look-down');
}

function onEmailBlur() {
  document.body.classList.remove('cat-look-down');
}

/**
 * 👁️ Toggle Password Visibility with Mascot Peeking Reaction
 */
function togglePassEye() {
  const pass = document.getElementById('pass-in');
  const eye = document.getElementById('eye-icon');
  if (!pass || !eye) return;

  if (pass.type === 'password') {
    pass.type = 'text';
    eye.classList.replace('fa-eye', 'fa-eye-slash');
    isPasswordHidden = false;
    if (document.activeElement === pass) {
      document.body.classList.remove('cat-hide-eyes');
      document.body.classList.add('cat-peek-eyes');
    }
  } else {
    pass.type = 'password';
    eye.classList.replace('fa-eye-slash', 'fa-eye');
    isPasswordHidden = true;
    if (document.activeElement === pass) {
      document.body.classList.remove('cat-peek-eyes');
      document.body.classList.add('cat-hide-eyes');
    }
  }
}

/**
 * 🔑 Forgot Password Recovery
 */
function handleForgotPassword() {
  const emailIn = document.getElementById('email-in');
  const email = emailIn ? emailIn.value.trim() : '';

  if (!email) {
    showToast('กรุณากรอกอีเมลด้านบน เพื่อรับลิงก์รีเซ็ตรหัสผ่าน');
    if (emailIn) emailIn.focus();
  } else {
    showToast('ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ ' + email + ' แล้ว 📬');
  }
}

/**
 * 🧼 Clear Email Input
 */
function clearEmail() {
  const emailIn = document.getElementById('email-in');
  if (emailIn) {
    emailIn.value = '';
    emailIn.focus();
  }
}

/**
 * 🌐 Google Sign-In Trigger
 */
function handleGoogleSignIn() {
  showToast('กำลังเข้าสู่ระบบด้วย Google...');
  setTimeout(() => {
    showToast('ยินดีต้อนรับสู่ Master Activity');
  }, 1200);
}

/**
 * 🚪 Castle Gate Push (Form Submit)
 */
function submitDoor() {
  const emailIn = document.getElementById('email-in');
  const passIn = document.getElementById('pass-in');
  const email = emailIn ? emailIn.value.trim() : '';
  const pass = passIn ? passIn.value.trim() : '';

  if (!email || !pass) {
    showToast('กรุณากรอกอีเมลและรหัสผ่าน');
    return;
  }
  if (pass.length < 6) {
    showToast('รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร');
    return;
  }

  const doorLabel = document.getElementById('door-label');
  if (doorLabel) {
    doorLabel.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> <span>กำลังปลดสลักประตู...</span>';
  }

  setTimeout(() => {
    if (isSignUp) {
      showToast('สร้างบัญชีสำเร็จ ยินดีต้อนรับสมาชิกใหม่');
      if (doorLabel) {
        doorLabel.innerHTML = '<i class="fa-solid fa-sparkles"></i> <span>เปิดประตูสร้างบัญชีใหม่</span>';
      }
    } else {
      showToast('ประตูเปิดออกแล้ว ยินดีต้อนรับกลับบ้าน');
      if (doorLabel) {
        doorLabel.innerHTML = '<i class="fa-solid fa-key"></i> <span>เปิดประตูเข้าสู่ระบบ</span>';
      }
    }
  }, 1200);
}

/**
 * 🍞 Cozy Toast Popup
 * @param {string} msg
 */
function showToast(msg) {
  const toast = document.getElementById('toast');
  if (!toast) return;
  toast.innerText = msg;
  toast.classList.add('show');
  setTimeout(() => {
    toast.classList.remove('show');
  }, 2400);
}

