import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { EssGoAbroadDto, EssGoAbroadRegisterDto } from './ess-view-go-abroad.model';

const API_BASE = '/ess/empinfo/api/goAbroad';

/** API của EssGoAbroadController - bản Angular của /ess/empinfo/essViewGoAbroad (Hanwha_HTSV). */
@Injectable({ providedIn: 'root' })
export class EssViewGoAbroadService {
  constructor(private readonly http: HttpClient) {}

  getRegisterList(): Observable<EssGoAbroadRegisterDto[]> {
    return this.http.get<EssGoAbroadRegisterDto[]>(`${API_BASE}/registerList`, { withCredentials: true });
  }

  getDetail(seq: string | null): Observable<{ data: EssGoAbroadDto | null }> {
    let params = new HttpParams();
    if (seq) params = params.set('seq', seq);
    return this.http.get<{ data: EssGoAbroadDto | null }>(`${API_BASE}/detail`, { params, withCredentials: true });
  }
}
