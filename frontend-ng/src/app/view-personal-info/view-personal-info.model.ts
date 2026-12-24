/** Kết quả tìm nhân viên - tương ứng HrExpInsideDto (GET /hrm/empinfo/api/startpoint/employee/search). */
export interface VpiEmployee {
  personId: string;
  empId: string;
  localName: string;
  deptName: string;
  postGradeName: string;
  empOfficeName: string;
}

/** Tương ứng PersonalInfoViewDto.Info - thông tin đầu trang + thông tin cá nhân (ngày đã format DD/MM/YYYY). */
export interface VpiInfo {
  personId: string;
  empId: string;
  localName: string;
  englishName: string | null;
  deptName: string | null;
  postGradeNoName: string | null;
  mainBusinessName: string | null;
  mainBusinessDes: string | null;
  positionNoName: string | null;
  costCenterName: string | null;
  shiftNoName: string | null;
  empTypeName: string | null;
  headDepartment: string | null;
  dateStarted: string | null;
  empOfficeName: string | null;
  experience: string | null;
  workYears: number | null;
  workMonths: number | null;
  photoPath: string | null;
  idcardNo: string | null;
  idcardStartDate: string | null;
  issuingAuthority: string | null;
  cvUpdateStatusName: string | null;
  dob: string | null;
  ageYears: number | null;
  ageMonths: number | null;
  origin: string | null;
  sexName: string | null;
  degreeName: string | null;
  nationalityName: string | null;
  nationName: string | null;
  religion: string | null;
  cellphone: string | null;
  maritalStatusName: string | null;
  weddingDate: string | null;
  politicalOutlookName: string | null;
  existSingleName: string | null;
  homePhone: string | null;
  officePhone: string | null;
  residentialDistinctionName: string | null;
  singId: string | null;
  regPlace: string | null;
  emailSecond: string | null;
  email: string | null;
  armyOrNot: string | null;
  obstacleOrNot: string | null;
  /** User đăng nhập được sửa nhân viên này (hiện nút "Cập nhật"). */
  canEdit: boolean;
}

export interface VpiEmergency {
  emergencyNo: number;
  emerTypeName: string;
  emerName: string;
  emerPhone: string;
  emerPhoneSecond: string;
  emerEmail: string;
  mainLiaisonOffice: string;
  emerAddress: string;
}

export interface VpiAddress {
  addressNo: number;
  addressTypeName: string;
  effectiveStartDate: string;
  addressContent: string;
}

export interface VpiFamily {
  familyNo: number;
  famTypeName: string;
  famName: string;
  famBorndate: string;
  famPhone: string;
  famEmail: string;
  famCompanyName: string;
  famEducationName: string;
  famAddress: string;
}

export interface VpiStartPoint {
  seq: number;
  startDate: string;
  transCodeName: string;
  transResourceName: string;
  deptName: string;
  postGradeNoName: string;
  mainBusinessName: string;
  empOfficeName: string;
  empTypeName: string;
  headDepartmentName: string;
  positionNoName: string;
  costCenterName: string;
  remark: string;
}

export interface VpiExperience {
  workExperNo: number;
  cpnyName: string;
  startDate: string;
  endDate: string;
  deptName: string;
  payYear: string;
  resignReason: string;
  remark: string;
}

export interface VpiEducation {
  educNo: number;
  institutionName: string;
  degreeName: string;
  subject: string;
  startDate: string;
  endDate: string;
}

export interface VpiQualification {
  qualNo: number;
  qualName: string;
  qualLevel: string;
  dateObtained: string;
  validityDate: string;
  qualCardNo: string;
  qualInstitute: string;
}

export interface VpiLanguage {
  languageNo: number;
  languageType: string;
  combinedName: string;
  sayName: string;
  readName: string;
  writeName: string;
}

export interface VpiTraining {
  trainAddress: string;
  trainDiffName: string;
  courseName: string;
  trainFormName: string;
  impleStartDate: string;
  impleEndDate: string;
  evaResult: string;
}

export interface VpiReward {
  rewardNo: number;
  rewardTypeName: string;
  rewardDate: string;
  rewardCnpy: string;
  reward: string;
}

export interface VpiPunishment {
  punishNo: number;
  punishDate: string;
  punishCodeName: string;
  releaseDate: string;
  punishDepartment: string;
  paycutStartDate: string;
  paycutEndDate: string;
}

export interface VpiSpecialMatter {
  specialNo: string;
  registrationDate: string;
  inforDisName: string;
  generationTitle: string;
  changedBy: string;
  changedDate: string;
}

export interface VpiPassport {
  passperNo: number;
  relationName: string;
  relation: string;
  certificateTypeName: string;
  certificateNum: string;
  certificateDate: string;
  officeName: string;
  remark: string;
}

/** Mã tab - trùng HrPersonalInfoViewService.TAB_* ở backend. */
export type VpiTabKey = 'basic' | 'work' | 'ability' | 'reward' | 'special' | 'document';

/** Dữ liệu trả về của GET /tab/{tab} - mỗi tab chỉ có các field của tab đó. */
export interface VpiTabData {
  emergencies?: VpiEmergency[];
  addresses?: VpiAddress[];
  families?: VpiFamily[];
  startPoints?: VpiStartPoint[];
  experiences?: VpiExperience[];
  educations?: VpiEducation[];
  qualifications?: VpiQualification[];
  languages?: VpiLanguage[];
  trainings?: VpiTraining[];
  rewards?: VpiReward[];
  punishments?: VpiPunishment[];
  specialMatters?: VpiSpecialMatter[];
  passports?: VpiPassport[];
}
