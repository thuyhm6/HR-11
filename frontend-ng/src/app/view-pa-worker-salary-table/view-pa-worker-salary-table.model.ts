/** DTO bảng lương công nhân (PA_WORKER_SALARY_TABLE) - khớp PaWorkerSalaryTableDto ở BE. */
export interface PaWorkerSalaryTableDto {
  seq: number | null;
  /** 1: Probation, 2: 2~3 months, 3: 4~6 months, 4: 7~12 months, 5..9: 1~5 years ~ */
  division: number | null;
  basic: number | null;
  fullAttend: number | null;
  transportation: number | null;
  longAttendance: number | null;
  /** 'MMYYYY' */
  startMonth: string | null;
  /** 'MMYYYY' */
  endMonth: string | null;
  activity?: number | null;
}

export interface PaWorkerSalaryTableSaveResult {
  success: boolean;
  message: string;
  count: number;
}
