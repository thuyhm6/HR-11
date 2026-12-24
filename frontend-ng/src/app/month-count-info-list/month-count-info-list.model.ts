/** Tương ứng MonthCountInfoDto.java - 1 dòng thống kê / 1 tháng. */
export interface MonthCountInfoDto {
  month: number;
  joinCount: number;
  leaveCount: number;
  /** null nếu tháng chưa tới */
  startCount: number | null;
  /** null nếu tháng chưa tới */
  endCount: number | null;
}

/** Tương ứng MonthCountInfoEmpDto.java - nhân viên trong danh sách chi tiết. */
export interface MonthCountInfoEmpDto {
  empId: string;
  localName: string;
  deptName: string;
  postFamilyName: string;
  postGradeName: string;
  empTypeName: string;
  sexName: string;
  dateStarted: string;
  dateLeft: string;
  empOfficeName: string;
}

/** JOIN = vào làm, LEAVE = nghỉ việc, END = đang làm việc tại cuối kỳ */
export type MonthCountType = 'JOIN' | 'LEAVE' | 'END';

export interface MonthCountSearchParams {
  year: number;
  deptNos: string;
  postFamily: string;
  empTypeCode: string;
}

export interface MonthCountEmpSearchParams extends MonthCountSearchParams {
  /** 1..12; null = cả năm */
  month: number | null;
  type: MonthCountType;
}
