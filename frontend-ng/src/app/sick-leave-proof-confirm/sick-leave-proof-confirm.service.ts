import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  AuthDeptNode,
  CodeItem,
  ConfirmResult,
  DataTablesResponse,
  SickLeaveProofRow,
  SickLeaveProofSearchParams,
} from './sick-leave-proof-confirm.model';

const API_BASE = '/ess/arConfirm/api/sickLeaveProofConfirm';

/** Bản Angular của /ess/arConfirm/viewSickLeaveProofConfirmList (Hanwha_HTSV) - gọi EssSickLeaveProofConfirmController. */
@Injectable({ providedIn: 'root' })
export class SickLeaveProofConfirmService {
  constructor(private readonly http: HttpClient) {}

  getPageList(params: SickLeaveProofSearchParams): Observable<DataTablesResponse<SickLeaveProofRow>> {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      httpParams = httpParams.set(key, String(value ?? ''));
    }
    return this.http.get<DataTablesResponse<SickLeaveProofRow>>(`${API_BASE}/list`, {
      params: httpParams,
      withCredentials: true,
    });
  }

  confirm(applyNos: string[]): Observable<ConfirmResult> {
    return this.http.post<ConfirmResult>(`${API_BASE}/confirm`, { applyNos }, { withCredentials: true });
  }

  getCodeList(parentCodeNo: string): Observable<CodeItem[]> {
    const params = new HttpParams().set('parentCodeNo', parentCodeNo);
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', { params, withCredentials: true });
  }

  /** Phòng ban được phân quyền chấm công (ait:deptList limit="ar" bản gốc). */
  getAuthorizedDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/authorized-departments', {
      withCredentials: true,
    });
  }
}
