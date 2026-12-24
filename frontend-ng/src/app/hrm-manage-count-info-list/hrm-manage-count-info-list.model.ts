export type { AuthDeptNode, CodeItem } from '../manage-count-info/manage-count-info.model';

/** 1 dòng nhân viên (HrmManageCountInfoDto) - cột chọn thêm chỉ có khi được yêu cầu. */
export interface HmclEmployeeRow {
  personId: string;
  empId: string;
  localName: string;
  postGradeName?: string;
  teamName?: string;
  partName?: string;
  cellName?: string;
  dateLeft?: string;
  dateStarted?: string;
  contractTypeName?: string;
  [extraField: string]: string | undefined;
}

export interface HmclSearchParams {
  keyword?: string;
  deptNos?: string;
  empOffice?: string;
  empTypeCode?: string;
  dateStartedFrom?: string;
  dateStartedTo?: string;
  dateLeftFrom?: string;
  dateLeftTo?: string;
  /** Key cột chọn thêm, nối bằng dấu phẩy. */
  extraColumns?: string;
  draw?: number;
  start?: number;
  length?: number;
}

export interface HmclPageResponse {
  draw: number;
  recordsTotal: number;
  recordsFiltered: number;
  data: HmclEmployeeRow[];
  error?: string;
}

/** Định nghĩa 1 cột bảng / Excel. */
export interface HmclColumnDef {
  field: string;
  labelKey: string;
  fallback: string;
  width: string;
  align?: 'left' | 'center' | 'right';
}

/** Nhóm cột chọn thêm theo bảng nguồn. */
export interface HmclColumnGroup {
  labelKey: string;
  fallback: string;
  columns: HmclColumnDef[];
}
