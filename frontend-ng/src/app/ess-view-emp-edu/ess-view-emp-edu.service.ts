import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { EssEmpEduResponse } from './ess-view-emp-edu.model';

const API_BASE = '/ess/empinfo/api/empEdu';

/** API của EssEmpEduController - thông tin đào tạo của nhân viên đang đăng nhập. */
@Injectable({ providedIn: 'root' })
export class EssViewEmpEduService {
  constructor(private readonly http: HttpClient) {}

  getList(): Observable<EssEmpEduResponse> {
    return this.http.get<EssEmpEduResponse>(`${API_BASE}/list`, { withCredentials: true });
  }
}
