import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { RecEmployee, RecSearchCriteria, RecTypeUpdate } from './resume-selection.model';

const API_BASE = `${RECRUIT_API_BASE}/resumeSelection`;

/** API chọn lọc hồ sơ (HrRecPageController - /hrm/recruit/api/resumeSelection/*). */
@Injectable({ providedIn: 'root' })
export class ResumeSelectionService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecEmployee[]>> {
    return this.http.post<ApiResponse<RecEmployee[]>>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  updateType(dto: RecTypeUpdate): Observable<ApiResponse<number>> {
    return this.http.post<ApiResponse<number>>(`${API_BASE}/updateType`, dto, { withCredentials: true });
  }
}
