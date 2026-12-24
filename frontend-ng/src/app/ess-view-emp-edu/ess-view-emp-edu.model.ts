/** Nhân viên đang đăng nhập (EssEmpEduDto.Employee). */
export interface EssEmpEduEmployee {
  empId: string | null;
  localName: string | null;
  deptName: string | null;
  positionName: string | null;
}

/** 1 khóa/lớp đào tạo của nhân viên (EssEmpEduDto.Training). */
export interface EssEmpEduTraining {
  basicNo: string;
  courseNumber: string | null;
  courseName: string | null;
  trainDiffName: string | null;
  trainTypeName: string | null;
  trainFormName: string | null;
  trainAddress: string | null;
  impleStartDate: string | null; // DD/MM/YYYY
  impleEndDate: string | null;   // DD/MM/YYYY
  impleClassHour: string | null;
  impleClassUnit: string | null; // 2 = Tiếng, 1 = Ngày, 0 = Tháng
  periodTime: string | null;
  evaResult: string | null;
}

export interface EssEmpEduResponse {
  employee: EssEmpEduEmployee | null;
  data: EssEmpEduTraining[];
}
