/** START_DATE / END_DATE của HR_WORK_EXPERIENCE, HR_EDUCATION là chuỗi MM/YYYY. */
const MONTH_YEAR = /^(0[1-9]|1[0-2])\/\d{4}$/;

/** Hợp lệ khi rỗng, đúng MM/YYYY, hoặc giữ nguyên giá trị cũ (dữ liệu cũ có dòng sai định dạng). */
export function isMonthYear(value: string, original?: string | null): boolean {
  return !value || value === (original ?? '') || MONTH_YEAR.test(value);
}
