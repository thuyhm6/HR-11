import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import {
  CodeItem, OrgCommonTreeNodeDto, OrgDeptBusinessDto, OrgResumeOption, OrgTreeListRow,
} from './view-common-org-tree-info.model';

const API_BASE = '/org/api/commonTree';
/** Mã cha danh mục "Công việc" (bản gốc: getCodeListDESCRIPTION("400098")). */
const BUSINESS_PARENT_CODE = '400098';

export type OrgTreeListApi = 'change/depts' | 'change/emps' | 'history/depts' | 'history/managers';

@Injectable({ providedIn: 'root' })
export class ViewCommonOrgTreeInfoService {
  constructor(private readonly http: HttpClient) {}

  getResumes(): Observable<OrgResumeOption[]> {
    return this.http.get<OrgResumeOption[]>(`${API_BASE}/resumes`, { withCredentials: true });
  }

  getTree(resumeNo: string): Observable<OrgCommonTreeNodeDto[]> {
    return this.http.get<OrgCommonTreeNodeDto[]>(`${API_BASE}/tree`, { params: { resumeNo }, withCredentials: true });
  }

  getList(api: OrgTreeListApi, resumeNo: string, deptNo: string): Observable<OrgTreeListRow[]> {
    return this.http.get<OrgTreeListRow[]>(`${API_BASE}/${api}`, { params: { resumeNo, deptNo }, withCredentials: true });
  }

  getBusinessCodes(): Observable<CodeItem[]> {
    return this.http.get<CodeItem[]>('/sys/api/getCode/list', {
      params: { parentCodeNo: BUSINESS_PARENT_CODE },
      withCredentials: true,
    });
  }

  getBusinessList(resumeNo: string, deptNo: string): Observable<OrgDeptBusinessDto[]> {
    return this.http.get<OrgDeptBusinessDto[]>(`${API_BASE}/business/list`, {
      params: { resumeNo, deptNo },
      withCredentials: true,
    });
  }

  saveBusiness(resumeNo: string, deptNo: string, rows: Partial<OrgDeptBusinessDto>[]): Observable<{ message: string }> {
    return this.http.post<{ message: string }>(`${API_BASE}/business/save`, { resumeNo, deptNo, rows }, { withCredentials: true });
  }

  deleteBusiness(seq: string): Observable<{ message: string }> {
    return this.http.delete<{ message: string }>(`${API_BASE}/business/delete`, { params: { seq }, withCredentials: true });
  }
}
