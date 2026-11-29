import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { RecHrConfirmItem, RecHrConfirmSave, RecSearchCriteria } from './rec-hr-confirm.model';

const API_BASE = `${RECRUIT_API_BASE}/hrConfirm`;

/** API nhân sự xác nhận cuối (HrInterviewController - /hrm/recruit/api/hrConfirm/*). */
@Injectable({ providedIn: 'root' })
export class RecHrConfirmService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecHrConfirmItem[]>> {
    return this.http.post<ApiResponse<RecHrConfirmItem[]>>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  /** Trả về danh sách mã nhân viên đã tạo ở Quản lý nhận việc (rỗng khi Phủ quyết). */
  save(dto: RecHrConfirmSave): Observable<ApiResponse<string[]>> {
    return this.http.post<ApiResponse<string[]>>(`${API_BASE}/save`, dto, { withCredentials: true });
  }
}
