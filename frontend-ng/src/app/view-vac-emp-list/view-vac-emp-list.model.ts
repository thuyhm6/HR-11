/** Tương ứng ArVacEmpDto.java - 1 dòng phép năm (AR_VAC_EMP) của nhân viên trong năm phép VAC_ID. */
export interface VacEmpRow {
  vacationNo: string;
  personId: string;
  empId: string;
  localName: string;
  deptName: string;
  postGradeName: string;
  dateStarted: string;
  strtDate: string;
  endDate: string;
  /** Còn lại năm ngoái. */
  lastYearVac: number | null;
  /** Phép năm được tạo. */
  totVacCnt: number | null;
  /** Phép đặc biệt - sửa được trên lưới. */
  addVac: number | null;
  /** Số phép đã dùng nhập tay - cộng vào "Đã nghỉ". */
  useVacCnt: number | null;
  /** Đã nghỉ (CONFIRM) cả kỳ phép. */
  useVac: number | null;
  /** Chờ duyệt (AFFIRM) cả kỳ phép. */
  affirmUseVac: number | null;
  useVac1: number | null;
  useVac2: number | null;
  useVac3: number | null;
  useVac4: number | null;
  useVac5: number | null;
  useVac6: number | null;
  useVac7: number | null;
  useVac8: number | null;
  useVac9: number | null;
  useVac10: number | null;
  useVac11: number | null;
  useVac12: number | null;
  remark: string | null;
  updateDate: string | null;
  updatedBy: string | null;
}

/** Tham số GET /ar/attendanceSettings/api/vacEmp/list (seach_* bản gốc). */
export interface VacEmpSearchParams {
  keyword: string;
  year: string;
  deptNo: string;
  sonFlag: string;
  empOffice: string;
  postGradeNo: string;
}

/** Body POST /ar/attendanceSettings/api/vacEmp/save. */
export interface VacEmpSaveItem {
  vacationNo: string;
  addVac: number | null;
  remark: string | null;
}

/** Response chung của API lưu / thanh toán. */
export interface ApiResult {
  success?: boolean;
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

/** Kế hoạch trả lương - GET /pa/workManagement/api/paySchedule (PaPayScheduleDto). */
export interface PayScheduleOption {
  payScheduleNo: string;
  payDate: string;
  salaryDistinName: string;
}
