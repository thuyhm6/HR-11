/** Trạng thái lọc màn hình phê duyệt: PENDING = INSERT_BY 'P' (chờ duyệt), APPROVED = INSERT_BY 'H' (đã duyệt). */
export type ArCardRecordApproveStatus = 'PENDING' | 'APPROVED';

/** Tham số GET /ar/attendanceMintenance/api/cardRecordApprove/list. */
export interface ArCardRecordApproveSearchParams {
  keyword: string;
  deptNos: string;
  fromDate: string;
  toDate: string;
  approveStatus: ArCardRecordApproveStatus;
  draw: number;
  start: number;
  length: number;
}

/** Response POST /ar/attendanceMintenance/api/cardRecordApprove/approve. */
export interface ArCardRecordApproveResult {
  success: boolean;
  message?: string;
  approved?: number;
}
