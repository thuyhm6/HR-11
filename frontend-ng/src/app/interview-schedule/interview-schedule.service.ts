import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { InterviewScheduleSave, Interviewer, RecEmployee, RecSearchCriteria } from './interview-schedule.model';

/** API sắp xếp phỏng vấn (HrInterviewController - /hrm/recruit/api/interviewSchedule/*, /interviewer/search). */
@Injectable({ providedIn: 'root' })
export class InterviewScheduleService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecEmployee[]>> {
    return this.http.post<ApiResponse<RecEmployee[]>>(`${RECRUIT_API_BASE}/interviewSchedule/list`, criteria, {
      withCredentials: true,
    });
  }

  save(dto: InterviewScheduleSave): Observable<ApiResponse<number>> {
    return this.http.post<ApiResponse<number>>(`${RECRUIT_API_BASE}/interviewSchedule/save`, dto, {
      withCredentials: true,
    });
  }

  searchInterviewer(keyword: string): Observable<ApiResponse<Interviewer[]>> {
    return this.http.get<ApiResponse<Interviewer[]>>(`${RECRUIT_API_BASE}/interviewer/search`, {
      params: new HttpParams().set('keyword', keyword),
      withCredentials: true,
    });
  }
}
