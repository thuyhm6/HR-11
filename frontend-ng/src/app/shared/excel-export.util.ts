/**
 * Tiện ích dùng chung khi xuất Excel (SheetJS) phía client.
 */

/**
 * Số dòng tối đa khi xuất Excel ở trang phân trang server-side: gọi lại API danh sách với start=0, length=EXPORT_MAX_ROWS
 * để lấy dữ liệu của mọi trang (giới hạn 1 sheet .xlsx là 1.048.576 dòng).
 */
export const EXPORT_MAX_ROWS = 1_000_000;

/** Tên field chứa mã nhân viên trong các cấu hình cột động (`{ field: 'empId', ... }`). */
const EMP_ID_FIELDS = new Set(['empId', 'empid', 'EMPID', 'EMP_ID', 'stuEmpId', 'teaEmpId']);

/**
 * Chuyển mã nhân viên sang kiểu number để Excel lưu ô dạng số (không còn cảnh báo "Number stored as text").
 * Chỉ chuyển khi giá trị toàn chữ số và không có số 0 ở đầu (tránh mất số 0) và nằm trong phạm vi số nguyên an toàn;
 * các trường hợp còn lại (mã có chữ, rỗng, null...) giữ nguyên.
 */
export function empIdCell<T>(value: T): T | number {
  if (value === null || value === undefined) return value;
  if (typeof value === 'number') return value;
  const s = String(value).trim();
  if (!/^[1-9]\d*$/.test(s)) return value;
  const n = Number(s);
  return Number.isSafeInteger(n) ? n : value;
}

/** Giá trị ô theo field của cột động: field mã nhân viên thì chuyển sang number, field khác giữ nguyên. */
export function exportCell<T>(field: string, value: T): T | number {
  return EMP_ID_FIELDS.has(field) ? empIdCell(value) : value;
}
