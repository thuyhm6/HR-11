export type { RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Tương ứng HrRecHrConfirmDto.java - cuộc phỏng vấn chờ nhân sự xác nhận cuối. */
export interface RecHrConfirmItem {
  recInterviewNo?: string | null;
  recEmployeeNo?: string | null;
  empName?: string | null;
  finalSchool?: string | null;
  finalEdu?: string | null;
  postType?: string | null;
  sex?: string | null;
  age?: string | null;
  nationality?: string | null;
  empTelphone?: string | null;
  /** Kết quả phỏng vấn: 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
  interviewStatus?: string | null;
  /** Nhân sự xác nhận: 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
  finalConfirm?: string | null;
  finalRemark?: string | null;
  score?: string | null;
}

/** Tương ứng HrRecHrConfirmSaveDto.java (affirmFlag 1 = Thông qua, 2 = Phủ quyết). */
export interface RecHrConfirmSave {
  affirmFlag: string;
  items: RecHrConfirmItem[];
}
