export type ImportApplyType = 'ot' | 'leave';

/** 1 dòng bảng tạm import - gộp ArOvertimeImportTempDto (ot) và EssLeaveApplyImportTempDto (leave). Ngày dạng 'yyyy-MM-dd'. */
export interface ImportApplyTempRow {
  /** Chỉ số dòng Excel tính từ 0. */
  lineId: string | null;
  empId: string | null;
  applyName: string | null;
  deptName: string | null;
  uploadErrorMsg: string | null;
  resultFlag: string | null;
  uploadBy: string | null;
  uploadDate: string | null;
  // Tăng ca
  applyOtDate?: string | null;
  otFromTime?: string | null;
  otToTime?: string | null;
  otApplyHour?: string | null;
  otTotalMonth?: string | null;
  otLimit?: string | null;
  deductYn?: string | null;
  specialYn?: string | null;
  offsetYn?: string | null;
  applyOtRemark?: string | null;
  // Nghỉ phép
  leaveTypeName?: string | null;
  leaveFromDate?: string | null;
  leaveFromTime?: string | null;
  leaveToDate?: string | null;
  leaveToTime?: string | null;
  applyLength?: string | null;
  leaveReason?: string | null;
}

/** Thông tin lần upload gần nhất do trang xin phép truyền sang. */
export interface ImportApplyContext {
  /** Lỗi đọc file / lỗi kiểm tra hệ thống - các dòng này không có trong bảng tạm. */
  fileErrors: string[];
  sourceTabPath: string;
  /** Gọi sau khi lưu thành công để trang nguồn tải lại danh sách. */
  onSaved: () => void;
}

export interface ImportApplySaveResult {
  success: boolean;
  message?: string;
  error?: string;
}
