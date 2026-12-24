import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { PaWorkerSalaryTableDto, PaWorkerSalaryTableSaveResult } from './view-pa-worker-salary-table.model';

const API_BASE = '/pa/workManagement/api/workerSalaryTable';

/** API ở PaWorkerSalaryTableController. */
@Injectable({ providedIn: 'root' })
export class ViewPaWorkerSalaryTableService {
  constructor(private readonly http: HttpClient) {}

  /** paMonth: 'YYYYMM'; activity: 1 (đang tiến hành) / 0 (đã hủy). */
  getList(paMonth: string | null, activity: number): Observable<PaWorkerSalaryTableDto[]> {
    let params = new HttpParams().set('activity', String(activity));
    if (paMonth) params = params.set('paMonth', paMonth);
    return this.http.get<PaWorkerSalaryTableDto[]>(`${API_BASE}/list`, { params, withCredentials: true });
  }

  /** Update And Save: cập nhật các dòng được chọn theo SEQ. */
  update(rows: PaWorkerSalaryTableDto[]): Observable<PaWorkerSalaryTableSaveResult> {
    return this.http.post<PaWorkerSalaryTableSaveResult>(`${API_BASE}/update`, rows, { withCredentials: true });
  }

  /** Add And Save: hủy toàn bộ bảng hiện hành rồi thêm mới các dòng gửi lên. */
  add(rows: PaWorkerSalaryTableDto[]): Observable<PaWorkerSalaryTableSaveResult> {
    return this.http.post<PaWorkerSalaryTableSaveResult>(`${API_BASE}/add`, rows, { withCredentials: true });
  }
}
