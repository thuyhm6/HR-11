export type { RecEmployee, RecSearchCriteria } from '../shared/recruit/recruit-common.model';

/** Tương ứng HrRecTypeUpdateDto.java - cập nhật REC_TYPE hàng loạt (1 = Sắp xếp phỏng vấn, 2 = Lưu trữ). */
export interface RecTypeUpdate {
  recEmployeeNos: string[];
  recType: string;
}
