/** Tương ứng ArPersonalStatDto.java - 1 dòng thống kê chấm công của 1 nhân viên
 *  (viewArPersonalList dự án Hanwha_HTSV). */
export interface ArPersonalStatRow {
  personId: string;
  empId: string;
  localName: string;
  deptNo: string;
  deptName: string | null;
  postGradeName: string | null;
  shiftName: string | null;
  heji: number | null;
  hejiLateEarlyGoOut: number | null;
  nianjia: number | null;
  shijia: number | null;
  yibanbingjia: number | null;
  haizibingjia: number | null;
  changqibingjia: number | null;
  gerenhunjia: number | null;
  haizihunjia: number | null;
  gongshangjia: number | null;
  youxinsangjia: number | null;
  chanjia: number | null;
  peichanjia: number | null;
  burujia: number | null;
  chanqianjianchajia: number | null;
  chuchai: number | null;
  kuanggong: number | null;
  forgetCards: number | null;
  houbingjia: number | null;
  tempLeave: number | null;
  temp50Leave: number | null;
  chumen: number | null;
  chidao: number | null;
  zaotui: number | null;
}

/** Các cột số lượng có thể click để xem chi tiết. */
export type ArPersonalStatItemKey = Exclude<
  keyof ArPersonalStatRow,
  'personId' | 'empId' | 'localName' | 'deptNo' | 'deptName' | 'postGradeName' | 'shiftName' | 'heji' | 'hejiLateEarlyGoOut'
>;

export interface ArPersonalStatSearchParams {
  keyword: string;
  deptNos: string;
  empTypeCode: string;
  /** dd/MM/yyyy */
  startDate: string;
  /** dd/MM/yyyy */
  endDate: string;
}

/** Tương ứng ArPersonalSingleDto.java - chi tiết chấm công (viewArPersonalSingleList bản gốc). */
export interface ArPersonalSingleRow {
  personId: string;
  empId: string;
  localName: string;
  itemNo: string;
  shiftName: string | null;
  shiftStartTime: string | null;
  shiftEndTime: string | null;
  /** dd/MM/yyyy */
  arDateStr: string;
  itemName: string | null;
  inDoorTime: string | null;
  outDoorTime: string | null;
  fromTime: string | null;
  toTime: string | null;
  applyLength: string | null;
  remark: string | null;
}

/** Tương ứng với response GET /sys/api/getCode/list?parentCodeNo=... */
export interface CodeItem {
  codeNo: string;
  codeName: string;
  description: string;
  codeId: string;
}

/** Tương ứng với response GET /ar/attendanceSettings/api/arSupervisor/authorized-departments (danh sách phẳng). */
export interface AuthDeptNode {
  id: string;
  text: string;
  parent: string;
}
