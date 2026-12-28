/** Trạng thái 1 bước / kết quả tổng - khớp CleverseSyncTraceStepDto (backend). */
export type EssCheckStepStatus = 'SUCCESS' | 'WARNING' | 'ERROR' | 'INFO' | 'SKIPPED';

export interface EssCheckTable {
  title: string;
  /** key cột -> tiêu đề cột (giữ thứ tự) */
  columns: Record<string, string>;
  rows: Record<string, unknown>[];
}

export interface EssCheckStep {
  no: number;
  code: string;
  title: string;
  status: EssCheckStepStatus;
  message: string;
  durationMs: number;
  details: string[];
  tables: EssCheckTable[];
  errorDetail?: string | null;
}

export interface EssCheckResult {
  inputMisDocId: string;
  /** SYNC: đồng bộ; FORCE_APPROVE: duyệt các cấp còn lại */
  action?: 'SYNC' | 'FORCE_APPROVE';
  misDocId?: string | null;
  cleverseMisDocId?: string | null;
  applyNo?: string | null;
  applySource?: string | null;
  overallStatus: EssCheckStepStatus;
  summary: string;
  startedAt: string;
  durationMs: number;
  steps: EssCheckStep[];
}
