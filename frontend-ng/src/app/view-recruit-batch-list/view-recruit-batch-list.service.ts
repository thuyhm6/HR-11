import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  AuthDeptNode,
  CodeItem,
  DataTablesResponse,
  RecruitBatchActionResult,
  RecruitBatchImportResult,
  RecruitBatchItem,
  RecruitBatchListParams,
  RecruitBatchRegister,
} from './view-recruit-batch-list.model';

const API_BASE = '/hrm/recruitManage/api';
/** File mẫu import (ExcelController.buildNewEmpTemplate - có sẵn danh mục mã để chọn). */
const TEMPLATE_NAME = 'NewEmp_add_Template';
/**
 * File mẫu gốc dự án Hanwha_HTSV (templates/HTSV/MassNewAction_Hire.xlsx, có sheet TemplateCode + dropdown danh mục).
 * Import vẫn gọi endpoint cũ - backend tự nhận dạng file theo mẫu gốc hoặc mẫu NewEmp_add_Template.
 */
const LEGACY_TEMPLATE_URL = '/sy/excel/api/legacyTemplate?file=MassNewAction_Hire';

/** API Nhận việc hàng loạt ở HrRecruitManageController (bản gốc /hrm/recruitManage/viewRecruitBatchList). */
@Injectable({ providedIn: 'root' })
export class ViewRecruitBatchListService {
  constructor(private readonly http: HttpClient) {}

  getRegisterList(): Observable<RecruitBatchRegister[]> {
    return this.http.get<RecruitBatchRegister[]>(`${API_BASE}/rblBatch/registerList`, { withCredentials: true });
  }

  /** registerDate dạng dd/MM/yyyy (bản gốc). */
  register(registerDate: string): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/rblBatch/register`, { registerDate }, { withCredentials: true });
  }

  /** Thêm 1 dòng trống vào đợt (bản gốc FLAG=ADD). */
  addBatchItem(registerSeq: string): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/rblBatch/add`, null, {
      params: new HttpParams().set('registerSeq', registerSeq),
      withCredentials: true,
    });
  }

  getBatchList(params: RecruitBatchListParams): Observable<DataTablesResponse<RecruitBatchItem>> {
    return this.http.post<DataTablesResponse<RecruitBatchItem>>(`${API_BASE}/rblBatch/list`, params, {
      withCredentials: true,
    });
  }

  updateBatchItem(dto: RecruitBatchItem): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/rblBatch/update`, dto, { withCredentials: true });
  }

  /** Nút "Lưu" bản gốc (addRecruitBatchInfo): lưu các dòng đã sửa trên lưới trong 1 lần. */
  saveBatchItems(list: RecruitBatchItem[]): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/rblBatch/saveAll`, list, { withCredentials: true });
  }

  deleteBatchItem(seq: string): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/rblBatch/delete`, null, {
      params: new HttpParams().set('seq', seq),
      withCredentials: true,
    });
  }

  importExcel(file: File, registerSeq: string): Observable<RecruitBatchImportResult> {
    const fd = new FormData();
    fd.append('file', file);
    return this.http.post<RecruitBatchImportResult>(`${API_BASE}/rblBatch/import`, fd, {
      params: new HttpParams().set('registerSeq', registerSeq),
      withCredentials: true,
    });
  }

  executeConfirmBatch(registerSeq: string): Observable<RecruitBatchActionResult> {
    return this.http.post<RecruitBatchActionResult>(`${API_BASE}/execute`, null, {
      params: new HttpParams().set('personIds', registerSeq).set('type', 'CONFIRM_BATCH'),
      withCredentials: true,
    });
  }

  downloadTemplateUrl(): string {
    return LEGACY_TEMPLATE_URL;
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
