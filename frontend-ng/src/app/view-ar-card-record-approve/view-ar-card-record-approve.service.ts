import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { ArCardRecordDto, DataTablesResponse } from '../view-ar-card-record/view-ar-card-record.model';
import { ArCardRecordApproveResult, ArCardRecordApproveSearchParams } from './view-ar-card-record-approve.model';

const API_BASE = '/ar/attendanceMintenance/api/cardRecordApprove';

/** API phê duyệt dữ liệu quẹt thẻ nhập tay (ArAttendanceSearchController - /api/cardRecordApprove/*). */
@Injectable({ providedIn: 'root' })
export class ViewArCardRecordApproveService {
  constructor(private readonly http: HttpClient) {}

  getPageList(params: ArCardRecordApproveSearchParams): Observable<DataTablesResponse<ArCardRecordDto>> {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      httpParams = httpParams.set(key, String(value));
    }
    return this.http.get<DataTablesResponse<ArCardRecordDto>>(`${API_BASE}/list`, { params: httpParams, withCredentials: true });
  }

  approve(recordNoList: number[]): Observable<ArCardRecordApproveResult> {
    return this.http.post<ArCardRecordApproveResult>(`${API_BASE}/approve`, { recordNoList }, { withCredentials: true });
  }
}
