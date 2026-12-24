import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { DashboardAbnormalDetail, DashboardHome, DashboardRole, DashboardRolesResponse } from './dashboard.model';

const API_BASE = '/ess/dashboard';

/** API trang chủ ESS - xem EssDashboardController (port main_partner.jsp của Hanwha_HTSV). */
@Injectable({ providedIn: 'root' })
export class DashboardService {
  constructor(private readonly http: HttpClient) {}

  getRoles(): Observable<DashboardRolesResponse> {
    return this.http.get<DashboardRolesResponse>(`${API_BASE}/api/roles`, { withCredentials: true });
  }

  getHome(role: DashboardRole): Observable<DashboardHome> {
    return this.http.get<DashboardHome>(`${API_BASE}/api/home`, {
      params: new HttpParams().set('role', role),
      withCredentials: true,
    });
  }

  getAbnormalDetail(arDateStr: string, itemType: string, itemNo?: string): Observable<DashboardAbnormalDetail[]> {
    let params = new HttpParams().set('arDateStr', arDateStr).set('itemType', itemType);
    if (itemNo) params = params.set('itemNo', itemNo);
    return this.http.get<DashboardAbnormalDetail[]>(`${API_BASE}/api/abnormalDetail`, { params, withCredentials: true });
  }
}
