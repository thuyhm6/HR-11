import { RecCodeKey } from '../shared/recruit/recruit-common.model';

export type { RecEmployee, RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Kết quả upload CV hàng loạt (HrRecPageServiceImpl.uploadCvBatch). */
export interface CvBatchResult {
  matched: number;
  unmatched: string[];
}

/** Kiểu cột trong file Excel import: text, ngày (DD/MM/YYYY) hoặc danh mục SY_CODE (nhập mã hoặc tên). */
export type RphColumnType = 'text' | 'date' | 'code' | 'number';

export interface RphImportColumn {
  field: string;
  labelKey: string;
  fallback: string;
  type: RphColumnType;
  codeKey?: RecCodeKey;
  width?: number;
}

/** Cột file import mẫu HTSV (thứ tự cột trong file Excel) - các trường giống importRecPageTemp bản gốc. */
export const RPH_IMPORT_COLUMNS_HTSV: RphImportColumn[] = [
  { field: 'empName', labelKey: 'alert.pa.pasalarycanshu.xingming', fallback: 'Họ tên', type: 'text', width: 22 },
  { field: 'certTypeCode', labelKey: 'hr.viewCondSql.title.ZHENGJIANLEIXING', fallback: 'Loại giấy tờ', type: 'code', codeKey: 'certType', width: 16 },
  { field: 'certNumber', labelKey: 'hrm.addRecPage.IdCardNo.k', fallback: 'Mã giấy tờ tùy thân', type: 'text', width: 18 },
  { field: 'empTelphone', labelKey: 'empsubject.officePhone', fallback: 'Điện thoại', type: 'text', width: 14 },
  { field: 'deptName', labelKey: 'hrm.empinfo.ORG_NAME_LOCAL', fallback: 'Phòng ban', type: 'text', width: 18 },
  { field: 'empAddress', labelKey: 'hrm.empinfo.FAM_ADDRESS', fallback: 'Địa chỉ', type: 'text', width: 30 },
  { field: 'empBirthday', labelKey: 'main.home.message.chushengriqi', fallback: 'Ngày sinh', type: 'date', width: 14 },
  { field: 'sexCode', labelKey: 'empsubject.sexName', fallback: 'Giới tính', type: 'code', codeKey: 'sex', width: 10 },
  { field: 'nationalityCode', labelKey: 'hr.viewCondSql.title.GUOJI', fallback: 'Quốc tịch', type: 'code', codeKey: 'nationality', width: 12 },
  { field: 'maritalStatusCode', labelKey: 'hrm.empinfo.MARITAL_STATUS_NAME', fallback: 'Tình trạng hôn nhân', type: 'code', codeKey: 'maritalStatus', width: 14 },
  { field: 'postTypeCode', labelKey: 'hrm.addRecPage.postDivision.k', fallback: 'Vị trí công việc', type: 'code', codeKey: 'postType', width: 18 },
  { field: 'finalSchool', labelKey: 'hr.viewPersonalInfo.title.FINAL_SCHOOL', fallback: 'Trường tốt nghiệp', type: 'text', width: 24 },
  { field: 'finalEduCode', labelKey: 'hr.viewPersonalInfo.title.FINAL_DEGREE_NAME', fallback: 'Trình độ học vấn', type: 'code', codeKey: 'finalEdu', width: 16 },
  { field: 'subject', labelKey: 'hr.viewPersonalInfo.title.SUBJECTNAME', fallback: 'Chuyên ngành', type: 'text', width: 18 },
  { field: 'empEmail', labelKey: 'ess.personalinfo.title.email', fallback: 'Email', type: 'text', width: 22 },
  { field: 'finalGradDate', labelKey: 'hr.viewPersonalInfo.title.END_DATE', fallback: 'Ngày tốt nghiệp', type: 'date', width: 14 },
  { field: 'workExperience', labelKey: 'hrm.addRecPage.workExperience.k', fallback: 'Kinh nghiệm', type: 'number', width: 12 },
];

/**
 * Cột Excel (0-based) của từng cột {@link RPH_IMPORT_COLUMNS_HTSV} trong file mẫu gốc AddBatch_RecPage
 * (importRecPageTemp bản gốc): cột danh mục gồm 3 ô "mã > tên" / mã / tên - đọc ô mã.
 */
export const RPH_LEGACY_HTSV_COLUMN_INDEX = [0, 2, 4, 5, 6, 7, 8, 10, 13, 16, 19, 21, 23, 25, 26, 27, 28];

/** Cột file import mẫu HAE. */
export const RPH_IMPORT_COLUMNS_HAE: RphImportColumn[] = [
  { field: 'empName', labelKey: 'alert.pa.pasalarycanshu.xingming', fallback: 'Họ tên', type: 'text', width: 22 },
  { field: 'certNumber', labelKey: 'hrm.viewpassportFamily.SHENFENZHENGHAOMA.b', fallback: 'CMND', type: 'text', width: 16 },
  { field: 'idcardStartDate', labelKey: 'hr.viewDisabled.title.DISABLED_AFFIRM_DATE', fallback: 'Ngày cấp', type: 'date', width: 14 },
  { field: 'idcardAddress', labelKey: 'hr.viewCredential.title.CREDENTIAL_SOURCE', fallback: 'Nơi cấp', type: 'text', width: 18 },
  { field: 'empBirthday', labelKey: 'main.home.message.chushengriqi', fallback: 'Ngày sinh', type: 'date', width: 14 },
  { field: 'empAddress', labelKey: 'hrm.empinfo.ORIGIN.Z', fallback: 'Nơi sinh', type: 'text', width: 20 },
  { field: 'sexCode', labelKey: 'empsubject.sexName', fallback: 'Giới tính', type: 'code', codeKey: 'sex', width: 10 },
  { field: 'nationalityCode', labelKey: 'hr.viewCondSql.title.GUOJI', fallback: 'Quốc tịch', type: 'code', codeKey: 'nationality', width: 12 },
  { field: 'maritalStatusCode', labelKey: 'hrm.empinfo.MARITAL_STATUS_NAME', fallback: 'Tình trạng hôn nhân', type: 'code', codeKey: 'maritalStatus', width: 14 },
  { field: 'finalSchool', labelKey: 'hr.viewPersonalInfo.title.FINAL_SCHOOL', fallback: 'Trường tốt nghiệp', type: 'text', width: 24 },
  { field: 'finalEduCode', labelKey: 'hr.viewPersonalInfo.title.FINAL_DEGREE_NAME', fallback: 'Trình độ học vấn', type: 'code', codeKey: 'finalEdu', width: 16 },
  { field: 'subject', labelKey: 'hr.viewPersonalInfo.title.SUBJECTNAME', fallback: 'Chuyên ngành', type: 'text', width: 18 },
  { field: 'finalGradDate', labelKey: 'hr.viewPersonalInfo.title.END_DATE', fallback: 'Ngày tốt nghiệp', type: 'date', width: 14 },
  { field: 'graduationAchievement', labelKey: 'hrm.recruitManage.BIYECHENGJI.Z', fallback: 'Xếp loại TN', type: 'code', codeKey: 'graduationAchievement', width: 14 },
  { field: 'averageScore', labelKey: 'hrm.recruitManage.PINGJUNFENSHU.Z', fallback: 'Điểm TB', type: 'number', width: 10 },
  { field: 'languageAbility', labelKey: 'hrm.empinfo.Foreign_language_ability', fallback: 'Trình độ ngoại ngữ', type: 'code', codeKey: 'languageAbility', width: 16 },
  { field: 'workExperience', labelKey: 'hrm.addRecPage.workExperience.k', fallback: 'Kinh nghiệm', type: 'number', width: 12 },
  { field: 'oldCompany', labelKey: 'hr.viewWorkInfo.title.CPNY_NAME', fallback: 'Đơn vị làm việc', type: 'text', width: 22 },
  { field: 'empTelphone', labelKey: 'empsubject.officePhone', fallback: 'Điện thoại', type: 'text', width: 14 },
  { field: 'interviewPeriod', labelKey: 'hrm.addRecPage.interviewPeriod.k', fallback: 'Đợt tuyển dụng', type: 'date', width: 14 },
];
