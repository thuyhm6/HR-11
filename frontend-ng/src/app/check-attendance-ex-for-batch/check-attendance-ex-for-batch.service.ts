import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  AuthDeptNode,
  CancelResult,
  CheckAttendanceExRow,
  CheckAttendanceExSearchParams,
  CodeItem,
} from './check-attendance-ex-for-batch.model';
import { AttendanceExApplyDetail } from '../shared/attendance-ex-apply-detail/attendance-ex-apply-detail.model';

const API_BASE = '/ess/infoApplyAttendance/api/checkAttendanceEx';

/** API cho trang Danh sách xác nhận chấm công bất thường của cấp dưới (EssInfoApplyAttendanceController). */
@Injectable({ providedIn: 'root' })
export class CheckAttendanceExForBatchService {
  constructor(private readonly http: HttpClient) {}

  getList(params: CheckAttendanceExSearchParams): Observable<CheckAttendanceExRow[]> {
    let httpParams = new HttpParams();
    for (const [key, value] of Object.entries(params)) {
      if (value) httpParams = httpParams.set(key, value);
    }
    return this.http.get<CheckAttendanceExRow[]>(`${API_BASE}/list`, { params: httpParams, withCredentials: true });
  }

  /** Hủy hàng loạt đơn (delAttencetanceEx bản gốc). */
  cancel(applyNos: string[]): Observable<CancelResult> {
    return this.http.post<CancelResult>(`${API_BASE}/cancel`, applyNos, { withCredentials: true });
  }

  getDetail(applyNo: string, applyType: string): Observable<AttendanceExApplyDetail> {
    let httpParams = new HttpParams().set('applyNo', applyNo);
    if (applyType) httpParams = httpParams.set('applyType', applyType);
    return this.http.get<AttendanceExApplyDetail>(`${API_BASE}/detail`, { params: httpParams, withCredentials: true });
  }

  getCodeList(parentCodeNo: string): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: new HttpParams().set('parentCodeNo', parentCodeNo),
      withCredentials: true,
    });
  }

  getAuthorizedDepartments(): Observable<AuthDeptNode[]> {
    return this.http.get<AuthDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/authorized-departments', {
      withCredentials: true,
    });
  }
}
