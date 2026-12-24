/** Mã chi phí (ORG_COST_CENTER) - startDate/endDate là VARCHAR2 dạng DD/MM/YYYY trong DB. */
export interface CostCenterDto {
  seq: string | null;
  codeNo: string;
  codeName: string | null;
  codeEngName: string | null;
  codeKoreanName: string | null;
  codeVietnameseName: string | null;
  startDate: string | null;
  endDate: string | null;
  activity: string | null;
  activityName?: string | null;
  businessScope: string | null;
  profitCenter: string | null;
  updatedEmpId?: string | null;
  updatedName?: string | null;
  updatedIp?: string | null;
  updateDateStr?: string | null;
}

export interface CostCenterListResponse {
  data: CostCenterDto[];
  cpnyId: string;
}

export interface CodeItem {
  codeNo: string;
  codeName: string | null;
}
