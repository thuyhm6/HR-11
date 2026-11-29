import { HttpClient, HttpParams, HttpResponse } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, catchError, map, of, shareReplay } from 'rxjs';
import { ApiResponse, CodeItem } from '../../hrm-info-search/hrm-info-search.model';
import { HrmInfoSearchService } from '../../hrm-info-search/hrm-info-search.service';
import { I18nService } from '../../i18n/i18n.service';
import { REC_CODE_PARENTS, REC_ERROR_MESSAGES, RecAffirm, RecCodeKey, RecEmployee } from './recruit-common.model';

export const RECRUIT_API_BASE = '/hrm/recruit/api';

/**
 * API dùng chung cho các trang tuyển dụng /hrm/recruit/* (HrRecPageController / HrInterviewController):
 * mã công ty đăng nhập (HTSV/HAE - quyết định mẫu nhập/cột hiển thị như JSP gốc), danh mục SY_CODE,
 * chi tiết hồ sơ ứng viên, tình hình phỏng vấn, tải file CV.
 */
@Injectable({ providedIn: 'root' })
export class RecruitCommonService {
  private context$?: Observable<string>;
  private readonly codeCache = new Map<string, Observable<CodeItem[]>>();

  constructor(
    private readonly http: HttpClient,
    private readonly codeApi: HrmInfoSearchService,
    private readonly i18n: I18nService,
  ) {}

  /** Mã công ty của người đăng nhập (cache theo phiên làm việc của SPA). */
  getCpnyId(): Observable<string> {
    if (!this.context$) {
      this.context$ = this.http
        .get<ApiResponse<{ cpnyId: string }>>(`${RECRUIT_API_BASE}/context`, { withCredentials: true })
        .pipe(
          map((res) => res.data?.cpnyId ?? ''),
          catchError(() => of('')),
          shareReplay(1),
        );
    }
    return this.context$;
  }

  /** Danh mục SY_CODE theo khóa trong REC_CODE_PARENTS (dùng lại /sys/api/getCode/list, có cache). */
  getCodes(key: RecCodeKey): Observable<CodeItem[]> {
    const parent = REC_CODE_PARENTS[key];
    let obs = this.codeCache.get(parent);
    if (!obs) {
      obs = this.codeApi.getCodeList(parent).pipe(
        map((list) => list ?? []),
        catchError(() => of([] as CodeItem[])),
        shareReplay(1),
      );
      this.codeCache.set(parent, obs);
    }
    return obs;
  }

  getDetail(recEmployeeNo: string): Observable<ApiResponse<RecEmployee>> {
    return this.http.get<ApiResponse<RecEmployee>>(`${RECRUIT_API_BASE}/recPage/detail`, {
      params: new HttpParams().set('recEmployeeNo', recEmployeeNo),
      withCredentials: true,
    });
  }

  getAffirmList(recInterviewNo?: string | null, recEmployeeNo?: string | null): Observable<ApiResponse<RecAffirm[]>> {
    let params = new HttpParams();
    if (recInterviewNo) params = params.set('recInterviewNo', recInterviewNo);
    if (recEmployeeNo) params = params.set('recEmployeeNo', recEmployeeNo);
    return this.http.get<ApiResponse<RecAffirm[]>>(`${RECRUIT_API_BASE}/interview/affirmList`, {
      params,
      withCredentials: true,
    });
  }

  /** Tải file CV của hồ sơ - trả về false nếu không có file. */
  downloadCv(recEmployeeNo: string, fallbackName?: string | null): Observable<boolean> {
    return this.http
      .get(`${RECRUIT_API_BASE}/recPage/downloadCv`, {
        params: new HttpParams().set('recEmployeeNo', recEmployeeNo),
        responseType: 'blob',
        observe: 'response',
        withCredentials: true,
      })
      .pipe(
        map((res: HttpResponse<Blob>) => {
          if (!res.body) return false;
          const name = this.fileNameFromHeader(res.headers.get('Content-Disposition')) ?? fallbackName ?? 'cv';
          const url = URL.createObjectURL(res.body);
          const a = document.createElement('a');
          a.href = url;
          a.download = name;
          a.click();
          URL.revokeObjectURL(url);
          return true;
        }),
        catchError(() => of(false)),
      );
  }

  /** Thông báo lỗi theo errorCode backend (REC_ERROR_MESSAGES), mặc định "Lưu thất bại!". */
  errorText(res: ApiResponse<unknown> | null | undefined, failKey = 'alert.message.add_fail', failFallback = 'Lưu thất bại!'): string {
    const m = res?.errorCode ? REC_ERROR_MESSAGES[res.errorCode] : undefined;
    return m ? this.i18n.t(m.key, m.fallback) : this.i18n.t(failKey, failFallback);
  }

  private fileNameFromHeader(header: string | null): string | null {
    if (!header) return null;
    const star = /filename\*=UTF-8''([^;]+)/i.exec(header);
    if (star) return decodeURIComponent(star[1]);
    const plain = /filename="?([^";]+)"?/i.exec(header);
    return plain ? plain[1] : null;
  }
}
