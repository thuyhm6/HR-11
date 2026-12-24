/** Tương ứng với EssSickLeaveProofConfirmDto.java (1 đơn nghỉ ốm cần xác nhận nộp giấy khám bệnh). */
export interface SickLeaveProofRow {
  applyNo: string;
  applyTime: string;
  personId: string;
  dayHours: string;
  leaveFromTime: string;
  leaveToTime: string;
  overDay: string;
  overHour: string;
  leaveReason: string;
  leaveTypeCode: string;
  leaveTypeCodeName: string;
  applyLength: string;
  confirmFlag: string;
  createdBy: string;
  createdName: string;
  localName: string;
  deptNo: string;
  empId: string;
  deptName: string;
  postGradeName: string;
  postFamilyName: string;
  confirmBy: string;
  /** '1' = đã nộp; '0'/null = chưa nộp. */
  proofYn: string | null;
}

/** 1 dòng trong bảng - bọc thêm state chọn dòng ở client. */
export interface SickLeaveProofUiRow extends SickLeaveProofRow {
  selected: boolean;
}

export interface SickLeaveProofSearchParams {
  deptNo: string;
  keyword: string;
  startDate: string;
  endDate: string;
  empTypeCode: string;
  proofYn: string;
  draw: number;
  start: number;
  length: number;
}

/** Tương ứng với DataTablesResponse<T> phía backend. */
export interface DataTablesResponse<T> {
  draw: number;
  recordsTotal: number;
  recordsFiltered: number;
  data: T[];
  error?: string;
}

export interface ConfirmResult {
  success: boolean;
  count?: number;
  error?: string;
}

/** Response GET /sys/api/getCode/list?parentCodeNo=... */
export interface CodeItem {
  codeNo: string;
  codeName: string;
}

/** Response GET /ar/attendanceSettings/api/arSupervisor/authorized-departments (danh sách phẳng). */
export interface AuthDeptNode {
  id: string;
  text: string;
  parent: string;
}
