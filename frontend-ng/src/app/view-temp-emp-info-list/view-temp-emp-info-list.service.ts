import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { CodeItem, HrSpecialMatterSavePayload, TempEmpPage, TempEmpSearch } from './view-temp-emp-info-list.model';

const API_BASE = '/hrm/empinfo/api/tempEmpInfo';
/** Nhóm code Phân loại thông tin: Kỳ mang thai / Kỳ thai sản / Kỳ nuôi con nhỏ / Khác. */
const INFOR_DIS_PARENT_CODE = '14014361';

/** API trang danh sách nhân viên nữ (HrTempEmpInfoController). */
@Injectable({ providedIn: 'root' })
export class ViewTempEmpInfoListService {
  constructor(private readonly http: HttpClient) {}

  getPage(search: TempEmpSearch, start: number, length: number): Observable<TempEmpPage> {
    let params = new HttpParams().set('start', start).set('length', length);
    Object.entries(search).forEach(([k, v]) => {
      if (v) params = params.set(k, v);
    });
    return this.http.get<TempEmpPage>(`${API_BASE}/list`, { params, withCredentials: true });
  }

  insert(payload: HrSpecialMatterSavePayload): Observable<unknown> {
    return this.http.post(`${API_BASE}/insert`, payload, { withCredentials: true });
  }

  update(payload: HrSpecialMatterSavePayload): Observable<unknown> {
    return this.http.put(`${API_BASE}/update`, payload, { withCredentials: true });
  }

  delete(specialNos: string[]): Observable<unknown> {
    return this.http.post(`${API_BASE}/delete`, specialNos, { withCredentials: true });
  }

  getInforDisCodes(): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', INFOR_DIS_PARENT_CODE),
      withCredentials: true,
    });
  }
}
