import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  ApiResult,
  AuthDeptNode,
  CodeItem,
  PayScheduleOption,
  VacEmpRow,
  VacEmpSaveItem,
  VacEmpSearchParams,
} from './view-vac-emp-list.model';

const API_BASE = '/ar/attendanceSettings/api';

/**
 * Quản lý sử dụng phép năm - API ở ArVacEmpController (thay JSP /ar/attendanceSettings/viewVacEmpList,
 * saveEmpVacInfo, viewVacClearInfo + executeVacClear của Hanwha_HTSV). Danh mục, cây phòng ban và kế hoạch
 * trả lương dùng lại API sẵn có.
 */
@Injectable({ providedIn: 'root' })
export class ViewVacEmpListService {
  constructor(private readonly http: HttpClient) {}

  getList(params: VacEmpSearchParams): Observable<VacEmpRow[]> {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value) httpParams = httpParams.set(key, value);
    }
    return this.http.get<VacEmpRow[]>(`${API_BASE}/vacEmp/list`, { params: httpParams, withCredentials: true });
  }

  save(items: VacEmpSaveItem[]): Observable<ApiResult> {
    return this.http.post<ApiResult>(`${API_BASE}/vacEmp/save`, items, { withCredentials: true });
  }

  executeVacClear(payScheduleNo: string, clearYear: string): Observable<ApiResult> {
    return this.http.post<ApiResult>(`${API_BASE}/vacEmp/clear`, { payScheduleNo, clearYear }, { withCredentials: true });
  }

  getCodeList(parentCodeNo: string): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', parentCodeNo),
      withCredentials: true,
    });
  }

  getAuthorizedDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>(`${API_BASE}/arSupervisor/authorized-departments`, { withCredentials: true });
  }

  getPaySchedules(): Observable<PayScheduleOption[]> {
    return this.http.get<PayScheduleOption[]>('/pa/workManagement/api/paySchedule', { withCredentials: true });
  }
}
