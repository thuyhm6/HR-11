import { CommonModule } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import {
  AFFIRM_FLAG, AFFIRM_FLAG_LABELS, CPNY_HAE, REC_COMMON_I18N_KEYS,
} from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import { RecAffirmListComponent } from '../shared/recruit/rec-affirm-list/rec-affirm-list.component';
import { RecHrConfirmItem, RecSearchCriteria } from './rec-hr-confirm.model';
import { RecHrConfirmService } from './rec-hr-confirm.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'ess.viewApply.title.humanAffirm', 'ess.affirmApply.title.remark.jinxingzhong', 'ess.affirmApply.title.remark.tongguo',
  'ess.affirmApply.title.remark.foujue', 'hr.viewCompetence.title.MARK', 'hr.viewBadArchives.title.REMARK',
  'hrm.interviewProcess.pleaseFirstSelectInformation.k', 'hrm.recHrConfirm.interviewResult',
  'hrm.recHrConfirm.msg.notPassedWarn', 'hrm.recHrConfirm.msg.passSuccess', 'ar.alert.message.addempshift.success',
];

/** Các mã lỗi mà errorMessage backend mang thông tin bổ sung (tên ứng viên / mã NV) cần hiển thị kèm. */
const ERRORS_WITH_DETAIL = new Set(['ALREADY_PROCESSED', 'ALREADY_HIRED', 'EMPID_GEN_FAIL', 'EMPID_EXISTS', 'NOT_FOUND']);

/**
 * Bản Angular của /hrm/recruit/recHrConfirm (recHrConfirm.jsp, Hanwha_HTSV) - Nhân sự xác nhận (bước cuối quy trình
 * tuyển dụng): HR xem các cuộc phỏng vấn chờ xác nhận, nhập ghi chú rồi Thông qua / Phủ quyết.
 * Thông qua → backend sinh mã NV (PKG_RECRUIT_MANAGE.HR_GET_EMP_NO) và tạo hồ sơ ở Quản lý nhận việc
 * (HR_EMPLOYEE_RECRUIT, nguồn "Tuyển dụng") + học vấn cuối (HR_EDUCATION_RECRUIT).
 * Bổ sung so với bản gốc: cột + bộ lọc kết quả phỏng vấn, cảnh báo khi thông qua ứng viên chưa đạt phỏng vấn.
 * Tiền tố id/class: "rhc".
 */
