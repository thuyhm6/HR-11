import { RecEmployee } from '../shared/recruit/recruit-common.model';

export type { InterviewCandidate, RecEmployee, RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Tương ứng HrInterviewerDto.java - nhân viên được chọn làm người phỏng vấn. */
export interface Interviewer {
  personId: string;
  empId?: string | null;
  localName?: string | null;
  deptName?: string | null;
  postGradeName?: string | null;
  officePhone?: string | null;
}

/** Tương ứng HrInterviewScheduleSaveDto.java. */
export interface InterviewScheduleSave {
  candidates: { recEmployeeNo: string; interviewTime: string; interviewAddress: string }[];
  affirmorIds: string[];
}

/** Dòng ứng viên trên bảng - thời gian phỏng vấn dùng Date cho nz-date-picker. */
export interface IscRow extends RecEmployee {
  timeDate: Date | null;
}

/** Số cấp người phỏng vấn tối đa (5 dòng như trang gốc). */
export const ISC_MAX_INTERVIEWER = 5;

/** Khoảng cách giữa các ứng viên khi "Thực hiện tất cả" (bản gốc cộng 20 phút cho mỗi người). */
export const ISC_STEP_MINUTES = 20;
