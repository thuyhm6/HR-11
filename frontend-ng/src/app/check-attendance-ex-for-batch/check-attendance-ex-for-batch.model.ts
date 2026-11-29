/** Tương ứng với EssCheckAttendanceExDto.java - đơn xác nhận chấm công bất thường (ESS_CARD_APPLY_TB)
 *  của nhân viên cấp dưới (viewCheckAttencetanceExForBatchList dự án Hanwha_HTSV). */
export interface CheckAttendanceExRow {
  applyNo: string;
  seq: string | null;
  personId: string;
  empId: string;
  localName: string;
  deptNo: string;
  deptName: string;
  applyReason: string | null;
  hrComment: string | null;
  /** dd/MM/yyyy */
  arDateStr: string;
  shiftName: string | null;
  applyTime: string | null;
  affirmFlag: string;
  affirmFlagName: string | null;
  confirmFlag: string | null;
  inTime: string | null;
  outTime: string | null;
  fromTime: string | null;
  toTime: string | null;
  workHour: string | null;
  itemNo: string;
  itemName: string | null;
  shiftStartTime: string | null;
  shiftEndTime: string | null;
  inDoorTime: string | null;
  outDoorTime: string | null;
}

export interface CheckAttendanceExSearchParams {
  keyword: string;
  deptNos: string;
  /** dd/MM/yyyy */
  fromDate: string;
  /** dd/MM/yyyy */
  toDate: string;
  affirmFlag: string;
}

/** Response POST /api/checkAttendanceEx/cancel */
export interface CancelResult {
  success?: boolean;
  count?: number;
  message?: string;
  error?: string;
}

/** Tương ứng với response GET /sys/api/getCode/list?parentCodeNo=... */
export interface CodeItem {
  codeNo: string;
  codeName: string;
  description: string;
  codeId: string;
}

/** Tương ứng với response GET /ar/attendanceSettings/api/arSupervisor/authorized-departments (danh sách phẳng). */
export interface AuthDeptNode {
  id: string;
  text: string;
  parent: string;
}
