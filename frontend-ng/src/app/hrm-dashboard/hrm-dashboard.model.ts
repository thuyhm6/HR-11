/** DTO Dashboard HR Management System - khớp com.ait.hrm.dashboard.dto.* ở backend. */

export interface EmpMonthlyStatsRow {
  monthNum: number;
  empCount: number;
  newJoinerCount: number;
  leaverCount: number;
}

export interface HrmDashboardKpi {
  totalActive: number | null;
  newThisMonth: number | null;
  leftThisMonth: number | null;
  newYtd: number | null;
  leftYtd: number | null;
  headcountYearStart: number | null;
  probationCount: number | null;
  avgTenureYears: number | null;
  avgAge: number | null;
  contractExpiringCount: number | null;
  noContractCount: number | null;
  probationEndingCount: number | null;
  birthdayThisMonth: number | null;
}

export interface HrmDashboardStat {
  code: string | null;
  name: string | null;
  value: number;
}

export interface HrmDashboardEmp {
  personId: string;
  empId: string;
  localName: string;
  deptName: string | null;
  dateValue: string | null;
  daysLeft: number | null;
  extra: string | null;
}

export interface HrmDashboardTrend {
  arDate: string;
  leaveCount: number;
  otCount: number;
  abnormalCount: number;
}

export interface HrmDashboardSummary {
  contractDays: number;
  probationDays: number;
  trendDays: number;
  kpi: HrmDashboardKpi;
  byDept: HrmDashboardStat[];
  byGender: HrmDashboardStat[];
  byAge: HrmDashboardStat[];
  byTenure: HrmDashboardStat[];
  byEmpType: HrmDashboardStat[];
  byDegree: HrmDashboardStat[];
  attendanceTrend: HrmDashboardTrend[];
  expiringContracts: HrmDashboardEmp[];
  probationEnding: HrmDashboardEmp[];
  birthdays: HrmDashboardEmp[];
}