@Component({
  selector: 'app-rec-hr-confirm',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule, NzTagModule,
    NzModalModule, TranslatePipe, RecCandidateDetailComponent, RecAffirmListComponent,
  ],
  templateUrl: './rec-hr-confirm.component.html',
  styleUrl: './rec-hr-confirm.component.css',
})
export class RecHrConfirmComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly FLAG = AFFIRM_FLAG;
  readonly flagLabels = AFFIRM_FLAG_LABELS;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  searchInterStatus: string | null = null;
  searchFinalConfirm: string = AFFIRM_FLAG.PENDING;
  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);

  readonly rows = signal<RecHrConfirmItem[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly checked = signal<Set<string>>(new Set());
  pageIndex = 1;
  pageSize = 50;

  detailVisible = false;
  detailNo: string | null = null;
  affirmVisible = false;
  affirmInterviewNo: string | null = null;

  constructor(
    private readonly api: RecHrConfirmService,
    private readonly common: RecruitCommonService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.common.getCpnyId().subscribe((c) => this.cpnyId.set(c));
    this.common.getCodes('postType').subscribe((l) => this.postTypeOptions.set(l));
    this.common.getCodes('finalEdu').subscribe((l) => this.finalEduOptions.set(l));
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  /** Chỉ cuộc phỏng vấn còn chờ nhân sự xác nhận (FINAL_CONFIRM = 0) mới được chọn / nhập ghi chú. */
  isPending(row: RecHrConfirmItem): boolean {
    return (row.finalConfirm ?? AFFIRM_FLAG.PENDING) === AFFIRM_FLAG.PENDING;
  }

  flagLabel(flag: string | null | undefined): { key: string; fallback: string; color: string } {
    return this.flagLabels[flag ?? AFFIRM_FLAG.PENDING] ?? this.flagLabels[AFFIRM_FLAG.PENDING];
  }

  // ==================== Danh sách ====================

  search(): void {
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: this.isHae ? null : this.searchPostType,
      finalEduCode: this.searchFinalEdu,
      interStatus: this.searchInterStatus,
      finalConfirm: this.searchFinalConfirm,
    };
    this.loading.set(true);
    this.api.getList(criteria).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.rows.set(res.data ?? []);
        this.checked.set(new Set());
        this.pageIndex = 1;
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ==================== Checkbox ====================

  isChecked(row: RecHrConfirmItem): boolean {
    return !!row.recInterviewNo && this.checked().has(row.recInterviewNo);
  }

  toggle(row: RecHrConfirmItem, value: boolean): void {
    if (!row.recInterviewNo || !this.isPending(row)) return;
    const next = new Set(this.checked());
    if (value) next.add(row.recInterviewNo);
    else next.delete(row.recInterviewNo);
    this.checked.set(next);
  }

  private get pendingRows(): RecHrConfirmItem[] {
    return this.rows().filter((r) => this.isPending(r));
  }

  get allChecked(): boolean {
    const rows = this.pendingRows;
    return rows.length > 0 && rows.every((r) => this.isChecked(r));
  }

  get someChecked(): boolean {
    return this.checked().size > 0 && !this.allChecked;
  }

  toggleAll(value: boolean): void {
    this.checked.set(value ? new Set(this.pendingRows.map((r) => r.recInterviewNo!).filter(Boolean)) : new Set());
  }

  // ==================== Thông qua / Phủ quyết ====================

  confirm(flag: string): void {
    const selected = this.rows().filter((r) => this.isChecked(r));
    if (!selected.length) {
      this.message.warning(this.t('hrm.interviewProcess.pleaseFirstSelectInformation.k', 'Xin chọn thông tin cần duyệt trước!'));
      return;
    }
    const pass = flag === AFFIRM_FLAG.PASS;
    const notPassed = pass ? selected.filter((r) => r.interviewStatus !== AFFIRM_FLAG.PASS) : [];
    const content = notPassed.length
      ? `${this.t('hrm.recHrConfirm.msg.notPassedWarn', 'Có ứng viên chưa được thông qua phỏng vấn. Vẫn tiếp tục xác nhận Thông qua?')} `
        + `(${notPassed.map((r) => r.empName).join(', ')})`
      : this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?');
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: content,
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzOkDanger: !pass || notPassed.length > 0,
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doConfirm(flag, selected),
    });
  }

  private doConfirm(flag: string, selected: RecHrConfirmItem[]): void {
    const items: RecHrConfirmItem[] = selected.map((r) => ({
      recInterviewNo: r.recInterviewNo,
      empName: r.empName,
      finalRemark: (r.finalRemark ?? '').trim(),
    }));
    this.saving.set(true);
    this.api.save({ affirmFlag: flag, items }).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          const detail = res.errorCode && ERRORS_WITH_DETAIL.has(res.errorCode) && res.errorMessage
            ? ` (${res.errorMessage})` : '';
          this.message.error(this.common.errorText(res) + detail);
          return;
        }
        const empIds = res.data ?? [];
        if (empIds.length) {
          this.message.success(
            `${this.t('hrm.recHrConfirm.msg.passSuccess', 'Đã chuyển ứng viên sang Quản lý nhận việc. Mã nhân viên:')} ${empIds.join(', ')}`,
            { nzDuration: 8000 },
          );
        } else {
          this.message.success(this.t('ar.alert.message.addempshift.success', 'Lưu thành công!'));
        }
        this.search();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  openDetail(row: RecHrConfirmItem): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  openAffirm(row: RecHrConfirmItem): void {
    this.affirmInterviewNo = row.recInterviewNo ?? null;
    this.affirmVisible = true;
  }
}
