import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { EssCheckResult } from './view-ess-check-param-list.model';

const API_BASE = '/sys/api/essCheckParam';

/** Gọi API của EssCheckParamController (đồng bộ thủ công phê duyệt Cleverse theo MISDOCID). */
@Injectable({ providedIn: 'root' })
export class ViewEssCheckParamListService {
  constructor(private readonly http: HttpClient) {}

  sync(misDocId: string): Observable<EssCheckResult> {
    return this.http.post<EssCheckResult>(`${API_BASE}/sync`, { misDocId }, { withCredentials: true });
  }

  /** Duyệt trên VHR tất cả các cấp còn chờ của đơn, rồi hủy văn bản còn treo trên Cleverse. */
  forceApprove(misDocId: string): Observable<EssCheckResult> {
    return this.http.post<EssCheckResult>(`${API_BASE}/forceApprove`, { misDocId }, { withCredentials: true });
  }
}
