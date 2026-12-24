import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, catchError, of, shareReplay } from 'rxjs';
import { EmpPickerCodeItem, EmpPickerDeptNode, EmpPickerRow, EmpPickerSearchParams } from './emp-keyword-input.model';

const API_BASE = '/hrm/empPicker';
/** Trạng thái làm việc - EMP_OFFICE (Đang làm / Nghỉ việc). */
const EMP_OFFICE_PARENT_CODE = '15118';

/** API của popup tìm nhân viên dùng chung. Cây phòng ban + combo trạng thái được cache dùng chung mọi trang. */
@Injectable({ providedIn: 'root' })
export class EmpKeywordInputService {
  private depts$?: Observable<EmpPickerDeptNode[]>;
  private empOffices$?: Observable<EmpPickerCodeItem[]>;

  constructor(private readonly http: HttpClient) {}

  search(params: EmpPickerSearchParams): Observable<EmpPickerRow[]> {
    let httpParams = new HttpParams();
    if (params.keyword) httpParams = httpParams.set('keyword', params.keyword);
    if (params.deptNo) httpParams = httpParams.set('deptNo', params.deptNo);
    if (params.empOffice) httpParams = httpParams.set('empOffice', params.empOffice);
    if (params.includeAdmin) httpParams = httpParams.set('includeAdmin', 'true');
    return this.http.get<EmpPickerRow[]>(`${API_BASE}/api/search`, { params: httpParams, withCredentials: true });
  }

  getDepartments(): Observable<EmpPickerDeptNode[]> {
    this.depts$ ??= this.http
      .get<EmpPickerDeptNode[]>('/ar/attendanceSettings/api/arSupervisor/departments', { withCredentials: true })
      .pipe(
        catchError(() => {
          this.depts$ = undefined;
          return of([]);
        }),
        shareReplay(1),
      );
    return this.depts$;
  }

  getEmpOffices(): Observable<EmpPickerCodeItem[]> {
    this.empOffices$ ??= this.http
      .get<EmpPickerCodeItem[]>('/sys/api/getCode/list', {
        params: new HttpParams().set('parentCodeNo', EMP_OFFICE_PARENT_CODE),
        withCredentials: true,
      })
      .pipe(
        catchError(() => {
          this.empOffices$ = undefined;
          return of([]);
        }),
        shareReplay(1),
      );
    return this.empOffices$;
  }
}
