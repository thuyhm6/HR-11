import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, map, of, shareReplay } from 'rxjs';
import { EduActionResult, EduFile } from '../edu-common/edu-common.model';
import { FileAttachApi } from '../edu-common/edu-file-attach.component';
import { VpiEmployee, VpiInfo, VpiTabData, VpiTabKey } from './view-personal-info.model';
import { VpiBasicEdit, VpiCode, VpiProfileEdit, VpiRecord, VpiRecordType } from './vpi-edit.model';

const API_BASE = '/hrm/empinfo/api';
/** Các popup "Cập nhật" (HrPersonalInfoEditController). */
const EDIT_BASE = `${API_BASE}/personalInfoEdit`;

/**
 * API trang Tổng hợp thông tin nhân viên (HrPersonalInfoViewController). Tìm nhân viên dùng lại API của
 * trang Quyết định nhân sự (/startpoint/employee/search - tìm theo mã/tên, gồm cả nhân viên đã nghỉ việc
 * giống popup viewEmpInfoListTanchu bản gốc).
 */
@Injectable({ providedIn: 'root' })
export class ViewPersonalInfoService {
  private readonly codeCache = new Map<string, Observable<VpiCode[]>>();

  constructor(private readonly http: HttpClient) {}

  searchEmployees(keyword: string): Observable<VpiEmployee[]> {
    let params = new HttpParams();
    if (keyword) params = params.set('keyword', keyword);
    return this.http.get<VpiEmployee[]>(`${API_BASE}/startpoint/employee/search`, { params, withCredentials: true });
  }

  getInfo(personId: string): Observable<VpiInfo> {
    return this.http.get<VpiInfo>(`${API_BASE}/personalInfoView/info`, {
      params: new HttpParams().set('personId', personId),
      withCredentials: true,
    });
  }

  getTabData(personId: string, tab: VpiTabKey): Observable<VpiTabData> {
    return this.http.get<VpiTabData>(`${API_BASE}/personalInfoView/tab/${tab}`, {
      params: new HttpParams().set('personId', personId),
      withCredentials: true,
    });
  }

  // ==================== Popup "Cập nhật" ====================

  getCodes(parentCodeNo: string): Observable<VpiCode[]> {
    let codes$ = this.codeCache.get(parentCodeNo);
    if (!codes$) {
      codes$ = this.http
        .get<VpiCode[]>('/sys/api/getCode/list', {
          params: new HttpParams().set('parentCodeNo', parentCodeNo),
          withCredentials: true,
        })
        .pipe(shareReplay(1));
      // Tải lỗi thì bỏ cache để lần mở popup sau gọi lại
      codes$.subscribe({ error: () => this.codeCache.delete(parentCodeNo) });
      this.codeCache.set(parentCodeNo, codes$);
    }
    return codes$;
  }

  getBasic(personId: string): Observable<VpiBasicEdit> {
    return this.http.get<VpiBasicEdit>(`${EDIT_BASE}/basic`, this.personParams(personId));
  }

  saveBasic(body: VpiBasicEdit): Observable<unknown> {
    return this.http.put(`${EDIT_BASE}/basic`, body, { withCredentials: true });
  }

  getProfile(personId: string): Observable<VpiProfileEdit> {
    return this.http.get<VpiProfileEdit>(`${EDIT_BASE}/profile`, this.personParams(personId));
  }

  saveProfile(body: VpiProfileEdit): Observable<unknown> {
    return this.http.put(`${EDIT_BASE}/profile`, body, { withCredentials: true });
  }

  getRecords<T extends VpiRecord>(type: VpiRecordType, personId: string): Observable<T[]> {
    return this.http.get<T[]>(`${EDIT_BASE}/${type}/list`, this.personParams(personId));
  }

  /** Thêm mới (chưa có số) hoặc sửa - trả về số bản ghi để gắn file đính kèm. */
  saveRecord(type: VpiRecordType, record: VpiRecord): Observable<string> {
    return this.http
      .post<{ recordNo: string }>(`${EDIT_BASE}/${type}/save`, record, { withCredentials: true })
      .pipe(map((res) => res.recordNo));
  }

  deleteRecords(type: VpiRecordType, personId: string, recordNos: string[]): Observable<unknown> {
    return this.http.post(`${EDIT_BASE}/${type}/delete`, { personId, recordNos }, { withCredentials: true });
  }

  getFiles(type: VpiRecordType, personId: string, recordNo: string): Observable<EduFile[]> {
    return this.http.get<EduFile[]>(`${EDIT_BASE}/${type}/files`, {
      params: new HttpParams().set('personId', personId).set('recordNo', recordNo),
      withCredentials: true,
    });
  }

  /** API upload/xóa file của 1 loại bản ghi - truyền vào app-edu-file-attach. */
  fileApi(type: VpiRecordType, personId: string): FileAttachApi {
    const base = `${EDIT_BASE}/${type}/files`;
    const nothing = of<EduActionResult>({ success: true, message: '' });
    return {
      uploadFiles: (_type, recordNo, files) => {
        if (files.length === 0) return nothing;
        const fd = new FormData();
        fd.append('personId', personId);
        fd.append('recordNo', recordNo);
        files.forEach((f) => fd.append('files', f, f.name));
        return this.http.post<EduActionResult>(`${base}/upload`, fd, { withCredentials: true });
      },
      deleteFiles: (_type, recordNo, fileNos) =>
        fileNos.length === 0
          ? nothing
          : this.http.post<EduActionResult>(`${base}/delete`, { personId, recordNo, fileNos }, { withCredentials: true }),
    };
  }

  private personParams(personId: string) {
    return { params: new HttpParams().set('personId', personId), withCredentials: true };
  }
}
