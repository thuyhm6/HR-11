/** Tương ứng HrSpecialMatter.java (ngày dạng yyyy-MM-dd). */
export interface HrSpecialMatterDto {
  specialNo: string;
  personId: string;
  empId: string;
  localName: string;
  deptName: string | null;
  postGradeName: string | null;
  inforDisCode: string | null;
  inforDisName: string | null;
  startDate: string | null;
  endDate: string | null;
  noOtDate: string | null;
  specialContent: string | null;
  otFlag: number | null;
  updatedByName: string | null;
  updateDate: string | null;
}

export interface HrSpecialMatterSavePayload {
  personId: string;
  specialNo?: string;
  inforDisCode: string | null;
  startDate: string | null;
  endDate: string | null;
  otFlag: number;
  specialContent: string | null;
}

/** Tương ứng HrSpecialMatterSearch.java - khoảng ngày lọc theo NGÀY KẾT THÚC. */
export interface TempEmpSearch {
  keyword: string | null;
  deptNo: string | null;
  inforDisCode: string | null;
  endDateFrom: string | null;
  endDateTo: string | null;
}

export interface TempEmpPage {
  recordsFiltered: number;
  data: HrSpecialMatterDto[];
  error?: string | null;
}

/** GET /sys/api/getCode/list */
export interface CodeItem {
  codeNo: string;
  codeName: string;
}
