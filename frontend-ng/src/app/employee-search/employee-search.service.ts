import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  AuthDeptNode,
  CodeItem,
  EmployeeSearchEmpDto,
  EmployeeSearchParams,
  EmployeeSearchSummaryDto,
} from './employee-search.model';

const API_BASE = '/hrm/empinfo/api/employeeSearch';

/** URL tải báo cáo nhân sự theo tuần (toàn công ty) - điều hướng trực tiếp, không qua HttpClient. */
export const EMPLOYEE_SEARCH_WEEKLY_REPORT_URL = `${API_BASE}/weeklyReport`;

/**
 * API cho trang HR "Tra cứu nhân viên" (HrEmployeeSearchController) - phạm vi toàn công ty.
 * Cây phòng ban dùng endpoint toàn công ty sẵn có /ar/attendanceSettings/api/arSupervisor/departments
 * (cùng định dạng {id, text, parent} với authorized-departments mà trang ESS dùng).
 */
@Injectable({ providedIn: 'root' })
export class EmployeeSearchService {
  constructor(private readonly http: HttpClient) {}

  getSummary(params: EmployeeSearchParams): Observable<EmployeeSearchSummaryDto> {
    return this.http.get<EmployeeSearchSummaryDto>(`${API_BASE}/summary`, {
      params: this.toHttpParams(params),
      withCredentials: true,
    });
  }

  getList(params: EmployeeSearchParams): Observable<EmployeeSearchEmpDto[]> {
    return this.http.get<EmployeeSearchEmpDto[]>(`${API_BASE}/list`, {
      params: this.toHttpParams(params),
      withCredentials: true,
    });
  }

  getCodeList(parentCodeNo: string): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', parentCodeNo),
      withCredentials: true,
    });
  }

  getAllDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/departments', {
      withCredentials: true,
    });
  }

  private toHttpParams(params: EmployeeSearchParams): HttpParams {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value) httpParams = httpParams.set(key, value);
    }
    return httpParams;
  }
}
