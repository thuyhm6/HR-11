/** Tương ứng với HrCompliance.java (bảng HR_COMPLIANCE). */
export interface HrComplianceDto {
  complianceNo: number;
  personId: string;
  complianceContent: string;
  /** yyyy-MM-dd */
  signedDate: string;
  remarks: string | null;
  empId: string;
  localName: string;
  deptName: string;
  postGradeName: string;
}

/** Payload POST /save - complianceNo null nghĩa là thêm mới. */
export interface ComplianceSavePayload {
  complianceNo: number | null;
  personId: string;
  complianceContent: string;
  signedDate: string;
  remarks: string;
}

export interface ComplianceSearchParams {
  keyword: string;
  complianceContent: string;
  year: string;
}

/** Tương ứng với response GET /hrm/empinfo/api/employee/search (EmployeeSearchResponse.java). */
export interface EmployeeOption {
  personId: string;
  empId: string;
  localName: string;
  deptNo: string;
  deptName: string;
}
