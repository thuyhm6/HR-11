import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { AuthDeptNode, CodeItem, HrCardDto, HrCardEmployeeDto, HrCardSearchCriteria } from './hr-card-info.model';

const API_BASE = '/hrm/empinfo/api/hrCardInfo';

/**
 * API trang Thẻ nhân sự (HrCardInfoController) - chuyển từ hrm/empinfo/viewHTSVCardInfoList (dự án HTSV).
 * Danh mục code (/sys/api/getCode/list) và cây phòng ban được phân quyền dùng lại API có sẵn.
 */
@Injectable({ providedIn: 'root' })
export class HrCardInfoService {
  constructor(private readonly http: HttpClient) {}

  searchEmployees(criteria: HrCardSearchCriteria): Observable<HrCardEmployeeDto[]> {
    return this.http.post<HrCardEmployeeDto[]>(`${API_BASE}/list`, criteria, { withCredentials: true });
  }

  getCards(personIds: string[]): Observable<HrCardDto[]> {
    return this.http.post<HrCardDto[]>(`${API_BASE}/cards`, personIds, { withCredentials: true });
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
