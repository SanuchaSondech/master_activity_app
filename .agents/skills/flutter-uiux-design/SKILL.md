---
name: flutter-uiux-design
description: >-
  Expert Flutter UI/UX Design and Micro-Interactions System. Use for designing beautiful,
  cozy, modern mobile interfaces with rich tactile animations, gesture interactions (Tap, Long Press, Pan),
  color harmonies, zero-scroll viewport layouts, and delightful design systems.
---

# Flutter UI/UX Design & Micro-Interactions Skill

This skill provides comprehensive guidelines, architectural patterns, and aesthetic principles for building state-of-the-art Flutter mobile interfaces with cozy aesthetics, fluid 60fps micro-animations, and intuitive gesture-driven UX.

---

## 🎨 1. Core Visual Aesthetics & Design System

### 1.1 Color Harmony & Cozy Palettes
* **Warm Off-White Paper Backgrounds**: Use `#FFFDF7` or `#FAF6EE` instead of stark pure white `#FFFFFF` for a soft, readable, eye-friendly aesthetic.
* **Curated Primary & Secondary Accents**:
  * **Primary (Terracotta / Warm Coral)**: `#E07A5F` — energetic, friendly, focused.
  * **Secondary (Sage Green)**: `#81B29A` — calming, natural, balanced.
  * **Warm Gold / Ochre**: `#F4A261` — highlights and badges.
  * **Charcoal Slate (Typography)**: `#3D405B` / `#2B2D42` — high contrast without harshness of `#000000`.
* **Pastel Tints for Focus & States**: Use `color.withValues(alpha: 0.12 - 0.18)` for badges and container backgrounds to create depth without visual clutter.

### 1.2 Typography & Spacing Rhythm
* **Font Choice**: Use clean modern Thai & English fonts (e.g. `Prompt`, `Inter`, `Outfit`).
* **8pt Spacing Grid**: `4px` (tight), `8px` (standard), `12px` (content), `16px` (container padding), `24px` (section gaps).
* **Border Radii**: Cards (`16px - 20px`), Modals (`24px - 28px`), Badges/Pills (`6px - 10px`).

---

## 🕹️ 2. Gesture-Driven UX & Interaction Mode States

Every interactive component should support clear, distinct behaviors across the 3 core gesture states:

### 2.1 Mode State Architecture
1. **Normal State (ปกติ)**: Clean, resting layout displaying essential summary data.
2. **Tap State (แตะ)**: Quick actions, item selection/focus, or view expansions (`AnimatedSize`, `AnimatedCrossFade`).
3. **Long Press State (แตะค้าง)**: Deep actions, edit modes, detail cards, or in-place watercolor/ink bloom reveals.

### 2.2 Tactile Micro-Animations
* **Squish & Spring Bounce**:
  ```dart
  AnimatedScale(
    scale: isPressed ? 0.94 : 1.0,
    duration: const Duration(milliseconds: 120),
    curve: Curves.easeOutBack,
    child: child,
  )
  ```
* **Watercolor / Ink Radial Bloom**:
  * Use `CustomPainter` with `RadialGradient` expanding from the tapped cell's center `Offset` across the card frame before in-place transition.

---

## 📱 3. Zero-Scroll Viewport Layout Pattern (Single-Screen Fit)

Avoid unnecessary vertical page scrolling by using dynamic in-place layout transitions:
* **Compact Mode**: Shelf (Top) + Calendar Matrix (Middle) + Summary Details (Bottom) fit 100% of the viewport height.
* **Expanded Mode**: On tap, the top shelf animatedly collapses to `height: 0` (`AnimatedCrossFade`), while the bottom section expands to fill remaining space with internal smooth scrolling (`Expanded(child: ListView(...))`).

---

## 🛑 4. Accessibility & Polish Checklist
- [x] No RenderFlex overflow under any screen height.
- [x] High contrast text against all badge backgrounds.
- [x] Smooth GPU-accelerated transitions (0 dropped frames).
- [x] Haptic touch response and visual feedback on all tap targets.
