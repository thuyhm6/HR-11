import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { InterviewApproval, InterviewProcessItem, RecSearchCriteria } from './interview-process.model';

const API_BASE = `${RECRUIT_API_BASE}/interviewProcess`;

/** API tiến hành phỏng vấn (HrInterviewController - /hrm/recruit/api/interviewProcess/*). */
@Injectable({ providedIn: 'root' })
export class InterviewProcessService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<InterviewProcessItem[]>> {
    return this.http.post<ApiResponse<InterviewProcessItem[]>>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  approve(dto: InterviewApproval): Observable<ApiResponse<number>> {
    return this.http.post<ApiResponse<number>>(`${API_BASE}/approve`, dto, { withCredentials: true });
  }
}
