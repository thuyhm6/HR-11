import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { RecEmployee, RecSearchCriteria } from './resume-search.model';

/** API tra cứu hồ sơ ứng viên (HrRecPageController - /hrm/recruit/api/resumeSearch/list). */
@Injectable({ providedIn: 'root' })
export class ResumeSearchService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecEmployee[]>> {
    return this.http.post<ApiResponse<RecEmployee[]>>(`${RECRUIT_API_BASE}/resumeSearch/list`, criteria, {
      withCredentials: true,
    });
  }
}
