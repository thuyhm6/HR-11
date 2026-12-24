/** DTO trang chủ ESS - tương ứng com.ait.ess.dashboard.dto.* */

export type DashboardRole = 'MyHome' | 'Coordinator' | 'Management';

export interface DashboardRolesResponse {
  roles: DashboardRole[];
  cpnyId: string;
}

export interface DashboardAttEx {
  pkNo?: string;
  itemNo?: string;
  itemName?: string;
  arDateStr?: string;
  empNum?: number;
  /** 218197 (bất thường) / 21 (nghỉ phép) / 31 (tăng ca) - chỉ có ở vai trò Management. */
  itemType?: string;
}

export interface DashboardApply {
  applyNo: string;
  applyTime?: string;
  /** 21 = nghỉ phép, 31 = tăng ca, 218197 = bất thường. */
  typeNo: string;
  typeName?: string;
  typeCodeName?: string;
  fromTime?: string;
  toTime?: string;
  applyLength?: string;
  dayHours?: string;
  affirmFlagName?: string;
  confirmFlag?: string;
  empid?: string;
  localName?: string;
}

export interface DashboardApproval {
  seq?: string;
  applyNo: string;
  title?: string;
  applyPersonInfo?: string;
  applyAffirmFlag?: string;
}

export interface DashboardNotice {
  id: string;
  title?: string;
  content?: string;
  fromDate?: string;
  toDate?: string;
}

export interface DashboardHome {
  role: DashboardRole;
  cpnyId: string;
  attendanceStatus: DashboardAttEx[];
  approvalStatus: DashboardApply[];
  approvalManage: DashboardApproval[];
  notices: DashboardNotice[];
}

export interface DashboardAbnormalDetail {
  empid?: string;
  localName?: string;
  deptName?: string;
  itemName?: string;
  arDateStr?: string;
  fromTime?: string;
  toTime?: string;
  quantity?: string;
  indoorTime?: string;
  outdoorTime?: string;
}
