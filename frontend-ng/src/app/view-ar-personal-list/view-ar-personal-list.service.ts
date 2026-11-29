import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  ArPersonalSingleRow,
  ArPersonalStatRow,
  ArPersonalStatSearchParams,
  AuthDeptNode,
  CodeItem,
} from './view-ar-personal-list.model';

const API_BASE = '/ess/viewDept/api/arPersonalList';

/** API trang Thống kê chấm công theo nhân viên (EssViewDeptController#getArPersonalStatList / SingleList). */
@Injectable({ providedIn: 'root' })
export class ViewArPersonalListService {
  constructor(private readonly http: HttpClient) {}

  getStatList(params: ArPersonalStatSearchParams): Observable<ArPersonalStatRow[]> {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value) httpParams = httpParams.set(key, value);
    }
    return this.http.get<ArPersonalStatRow[]>(`${API_BASE}/stat`, { params: httpParams, withCredentials: true });
  }

  getSingleList(personId: string, itemNo: string, startDate: string, endDate: string): Observable<ArPersonalSingleRow[]> {
    let httpParams = new HttpParams().set('personId', personId).set('itemNo', itemNo);
    if (startDate) httpParams = httpParams.set('startDate', startDate);
    if (endDate) httpParams = httpParams.set('endDate', endDate);
    return this.http.get<ArPersonalSingleRow[]>(`${API_BASE}/single`, { params: httpParams, withCredentials: true });
  }

  getCodeList(parentCodeNo: string): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', parentCodeNo),
      withCredentials: true,
    });
  }

  getAuthorizedDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/authorized-departments', {
      withCredentials: true,
    });
  }
}
