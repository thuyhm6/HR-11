import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { EmpMonthlyStatsRow, HrmDashboardSummary } from './hrm-dashboard.model';

export type { EmpMonthlyStatsRow } from './hrm-dashboard.model';

const API_BASE = '/hrm/dashboard';

/**
 * API Dashboard HR Management System:
 * - /hrm/dashboard/api/summary (HrmDashboardController): KPI, cơ cấu nhân sự, xu hướng chấm công, danh sách cảnh báo.
 * - /hrm/api/empMonthlyStats (HomeController): biến động nhân sự theo tháng (+ export Excel).
 */
@Injectable({ providedIn: 'root' })
export class HrmDashboardService {
  constructor(private readonly http: HttpClient) {}

  getSummary(contractDays = 30, probationDays = 30, trendDays = 14): Observable<HrmDashboardSummary> {
    const params = new HttpParams()
      .set('contractDays', contractDays)
      .set('probationDays', probationDays)
      .set('trendDays', trendDays);
    return this.http.get<HrmDashboardSummary>(`${API_BASE}/api/summary`, { params, withCredentials: true });
  }

  getEmpMonthlyStats(year: number): Observable<EmpMonthlyStatsRow[]> {
    return this.http.get<EmpMonthlyStatsRow[]>('/hrm/api/empMonthlyStats', {
      params: new HttpParams().set('year', year),
      withCredentials: true,
    });
  }
}
