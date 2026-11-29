import { RecEmployee } from '../shared/recruit/recruit-common.model';

export type { InterviewCandidate, RecEmployee, RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Dòng ứng viên trên bảng - thời gian phỏng vấn dùng Date cho nz-date-picker. */
export interface IscfRow extends RecEmployee {
  timeDate: Date | null;
}

/** RE.CONFIRM: 0 = Chưa xác nhận (cho sửa thời gian/địa điểm), 1 = Đã xác nhận. */
export const ISCF_CONFIRM = { NO: '0', YES: '1' } as const;
