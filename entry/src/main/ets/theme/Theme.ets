export interface ThemeTokens {
  isDark: boolean;
  canvas: string;
  surface: string;
  subtle: string;
  hairline: string;
  hairlineStrong: string;
  text1: string;
  text2: string;
  text3: string;
  brand: string;
  brandInk: string;
  brandSoft: string;
  brandOnSolid: string;
  clothSoft: string;
  clothInk: string;
  subSoft: string;
  subInk: string;
  freshSoft: string;
  freshInk: string;
  warnSoft: string;
  warnInk: string;
  dangerSoft: string;
  dangerInk: string;
}

export const LIGHT_THEME: ThemeTokens = {
  isDark: false,
  canvas: '#F8F4EE',
  surface: '#FFFFFF',
  subtle: '#F0EAE1',
  hairline: '#E6DDD1',
  hairlineStrong: '#D8CCBD',
  text1: '#231F1B',
  text2: '#635A51',
  text3: '#7A7066',
  brand: '#C56231',
  brandInk: '#9E4B22',
  brandSoft: '#F8E7DC',
  brandOnSolid: '#FFFFFF',
  clothSoft: '#F6E7DD',
  clothInk: '#9C4E26',
  subSoft: '#EDE8F8',
  subInk: '#59429B',
  freshSoft: '#E3F2E9',
  freshInk: '#256B45',
  warnSoft: '#FAECD4',
  warnInk: '#8A5608',
  dangerSoft: '#FCE3DF',
  dangerInk: '#A83226'
};

export const DARK_THEME: ThemeTokens = {
  isDark: true,
  canvas: '#161513',
  surface: '#211F1C',
  subtle: '#2B2824',
  hairline: '#332F2A',
  hairlineStrong: '#443F38',
  text1: '#F3EEE7',
  text2: '#B5ABA0',
  text3: '#8C8379',
  brand: '#E89268',
  brandInk: '#F0A884',
  brandSoft: '#3A2820',
  brandOnSolid: '#161513',
  clothSoft: '#3A2921',
  clothInk: '#F0A884',
  subSoft: '#2E2740',
  subInk: '#C4B3F5',
  freshSoft: '#1E3328',
  freshInk: '#8FD6AC',
  warnSoft: '#382C18',
  warnInk: '#F2C16B',
  dangerSoft: '#3B2220',
  dangerInk: '#F59A90'
};

export function getTheme(isDark: boolean): ThemeTokens {
  return isDark ? DARK_THEME : LIGHT_THEME;
}
