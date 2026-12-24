import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ComplianceSavePayload, ComplianceSearchParams, EmployeeOption, HrComplianceDto } from './compliance-info.model';

const API_BASE = '/hrm/empinfo/api/compliance';

/** API của HrComplianceController. */
@Injectable({ providedIn: 'root' })
export class ComplianceInfoService {
  constructor(private readonly http: HttpClient) {}

  search(params: ComplianceSearchParams): Observable<HrComplianceDto[]> {
    return this.http.get<HrComplianceDto[]>(API_BASE, {
      params: new HttpParams({ fromObject: { ...params } }),
      withCredentials: true,
    });
  }

  save(payload: ComplianceSavePayload): Observable<unknown> {
    return this.http.post(`${API_BASE}/save`, payload, { withCredentials: true });
  }

  delete(complianceNo: number): Observable<unknown> {
    return this.http.delete(`${API_BASE}/delete/${complianceNo}`, { withCredentials: true });
  }

  searchEmployees(keyword: string): Observable<EmployeeOption[]> {
    return this.http.get<EmployeeOption[]>('/hrm/empinfo/api/employee/search', {
      params: new HttpParams().set('keyword', keyword),
      withCredentials: true,
    });
  }
}
