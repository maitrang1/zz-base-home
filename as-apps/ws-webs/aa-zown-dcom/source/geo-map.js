// geo-map.js
// CF-IPCountry (ISO 3166-1 alpha-2) → lang code
// Covers top 80+ countries by internet traffic
// NOTE: some entries map to langs not yet in SUPPORTED (kk az ka hy lt lv et af yo sw am)
// — harmless: the worker skips them (falls through to Accept-Language); kept for future langs

export const GEO_MAP = {
  // East Asia
  CN: 'zh', TW: 'zh-TW', HK: 'zh-TW', MO: 'zh-TW',
  JP: 'ja',
  KR: 'ko',

  // Southeast Asia
  VN: 'vi',
  TH: 'th',
  ID: 'id',
  MY: 'ms',
  PH: 'tl',
  SG: 'ms',

  // South Asia
  IN: 'hi',
  BD: 'bn',
  PK: 'ur',
  LK: 'ta',
  NP: 'hi',

  // Middle East / Arabic
  SA: 'ar', AE: 'ar', EG: 'ar', IQ: 'ar', SY: 'ar',
  JO: 'ar', KW: 'ar', QA: 'ar', BH: 'ar', OM: 'ar',
  LB: 'ar', LY: 'ar', TN: 'ar', DZ: 'ar', MA: 'ar',
  SD: 'ar', YE: 'ar',

  // Persian
  IR: 'fa', AF: 'fa',

  // Hebrew
  IL: 'he',

  // Urdu
  // PK already mapped above

  // Turkish
  TR: 'tr',

  // Russian / CIS
  RU: 'ru', BY: 'ru', KG: 'ru',
  UA: 'uk',
  KZ: 'kk',
  AZ: 'az',
  GE: 'ka',
  AM: 'hy',

  // Europe — West
  DE: 'de', AT: 'de', CH: 'de', LI: 'de',
  FR: 'fr', BE: 'fr', LU: 'fr', MC: 'fr',
  IT: 'it', SM: 'it', VA: 'it',
  ES: 'es', MX: 'es', AR: 'es', CO: 'es', CL: 'es',
             PE: 'es', VE: 'es', EC: 'es', GT: 'es',
             CU: 'es', BO: 'es', DO: 'es', HN: 'es',
             PY: 'es', SV: 'es', NI: 'es', CR: 'es',
             PA: 'es', UY: 'es',
  PT: 'pt-PT',
  BR: 'pt',
  NL: 'nl',
  SE: 'sv',
  NO: 'no',
  DK: 'da',
  FI: 'fi',
  GR: 'el',
  CY: 'el',

  // Europe — East
  PL: 'pl',
  CZ: 'cs',
  SK: 'sk',
  HU: 'hu',
  RO: 'ro',
  BG: 'bg',
  RS: 'sr',
  HR: 'hr',
  SI: 'hr', // Slovenian not supported; Croatian closest supported Slavic
  BA: 'sr',
  LT: 'lt',
  LV: 'lv',
  EE: 'et',

  // Iberian regional
  // CA (Catalan) — no country maps cleanly; fallback to es

  // Africa
  ZA: 'af',
  NG: 'yo',  // largest group; en also valid
  KE: 'sw', TZ: 'sw', UG: 'sw',
  ET: 'am',
  GH: 'en',  // English dominant

  // English-speaking (fallback)
  US: 'en', GB: 'en', CA: 'en', AU: 'en', NZ: 'en',
  IE: 'en', ZW: 'en', ZM: 'en',
};
