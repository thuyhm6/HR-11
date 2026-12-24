/** Màn hình con bên phải cây - đúng giá trị targetRel của /org/orgManage/viewCommonOrgTreeInfo bản gốc. */
export type OrgTreeTargetRel = 'viewChangeInfoList' | 'viewOrgChangePanel' | 'viewBusinessManagerInfo';

export interface OrgResumeOption {
  no: string;
  resumeName: string | null;
}

export interface OrgCommonTreeNodeDto {
  deptNo: string;
  parentDeptNo: string | null;
  deptName: string | null;
  deptLevel: number | null;
}

/** Dòng của các bảng chỉ đọc (Kiểm tra thay đổi / Lý lịch tổ chức) - cột hiển thị khai báo ở list panel. */
export type OrgTreeListRow = Record<string, string | null>;

export interface OrgDeptBusinessDto {
  seq: string | null;
  deptName: string | null;
  codeNo: string | null;
  codeName: string | null;
  isDefault: string | null;
  updatedEmpId: string | null;
  updatedName: string | null;
  updatedIp: string | null;
  updateDate: string | null;
}

export interface CodeItem {
  codeNo: string;
  codeName: string | null;
}
