/** Tương ứng HrRecEmployeeDto.java (bảng REC_EMPLOYEE) - ngày dạng dd/MM/yyyy, interviewTime dạng dd/MM/yyyy HH:mm. */
export interface RecEmployee {
  recEmployeeNo?: string | null;
  empName?: string | null;
  deptName?: string | null;
  certTypeCode?: string | null;
  certTypeName?: string | null;
  certNumber?: string | null;
  empTelphone?: string | null;
  empAddress?: string | null;
  sexCode?: string | null;
  sexName?: string | null;
  nationalityCode?: string | null;
  nationalityName?: string | null;
  maritalStatusCode?: string | null;
  maritalStatusName?: string | null;
  empBirthday?: string | null;
  age?: string | null;
  finalSchool?: string | null;
  finalEduCode?: string | null;
  finalEduName?: string | null;
  subject?: string | null;
  finalGradDate?: string | null;
  empEmail?: string | null;
  postTypeCode?: string | null;
  postTypeName?: string | null;
  workExperience?: string | null;
  oldCompany?: string | null;
  interviewPeriod?: string | null;
  idcardStartDate?: string | null;
  idcardAddress?: string | null;
  graduationAchievement?: string | null;
  graduationAchievementName?: string | null;
  averageScore?: string | null;
  languageAbility?: string | null;
  languageAbilityName?: string | null;
  filePath?: string | null;
  fileName?: string | null;
  recType?: string | null;
  recInterviewNo?: string | null;
  finalConfirm?: string | null;
  interviewTime?: string | null;
  interviewAddress?: string | null;
  confirm?: string | null;
  createDate?: string | null;
  createdBy?: string | null;
  createdName?: string | null;
  updateDate?: string | null;
  updatedBy?: string | null;
  updatedName?: string | null;
}

/** Tương ứng HrRecSearchDto.java - mỗi trang chỉ gửi các trường nó dùng. */
export interface RecSearchCriteria {
  keyword?: string;
  postTypeCode?: string | null;
  finalEduCode?: string | null;
  languageAbility?: string | null;
  graduationAchievement?: string | null;
  certNumber?: string;
  empTelphone?: string;
  oldCompany?: string;
  recType?: string | null;
  eqOrMore?: string | null;
  workExperience?: string;
  interviewedYn?: string | null;
  finalConfirm?: string | null;
  avgScoreFrom?: string;
  avgScoreTo?: string;
  interviewPeriod?: string;
  confirm?: string | null;
  interStatus?: string | null;
}

/** Tương ứng HrInterviewCandidateDto.java. */
export interface InterviewCandidate {
  recEmployeeNo: string;
  interviewTime: string;
  interviewAddress: string;
}

/** Tương ứng HrRecAffirmDto.java - ý kiến từng người phỏng vấn. */
export interface RecAffirm {
  affirmLevel?: string | null;
  empId?: string | null;
  localName?: string | null;
  deptName?: string | null;
  postGradeName?: string | null;
  affirmFlag?: string | null;
  score?: string | null;
  affirmRemark?: string | null;
}

/** Mã cha SY_CODE dùng ở các trang tuyển dụng (giống parentNo của ait:SelectSyCodeByCpnyID bản JSP gốc). */
export const REC_CODE_PARENTS = {
  postType: '90000339',
  finalEdu: '13769',
  languageAbility: '14015514',
  certType: '4575',
  sex: '1324',
  nationality: '870',
  maritalStatus: '1709',
  graduationAchievement: '14014324',
  interviewedYn: '14892',
} as const;

export type RecCodeKey = keyof typeof REC_CODE_PARENTS;

/** REC_TYPE: 0 = Hồ sơ mới, 1 = Sắp xếp phỏng vấn, 2 = Lưu trữ (dự phòng), 3 = Đã lên lịch phỏng vấn. */
export const REC_TYPE = { NEW: '0', ARRANGE: '1', BACKUP: '2', SCHEDULED: '3' } as const;

/** AFFIRM_FLAG / INTERVIEW_STATUS / FINAL_CONFIRM: 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
export const AFFIRM_FLAG = { PENDING: '0', PASS: '1', REJECT: '2' } as const;

export const CPNY_HTSV = 'HTSV';
export const CPNY_HAE = 'HAE';

/** Nhãn REC_TYPE - dùng lại message key của JSP gốc resumeSearch.jsp. */
export const REC_TYPE_LABELS: Record<string, { key: string; fallback: string; color: string }> = {
  '0': { key: 'hr.hrm.empinfo.resume.new', fallback: 'Hồ sơ mới', color: 'blue' },
  '1': { key: 'hr.hrm.empinfo.anpaimianshi', fallback: 'Sắp xếp phỏng vấn', color: 'orange' },
  '2': { key: 'hr.hrm.empinfo.beiyong', fallback: 'Lưu trữ', color: 'default' },
  '3': { key: 'hr.hrm.empinfo.mianshiyufou', fallback: 'Phỏng vấn', color: 'green' },
};

