/** Chuyển đổi giữa Date (nz-date-picker) và chuỗi ngày ISO yyyy-MM-dd (LocalDate ở backend), không lệch múi giờ. */

const pad = (n: number) => String(n).padStart(2, '0');

export function toIsoDate(d: Date | null | undefined): string | null {
  return d ? `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}` : null;
}

export function fromIsoDate(s: string | null | undefined): Date | null {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(s ?? '');
  return m ? new Date(+m[1], +m[2] - 1, +m[3]) : null;
}

/** yyyy-MM-dd[THH:mm:ss] -> dd/MM/yyyy[ HH:mm:ss] */
export function isoToDisplay(s: string | null | undefined): string {
  const m = /^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}:\d{2})(:\d{2})?)?/.exec(s ?? '');
  if (!m) return s ?? '';
  return `${m[3]}/${m[2]}/${m[1]}` + (m[4] ? ` ${m[4]}${m[5] ?? ':00'}` : '');
}
