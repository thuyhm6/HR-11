/** Model các popup "Cập nhật" của trang Tổng hợp thông tin nhân viên - tương ứng PersonalInfoEditDto.java. */

export type VpiRecordType = 'language' | 'special' | 'document';
/** Popup sửa trực tiếp trên trang (các khối còn lại mở trang quản lý tương ứng). */
export type VpiPopup = 'basicInfo' | 'profile' | VpiRecordType;

interface VpiUpdatedInfo {
  updatedByName?: string | null;
  updatedIp?: string | null;
  updateDate?: string | null;
}

/** Ngày dạng yyyy-MM-dd. */
export interface VpiBasicEdit extends VpiUpdatedInfo {
  personId: string;
  endProbationDate: string | null;
}

export interface VpiProfileEdit extends VpiUpdatedInfo {
  personId: string;
  localName: string | null;
  englishName: string | null;
  armyOrNot: string | null;
  obstacleOrNot: string | null;
  idcardNo: string | null;
  /** Chữ DD/MM/YYYY (cột VARCHAR2). */
  idcardStartDate: string | null;
  issuingAuthority: string | null;
  cvUpdateStatus: string | null;
  dob: string | null;
  origin: string | null;
  sexcode: string | null;
  nationalityCode: string | null;
  nationCode: string | null;
  religion: string | null;
  cellphone: string | null;
  maritalStatusCode: string | null;
  weddingDate: string | null;
  politicalOutlook: string | null;
  existSingle: string | null;
  singId: string | null;
  homePhone: string | null;
  officePhone: string | null;
  residentialDistinction: string | null;
  regPlace: string | null;
  emailSecond: string | null;
  email: string | null;
}

export interface VpiLanguageEdit {
  languageNo: string | null;
  personId: string;
  languageType: string | null;
  basicLanguage: string | null;
  combined: string | null;
  say: string | null;
  read: string | null;
  write: string | null;
  remark: string | null;
  combinedName?: string;
  sayName?: string;
  readName?: string;
  writeName?: string;
  changedBy?: string;
  changedDate?: string;
}

export interface VpiSpecialEdit {
  specialNo: string | null;
  personId: string;
  inforDisCode: string | null;
  startDate: string | null;
  endDate: string | null;
  specialContent: string | null;
  inforDisName?: string;
  updatedByName?: string | null;
  updateDate?: string | null;
}

export interface VpiDocumentEdit {
  passperNo: string | null;
  personId: string;
  relationName: string | null;
  relation: string | null;
  certificateTypeCode: string | null;
  certificateNum: string | null;
  certificateDate: string | null;
  officeCode: string | null;
  remark: string | null;
  relationCodeName?: string;
  certificateTypeName?: string;
  officeName?: string;
  changedBy?: string;
  changedDate?: string;
}

export type VpiRecord = VpiLanguageEdit | VpiSpecialEdit | VpiDocumentEdit;

/** GET /sys/api/getCode/list */
export interface VpiCode {
  codeNo: string;
  codeName: string;
}

/** Nhóm code (SY_CODE.PARENT_CODE_NO) dùng trong các form - giống bản gốc. */
export const VPI_CODE = {
  cvUpdateStatus: '90000302',
  gender: '1324',
  nationality: '870',
  nation: '210942',
  marital: '1709',
  political: '876',
  existSingle: '14013861',
  residence: '14013865',
  languageLevel: '14014324',
  inforDis: '14014361',
  relation: '950',
  certificateType: '14015612',
  office: '14015630',
} as const;
