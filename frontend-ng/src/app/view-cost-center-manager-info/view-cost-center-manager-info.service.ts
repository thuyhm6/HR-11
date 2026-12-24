import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { CodeItem, CostCenterDto, CostCenterListResponse } from './view-cost-center-manager-info.model';

const API_BASE = '/org/api/costCenter/manager';
/** Mã cha danh mục trạng thái (bản gốc: <ait:SelectSyCodeByCpnyID parentNo="14013911">). */
const STATUS_PARENT_CODE = '14013911';

@Injectable({ providedIn: 'root' })
export class ViewCostCenterManagerInfoService {
  constructor(private readonly http: HttpClient) {}

  getStatusCodes(): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: { parentCodeNo: STATUS_PARENT_CODE },
      withCredentials: true,
    });
  }

  getList(codeNo: string, codeName: string, activity: string): Observable<CostCenterListResponse> {
    return this.http.get<CostCenterListResponse>(`${API_BASE}/list`, {
      params: { codeNo, codeName, activity },
      withCredentials: true,
    });
  }

  save(dto: CostCenterDto): Observable<{ message: string; seq: string }> {
    return this.http.post<{ message: string; seq: string }>(`${API_BASE}/save`, dto, { withCredentials: true });
  }

  delete(seq: string): Observable<{ message: string }> {
    return this.http.delete<{ message: string }>(`${API_BASE}/delete`, { params: { seq }, withCredentials: true });
  }
}
