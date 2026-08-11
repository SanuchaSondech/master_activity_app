/**
 * Master Activity - Cozy Calendar SVG Factory V7.0
 * Produces clean, self-contained SVG calendar icons for shelf placement.
 */

function createCalendarItemSVG(options = {}) {
  const {
    hasStand = true,
    styleType = 'desk',
    headerColor = '#F6A68A',
    iconEmoji = '🐾',
    bodyColor = '#FFFFFF'
  } = options;

  // Legs SVG (Cute compact wooden legs under calendar body)
  const legsSvg = hasStand ? `
    <!-- Cute Wooden Legs -->
    <path d="M 14 42 L 8 56 Q 7 59 12 59 L 18 59 L 22 44 Z" fill="#B08052" stroke="#594A42" stroke-width="2" stroke-linejoin="round"/>
    <path d="M 38 42 L 44 56 Q 45 59 40 59 L 34 59 L 30 44 Z" fill="#B08052" stroke="#594A42" stroke-width="2" stroke-linejoin="round"/>
  ` : '';

  // Top rings or hanger hole
  const topDetailSvg = (styleType === 'desk') ? `
    <!-- Spiral Rings -->
    <circle cx="12" cy="4" r="2.5" fill="#FFF1C5" stroke="#594A42" stroke-width="1.5"/>
    <circle cx="26" cy="4" r="2.5" fill="#FFF1C5" stroke="#594A42" stroke-width="1.5"/>
    <circle cx="40" cy="4" r="2.5" fill="#FFF1C5" stroke="#594A42" stroke-width="1.5"/>
  ` : `
    <!-- Hanger Hole -->
    <circle cx="26" cy="10" r="2.5" fill="#FFFFFF" stroke="#594A42" stroke-width="1.5"/>
  `;

  return `
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 52 60" width="100%" height="100%" fill="none">
      ${legsSvg}
      
      <!-- Calendar Card Body -->
      <rect x="2" y="4" width="48" height="44" rx="10" fill="${bodyColor}" stroke="#594A42" stroke-width="2.5"/>
      
      <!-- Top Banner -->
      <path d="M 2 14 Q 2 4 12 4 L 40 4 Q 50 4 50 14 L 50 18 L 2 18 Z" fill="${headerColor}" stroke="#594A42" stroke-width="2.5"/>
      
      ${topDetailSvg}
      
      <!-- Emoji Icon -->
      <text x="26" y="33" font-size="18" text-anchor="middle" dominant-baseline="central">${iconEmoji}</text>
    </svg>
  `;
}
