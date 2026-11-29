import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { InterviewCandidate, RecEmployee, RecSearchCriteria } from './interview-schedule-confirm.model';

const API_BASE = `${RECRUIT_API_BASE}/interviewConfirm`;

/** API xác nhận lịch phỏng vấn (HrInterviewController - /hrm/recruit/api/interviewConfirm/*). */
@Injectable({ providedIn: 'root' })
export class InterviewScheduleConfirmService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecEmployee[]>> {
    return this.http.post<ApiResponse<RecEmployee[]>>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  confirm(candidates: InterviewCandidate[]): Observable<ApiResponse<number>> {
    return this.http.post<ApiResponse<number>>(`${API_BASE}/save`, candidates, { withCredentials: true });
  }
}
