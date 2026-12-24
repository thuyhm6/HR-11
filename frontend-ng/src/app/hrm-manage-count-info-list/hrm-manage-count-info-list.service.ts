import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { AuthDeptNode, CodeItem, HmclEmployeeRow, HmclPageResponse, HmclSearchParams } from './hrm-manage-count-info-list.model';

const API_BASE = '/hrm/approve/api/manageCountInfo';

/** API trang HR "Quản lý thống kê nhân sự" (HrmManageCountInfoController) - phạm vi toàn công ty. */
@Injectable({ providedIn: 'root' })
export class HrmManageCountInfoListService {
  constructor(private readonly http: HttpClient) {}

  getList(params: HmclSearchParams): Observable<HmclPageResponse> {
    return this.http.get<HmclPageResponse>(`${API_BASE}/list`, {
      params: this.toHttpParams(params),
      withCredentials: true,
    });
  }

  getExportList(params: HmclSearchParams): Observable<HmclEmployeeRow[]> {
    return this.http.get<HmclEmployeeRow[]>(`${API_BASE}/exportList`, {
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

  /** Cây phòng ban toàn công ty (dùng chung endpoint với trang /employee-search). */
  getAllDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/departments', {
      withCredentials: true,
    });
  }

  private toHttpParams(params: HmclSearchParams): HttpParams {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value !== null && value !== undefined && value !== '') httpParams = httpParams.set(key, String(value));
    }
    return httpParams;
  }
}
