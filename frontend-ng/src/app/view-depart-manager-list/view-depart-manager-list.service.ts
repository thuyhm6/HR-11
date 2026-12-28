import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  ArDepartmentManageActionResponse,
  ArDepartmentManageDto,
  ArDepartmentManageRangeRequest,
  ArDepartmentManageSaveItem,
} from './view-depart-manager-list.model';

const API_BASE = '/ar/attendanceSettings/api/departmentManage';

/**
 * list/save: gọi lại nguyên các API JSON đã có sẵn ở ArDepartmentManageController (xem viewDepartManagerList.html
 * bản Thymeleaf gốc). saveRange: API bổ sung để mở/đóng xin phép theo khoảng ngày.
 */
@Injectable({ providedIn: 'root' })
export class ViewDepartManagerListService {
  constructor(private readonly http: HttpClient) {}

  getList(lockDate: string, deptNo: string): Observable<ArDepartmentManageDto[]> {
    let params = new HttpParams().set('lockDate', lockDate);
    if (deptNo) params = params.set('deptNo', deptNo);
    return this.http.get<ArDepartmentManageDto[]>(`${API_BASE}/list`, { params, withCredentials: true });
  }

  save(items: ArDepartmentManageSaveItem[]): Observable<ArDepartmentManageActionResponse> {
    return this.http.post<ArDepartmentManageActionResponse>(`${API_BASE}/save`, items, { withCredentials: true });
  }

  saveRange(req: ArDepartmentManageRangeRequest): Observable<ArDepartmentManageActionResponse> {
    return this.http.post<ArDepartmentManageActionResponse>(`${API_BASE}/saveRange`, req, { withCredentials: true });
  }
}
