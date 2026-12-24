/** Một dòng kết quả popup tìm nhân viên - GET /hrm/empPicker/api/search (EmpPickerDto). */
export interface EmpPickerRow {
  personId: string;
  empId: string;
  localName: string;
  deptNo: string;
  deptName: string;
  positionName: string;
  empOffice: string;
  empOfficeName: string;
}

export interface EmpPickerSearchParams {
  keyword?: string | null;
  deptNo?: string | null;
  empOffice?: string | null;
  includeAdmin?: boolean;
}

/** GET /ar/attendanceSettings/api/arSupervisor/departments - cây phòng ban toàn công ty. */
export interface EmpPickerDeptNode {
  id: string;
  text: string;
  parent: string;
}

/** GET /sys/api/getCode/list?parentCodeNo=15118 - Trạng thái làm việc (EMP_OFFICE). */
export interface EmpPickerCodeItem {
  codeNo: string;
  codeName: string;
}
