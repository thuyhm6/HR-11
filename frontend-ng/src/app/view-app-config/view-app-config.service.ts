import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { AppConfigActionResult, AppConfigRow, AppConfigSavePayload } from './view-app-config.model';

const API_BASE = '/sys/api/appConfig';

/** Gọi API của SyAppConfigController (cấu hình hệ thống lưu DB). */
@Injectable({ providedIn: 'root' })
export class ViewAppConfigService {
  constructor(private readonly http: HttpClient) {}

  list(keyword: string, configGroup: string | null): Observable<AppConfigRow[]> {
    let params = new HttpParams();
    if (keyword) params = params.set('keyword', keyword);
    if (configGroup) params = params.set('configGroup', configGroup);
    return this.http.get<AppConfigRow[]>(`${API_BASE}/list`, { params, withCredentials: true });
  }

  save(payload: AppConfigSavePayload): Observable<AppConfigActionResult> {
    return this.http.post<AppConfigActionResult>(`${API_BASE}/save`, payload, { withCredentials: true });
  }

  delete(configKey: string): Observable<AppConfigActionResult> {
    const params = new HttpParams().set('configKey', configKey);
    return this.http.post<AppConfigActionResult>(`${API_BASE}/delete`, null, { params, withCredentials: true });
  }

  reload(): Observable<AppConfigActionResult> {
    return this.http.post<AppConfigActionResult>(`${API_BASE}/reload`, null, { withCredentials: true });
  }
}
