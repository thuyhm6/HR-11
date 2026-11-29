import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ApiResponse } from '../hrm-info-search/hrm-info-search.model';
import { RECRUIT_API_BASE } from '../shared/recruit/recruit-common.service';
import { CvBatchResult, RecEmployee, RecSearchCriteria } from './rec-page-hub.model';

const API_BASE = `${RECRUIT_API_BASE}/recPage`;

/** API nhập hồ sơ ứng viên (HrRecPageController - /hrm/recruit/api/recPage/*). */
@Injectable({ providedIn: 'root' })
export class RecPageHubService {
  constructor(private readonly http: HttpClient) {}

  getList(criteria: RecSearchCriteria): Observable<ApiResponse<RecEmployee[]>> {
    return this.http.post<ApiResponse<RecEmployee[]>>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  save(dto: RecEmployee): Observable<ApiResponse<string>> {
    return this.http.post<ApiResponse<string>>(`${API_BASE}/save`, dto, { withCredentials: true });
  }

  delete(recEmployeeNo: string): Observable<ApiResponse<void>> {
    return this.http.post<ApiResponse<void>>(`${API_BASE}/delete`, null, {
      params: new HttpParams().set('recEmployeeNo', recEmployeeNo),
      withCredentials: true,
    });
  }

  importRows(rows: RecEmployee[]): Observable<ApiResponse<number>> {
    return this.http.post<ApiResponse<number>>(`${API_BASE}/import`, rows, { withCredentials: true });
  }

  uploadCv(file: File): Observable<ApiResponse<{ filePath: string; fileName: string }>> {
    const form = new FormData();
    form.append('file', file);
    return this.http.post<ApiResponse<{ filePath: string; fileName: string }>>(`${API_BASE}/uploadCv`, form, {
      withCredentials: true,
    });
  }

  uploadCvBatch(files: File[]): Observable<ApiResponse<CvBatchResult>> {
    const form = new FormData();
    files.forEach((f) => form.append('files', f));
    return this.http.post<ApiResponse<CvBatchResult>>(`${API_BASE}/uploadCvBatch`, form, { withCredentials: true });
  }
}
