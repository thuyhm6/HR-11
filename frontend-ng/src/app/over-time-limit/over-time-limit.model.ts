/** Tương ứng ArOverTimeLimitDto.java - 1 dòng của bảng Giới hạn tăng ca. */
export interface OverTimeLimitRow {
  personId: string;
  empId: string;
  localName: string;
  deptName: string;
  /** '1' = khóa 40 giờ, '0' = không khóa. */
  otLimit: string | null;
  /** '1' = khóa 300 giờ, '0' = không khóa. */
  otLimit100: string | null;
  otTotal: number | null;
  otTotalMonth: number | null;
  weekdayOtTotal: number | null;
  weekendOtTotal: number | null;
  holidayOtTotal: number | null;
  updatedOtLimitById: string | null;
  updatedOtLimitByName: string | null;
  updateOtLimitDate: string | null;
}

/** Tương ứng ArOverTimeLimitSearchDto.java. */
export interface OverTimeLimitSearch {
  keyword: string;
  deptNos: string;
  otLimit: string;
  otLimit100: string;
  postFamily: string;
  otTotalMonth: number | null;
}

/** Tương ứng ArOverTimeLimitSaveDto.java - dùng cho Lưu (personId) và Import Excel (empId). */
export interface OverTimeLimitSaveItem {
  personId?: string;
  empId?: string;
  otLimit: string | null;
  otLimit100: string | null;
  rowNo?: number;
}

export interface OverTimeLimitImportResult {
  success: boolean;
  updated: number;
  /** Mỗi phần tử dạng "rowNo|CODE|empId" - CODE: EMPTY_EMP, INVALID_FLAG, NOT_FOUND. */
  errors: string[];
}

export interface OverTimeLimitCodeItem {
  codeNo: string;
  codeName: string;
}

export interface OverTimeLimitDeptNode {
  id: string;
  text: string;
  parent: string;
}
