import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  OverTimeLimitCodeItem,
  OverTimeLimitDeptNode,
  OverTimeLimitImportResult,
  OverTimeLimitRow,
  OverTimeLimitSaveItem,
  OverTimeLimitSearch,
} from './over-time-limit.model';

const API_BASE = '/ar/attendanceMintenance/api/overTimeLimit';

@Injectable({ providedIn: 'root' })
export class OverTimeLimitService {
  constructor(private readonly http: HttpClient) {}

  getList(search: OverTimeLimitSearch): Observable<OverTimeLimitRow[]> {
    let params = new HttpParams();
    if (search.keyword) params = params.set('keyword', search.keyword);
    if (search.deptNos) params = params.set('deptNos', search.deptNos);
    if (search.otLimit) params = params.set('otLimit', search.otLimit);
    if (search.otLimit100) params = params.set('otLimit100', search.otLimit100);
    if (search.postFamily) params = params.set('postFamily', search.postFamily);
    if (search.otTotalMonth != null) params = params.set('otTotalMonth', String(search.otTotalMonth));
    return this.http.get<OverTimeLimitRow[]>(`${API_BASE}/list`, { params, withCredentials: true });
  }

  update(items: OverTimeLimitSaveItem[]): Observable<{ success: boolean; count: number; message: string }> {
    return this.http.post<{ success: boolean; count: number; message: string }>(`${API_BASE}/update`, items, {
      withCredentials: true,
    });
  }

  importRows(items: OverTimeLimitSaveItem[]): Observable<OverTimeLimitImportResult> {
    return this.http.post<OverTimeLimitImportResult>(`${API_BASE}/import`, items, { withCredentials: true });
  }

  getCodeList(parentCodeNo: string): Observable<OverTimeLimitCodeItem[]> {
    return this.http.get<OverTimeLimitCodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', parentCodeNo),
      withCredentials: true,
    });
  }

  getAuthorizedDepartments(): Observable<OverTimeLimitDeptNode[]> {
    return this.http.get<OverTimeLimitDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/authorized-departments', {
      withCredentials: true,
    });
  }
}
