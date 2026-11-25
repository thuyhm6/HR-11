import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { VpiEmployee, VpiInfo, VpiTabData, VpiTabKey } from './view-personal-info.model';

const API_BASE = '/hrm/empinfo/api';

/**
 * API trang Tổng hợp thông tin nhân viên (HrPersonalInfoViewController). Tìm nhân viên dùng lại API của
 * trang Quyết định nhân sự (/startpoint/employee/search - tìm theo mã/tên, gồm cả nhân viên đã nghỉ việc
 * giống popup viewEmpInfoListTanchu bản gốc).
 */
@Injectable({ providedIn: 'root' })
export class ViewPersonalInfoService {
  constructor(private readonly http: HttpClient) {}

  searchEmployees(keyword: string): Observable<VpiEmployee[]> {
    let params = new HttpParams();
    if (keyword) params = params.set('keyword', keyword);
    return this.http.get<VpiEmployee[]>(`${API_BASE}/startpoint/employee/search`, { params, withCredentials: true });
  }

  getInfo(personId: string): Observable<VpiInfo> {
    return this.http.get<VpiInfo>(`${API_BASE}/personalInfoView/info`, {
      params: new HttpParams().set('personId', personId),
      withCredentials: true,
    });
  }

  getTabData(personId: string, tab: VpiTabKey): Observable<VpiTabData> {
    return this.http.get<VpiTabData>(`${API_BASE}/personalInfoView/tab/${tab}`, {
      params: new HttpParams().set('personId', personId),
      withCredentials: true,
    });
  }
}
