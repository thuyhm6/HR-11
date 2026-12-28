import { HttpClient } from '@angular/common/http';
import { Injectable, signal } from '@angular/core';
import { Observable } from 'rxjs';
import { ImportApplyContext, ImportApplySaveResult, ImportApplyTempRow, ImportApplyType } from './import-apply-temp-list.model';

const API_BASE: Record<ImportApplyType, string> = {
  ot: '/ar/attendanceMintenance/api/overtime/importTemp',
  leave: '/ar/attendanceMintenance/api/leaveApply/importTemp',
};

/** API bảng tạm import đơn tăng ca / nghỉ phép (ArOvertimeManagentController, EssLeaveApplyController). */
@Injectable({ providedIn: 'root' })
export class ImportApplyTempListService {
  /** Đổi giá trị mỗi lần upload -> trang kết quả (được giữ lại khi chuyển tab) tự tải lại. */
  readonly contexts: Record<ImportApplyType, ReturnType<typeof signal<ImportApplyContext | null>>> = {
    ot: signal<ImportApplyContext | null>(null),
    leave: signal<ImportApplyContext | null>(null),
  };

  constructor(private readonly http: HttpClient) {}

  getList(type: ImportApplyType): Observable<ImportApplyTempRow[]> {
    return this.http.get<ImportApplyTempRow[]>(`${API_BASE[type]}/list`, { withCredentials: true });
  }

  save(type: ImportApplyType): Observable<ImportApplySaveResult> {
    return this.http.post<ImportApplySaveResult>(`${API_BASE[type]}/save`, null, { withCredentials: true });
  }
}
