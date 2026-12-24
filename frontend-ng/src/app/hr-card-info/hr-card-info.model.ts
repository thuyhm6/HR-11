/** Điều kiện tìm kiếm - tương ứng HrCardInfoDto.SearchCriteria (ngày dạng dd/MM/yyyy). */
export interface HrCardSearchCriteria {
  keyword: string;
  startDateJoin: string;
  endDateJoin: string;
  startDateLeft: string;
  endDateLeft: string;
  deptNo: string;
  sonFlag: boolean;
  empOffices: string[];
  gradeNos: string[];
  empTypeCodes: string[];
}

/** Dòng danh sách nhân viên - HrCardInfoDto.Employee. */
export interface HrCardEmployeeDto {
  personId: string;
  empId: string;
  localName: string;
  deptName: string | null;
  postGradeNoName: string | null;
  dutyNoName: string | null;
  dateStarted: string | null;
  statusCodeName: string | null;
  empOfficeName: string | null;
}

/** Thông tin cơ bản trên thẻ - HrCardInfoDto.Base (ngày đã format dd/MM/yyyy ở SQL). */
export interface HrCardBaseDto {
  personId: string;
  empId: string;
  localName: string;
  englishName: string | null;
  deptName: string | null;
  postGradeName: string | null;
  positionNoName: string | null;
  empOffice: string | null;
  costCenter: string | null;
  gender: string | null;
  nationName: string | null;
  personEmail: string | null;
  eaglemId: string | null;
  companyEmail: string | null;
  mainBusiness: string | null;
  dateGroupEntry: string | null;
  dateStarted: string | null;
  dateLeft: string | null;
  photoPath: string | null;
  nationalityName: string | null;
  dob: string | null;
  regPlace: string | null;
  homePhone: string | null;
  cellphone: string | null;
  maritalStatus: string | null;
  weddingDate: string | null;
  degreeName: string | null;
  graduationDate: string | null;
  major: string | null;
  graduateSchool: string | null;
  language1: string | null;
  language2: string | null;
  currentAddress: string | null;
}

export interface HrCardEducationDto {
  startDate: string | null;
  endDate: string | null;
  degreeName: string | null;
  institutionName: string | null;
  subject: string | null;
}

export interface HrCardFamilyDto {
  famTypeName: string | null;
  famName: string | null;
  famBorndate: string | null;
  famEducation: string | null;
  famPhone: string | null;
}

export interface HrCardExperienceDto {
  startDate: string | null;
  endDate: string | null;
  cpnyName: string | null;
  deptName: string | null;
  remark: string | null;
}

export interface HrCardEvaluationDto {
  evsYear: string | null;
  month1: string | null;
  month2: string | null;
  month3: string | null;
  month4: string | null;
  month5: string | null;
  month6: string | null;
  month7: string | null;
  month8: string | null;
  month9: string | null;
  month10: string | null;
  month11: string | null;
  month12: string | null;
  ability: string | null;
}

export interface HrCardQualificationDto {
  qualName: string | null;
  qualLevel: string | null;
  qualInstitute: string | null;
  dateObtained: string | null;
  validityDate: string | null;
}

export interface HrCardTrainingDto {
  courseName: string | null;
  impleStartDate: string | null;
  impleEndDate: string | null;
  evaResult: string | null;
}

/** Quá trình nội bộ (HR_EXPERIENCE_INSIDE) - dùng cho cả "Main Business" và "Order Information". */
export interface HrCardOrderDto {
  startDate: string | null;
  transReason: string | null;
  deptName: string | null;
  mainBusiness: string | null;
  postGradeName: string | null;
  positionName: string | null;
  empOffice: string | null;
  empTypeName: string | null;
}

/** Dữ liệu 1 thẻ nhân sự - HrCardInfoDto.Card (POST /hrm/empinfo/api/hrCardInfo/cards). */
export interface HrCardDto {
  base: HrCardBaseDto;
  educations: HrCardEducationDto[];
  families: HrCardFamilyDto[];
  experiences: HrCardExperienceDto[];
  evaluations: HrCardEvaluationDto[];
  qualifications: HrCardQualificationDto[];
  trainings: HrCardTrainingDto[];
  orders: HrCardOrderDto[];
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
