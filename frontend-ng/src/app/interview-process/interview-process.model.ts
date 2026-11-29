export type { RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Tương ứng HrInterviewProcessDto.java - dòng phỏng vấn của người đăng nhập. */
export interface InterviewProcessItem {
  recInterviewNo?: string | null;
  recAffirmNo?: string | null;
  recEmployeeNo?: string | null;
  empName?: string | null;
  finalEdu?: string | null;
  postType?: string | null;
  sex?: string | null;
  age?: string | null;
  nationality?: string | null;
  empTelphone?: string | null;
  interviewStatus?: string | null;
  score?: string | null;
  affirmFlag?: string | null;
  affirmRemark?: string | null;
}

/** Tương ứng HrInterviewApprovalDto.java (affirmFlag 1 = Thông qua, 2 = Phủ quyết). */
export interface InterviewApproval {
  affirmFlag: string;
  items: InterviewProcessItem[];
}
