/**
 * Trang HR /employee-search dùng chung nguyên DTO với /manage-count-info (backend tái dùng
 * ManageCountInfoEmpDto / ManageCountInfoSummaryDto) - re-export để không khai báo trùng interface.
 */
export type {
  AuthDeptNode,
  CodeItem,
  ManageCountInfoEmpDto as EmployeeSearchEmpDto,
  ManageCountInfoSearchParams as EmployeeSearchParams,
  ManageCountInfoSummaryDto as EmployeeSearchSummaryDto,
  ManageCountItemDto as EmployeeSearchCountItem,
} from '../manage-count-info/manage-count-info.model';
