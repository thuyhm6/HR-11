import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  MonthCountEmpSearchParams,
  MonthCountInfoDto,
  MonthCountInfoEmpDto,
  MonthCountSearchParams,
} from './month-count-info-list.model';

const API_BASE = '/ess/viewDept/api/monthCountInfo';

/**
 * API thống kê vào làm / nghỉ việc theo tháng (EssViewDeptController /api/monthCountInfo/*).
 * Danh mục mã (nhóm NV, loại NV) và cây phòng ban dùng lại ManageCountInfoService (cùng endpoint chung).
 */
@Injectable({ providedIn: 'root' })
export class MonthCountInfoListService {
  constructor(private readonly http: HttpClient) {}

  getSummary(params: MonthCountSearchParams): Observable<MonthCountInfoDto[]> {
    return this.http.get<MonthCountInfoDto[]>(`${API_BASE}/summary`, {
      params: this.toHttpParams(params),
      withCredentials: true,
    });
  }

  getEmpList(params: MonthCountEmpSearchParams): Observable<MonthCountInfoEmpDto[]> {
    return this.http.get<MonthCountInfoEmpDto[]>(`${API_BASE}/list`, {
      params: this.toHttpParams(params),
      withCredentials: true,
    });
  }

  private toHttpParams(params: object): HttpParams {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value !== null && value !== undefined && value !== '') httpParams = httpParams.set(key, String(value));
    }
    return httpParams;
  }
}