/** Nhãn AFFIRM_FLAG trong popup tình hình phỏng vấn - dùng lại key của viewInterviewAffirmList.jsp. */
export const AFFIRM_FLAG_LABELS: Record<string, { key: string; fallback: string; color: string }> = {
  '0': { key: 'ess.affirmApply.title.remark.shenpizhong', fallback: 'Đang duyệt', color: 'processing' },
  '1': { key: 'ess.affirmApply.title.remark.tongguo', fallback: 'Duyệt', color: 'success' },
  '2': { key: 'ess.affirmApply.title.remark.foujue', fallback: 'Từ chối', color: 'error' },
};

/** Thông báo theo mã lỗi backend (HrRecPageServiceImpl / HrInterviewServiceImpl). */
export const REC_ERROR_MESSAGES: Record<string, { key: string; fallback: string }> = {
  EMP_NAME_REQUIRED: { key: 'hrm.recruit.msg.nameRequired', fallback: 'Vui lòng nhập họ tên!' },
  CV_REQUIRED: { key: 'hr.viewCondSql.title.UploadCV', fallback: 'Phải có tệp đính kèm (CV)' },
  INVALID_DATE: { key: 'hrm.recruit.msg.invalidDate', fallback: 'Ngày không hợp lệ (định dạng DD/MM/YYYY)!' },
  INVALID_NUMBER: { key: 'hrm.recruit.msg.invalidNumber', fallback: 'Kinh nghiệm / điểm trung bình phải là số!' },
  INVALID_TIME: { key: 'hrm.recruit.msg.invalidTime', fallback: 'Thời gian phỏng vấn không hợp lệ (DD/MM/YYYY HH:mm)!' },
  FILE_EMPTY: { key: 'hrm.recruit.msg.fileEmpty', fallback: 'Vui lòng chọn file!' },
  FILE_TOO_LARGE: { key: 'hrm.recruit.msg.fileTooLarge', fallback: 'File vượt quá dung lượng cho phép (20MB)!' },
  FILE_TYPE_NOT_ALLOWED: { key: 'hrm.recruit.msg.fileType', fallback: 'Định dạng file không được hỗ trợ!' },
  NO_SELECTION: { key: 'hrm.recruit.msg.selectCandidate', fallback: 'Vui lòng chọn ứng viên!' },
  NO_INTERVIEWER: { key: 'hrm.recruit.msg.noInterviewer', fallback: 'Vui lòng chọn ít nhất một người phỏng vấn!' },
  TOO_MANY_INTERVIEWER: { key: 'hrm.recruit.msg.tooManyInterviewer', fallback: 'Tối đa 5 người phỏng vấn!' },
  INTERVIEW_STARTED: {
    key: 'hr.alert.message.interviewConfirm.yimianshiwufaxiugai',
    fallback: 'Đã phỏng vấn người này, không được phép sửa',
  },
  ALREADY_PROCESSED: { key: 'hrm.recruit.msg.alreadyProcessed', fallback: 'Dữ liệu đã được xử lý, vui lòng tải lại!' },
  NOT_FOUND: { key: 'hrm.recruit.msg.notFound', fallback: 'Không tìm thấy hồ sơ ứng viên!' },
  ALREADY_HIRED: {
    key: 'hrm.recruit.msg.alreadyHired',
    fallback: 'Ứng viên đã được nhân sự xác nhận thông qua ở lần phỏng vấn khác!',
  },
  EMPID_GEN_FAIL: { key: 'hrm.recruit.msg.empIdGenFail', fallback: 'Không sinh được mã nhân viên, vui lòng thử lại!' },
  EMPID_EXISTS: { key: 'hrm.recruitManage.EMPID_EXISTENCE.Z', fallback: 'Mã nhân viên đã tồn tại, xin nhập lại' },
};

/** Key i18n dùng chung cho các trang tuyển dụng (mỗi trang gộp thêm vào I18N_KEYS riêng). */
export const REC_COMMON_I18N_KEYS = [
  ...Object.values(REC_TYPE_LABELS).map((v) => v.key),
  ...Object.values(AFFIRM_FLAG_LABELS).map((v) => v.key),
  ...Object.values(REC_ERROR_MESSAGES).map((v) => v.key),
  'common.stt', 'common.search', 'common.confirm', 'common.cancel', 'common.close', 'common.save', 'common.noData',
  'common.loadFail', 'common.systemError', 'common.totalRows', 'common.selectAll', 'common.exportExcel',
  'common.placeholder.select', 'common.detail',
  'alert.pa.pasalarycanshu.xingming', 'hrm.addRecPage.postDivision.k', 'hr.viewPersonalInfo.title.FINAL_DEGREE_NAME',
  'hrm.empinfo.Foreign_language_ability', 'hrm.addRecPage.workExperience.k', 'rp.report.title.year',
  'hr.viewPersonalInfo.title.FINAL_SCHOOL', 'empsubject.sexName', 'hrm.empinfo.AGE', 'hr.viewCondSql.title.GUOJI',
  'empsubject.officePhone', 'hr.viewRelation.title.FAM_ADDRESS', 'hrm.viewpassportFamily.SHENFENZHENGHAOMA.b',
  'hr.hrm.empinfo.mianshishijian', 'hr.hrm.empinfo.mianshididian', 'hr.hrm.empinfo.miashiqingkuang',
  'pa.ins.alert.message.title.clickForDetail', 'zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'alert.message.add_success',
  'alert.message.add_fail',
];
