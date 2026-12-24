import { CommonModule } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { AFFIRM_FLAG, CPNY_HAE, REC_COMMON_I18N_KEYS } from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import { RecAffirmListComponent } from '../shared/recruit/rec-affirm-list/rec-affirm-list.component';
import { InterviewProcessItem, RecSearchCriteria } from './interview-process.model';
import { InterviewProcessService } from './interview-process.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'ess.affirmApply.title.remark.jinxingzhong', 'ess.affirmApply.title.remark.tongguo',
  'ess.affirmApply.title.remark.foujue', 'hr.viewCompetence.title.MARK', 'hr.hrm.empinfo.Interview.opinion',
  'hrm.interviewProcess.pleaseFirstSelectInformation.k',
];

/**
 * Bản Angular của /hrm/recruit/interviewProcess (interviewProcess.jsp, Hanwha_HTSV) - Tiến hành phỏng vấn:
 * người đăng nhập (người phỏng vấn) xem các ứng viên được giao, nhập điểm (HAE) + ý kiến rồi Thông qua / Phủ quyết.
 * Cấp phỏng vấn cuối thông qua → cuộc phỏng vấn "Thông qua"; bất kỳ cấp nào phủ quyết → "Phủ quyết".
 * Tiền tố id/class: "ipr".
 */
@Component({
  selector: 'app-interview-process',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzModalModule, TranslatePipe, RecCandidateDetailComponent, RecAffirmListComponent,
  ],
  templateUrl: './interview-process.component.html',
  styleUrl: './interview-process.component.css',
})
export class InterviewProcessComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly FLAG = AFFIRM_FLAG;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  searchStatus: string = AFFIRM_FLAG.PENDING;
  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);

  readonly rows = signal<InterviewProcessItem[]>([]);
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
    private readonly api: InterviewProcessService,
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

  /** Chỉ dòng mình chưa xử lý (AFFIRM_FLAG = 0) mới được chọn / nhập điểm, ý kiến. */
  isPending(row: InterviewProcessItem): boolean {
    return row.affirmFlag === AFFIRM_FLAG.PENDING;
  }

  // ==================== Danh sách ====================

  search(): void {
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: this.isHae ? null : this.searchPostType,
      finalEduCode: this.searchFinalEdu,
      interStatus: this.searchStatus,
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

  isChecked(row: InterviewProcessItem): boolean {
    return !!row.recAffirmNo && this.checked().has(row.recAffirmNo);
  }

  toggle(row: InterviewProcessItem, value: boolean): void {
    if (!row.recAffirmNo || !this.isPending(row)) return;
    const next = new Set(this.checked());
    if (value) next.add(row.recAffirmNo);
    else next.delete(row.recAffirmNo);
    this.checked.set(next);
  }

  private get pendingRows(): InterviewProcessItem[] {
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
    this.checked.set(value ? new Set(this.pendingRows.map((r) => r.recAffirmNo!).filter(Boolean)) : new Set());
  }

  // ==================== Thông qua / Phủ quyết ====================

  approve(flag: string): void {
    const selected = this.rows().filter((r) => this.isChecked(r));
    if (!selected.length) {
      this.message.warning(this.t('hrm.interviewProcess.pleaseFirstSelectInformation.k', 'Xin chọn thông tin cần duyệt trước!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzOkDanger: flag === AFFIRM_FLAG.REJECT,
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doApprove(flag, selected),
    });
  }

  private doApprove(flag: string, selected: InterviewProcessItem[]): void {
    const items = selected.map((r) => ({
      recInterviewNo: r.recInterviewNo,
      recAffirmNo: r.recAffirmNo,
      empName: r.empName,
      score: this.isHae ? (r.score ?? '').toString().trim() : null,
      affirmRemark: (r.affirmRemark ?? '').trim(),
    }));
    this.saving.set(true);
    this.api.approve({ affirmFlag: flag, items }).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          const who = res.errorCode === 'ALREADY_PROCESSED' && res.errorMessage ? ` (${res.errorMessage})` : '';
          this.message.error(this.common.errorText(res) + who);
          return;
        }
        this.message.success(this.t('alert.message.add_success', 'Thêm thành công!'));
        this.search();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.t('alert.message.add_fail', 'Lưu thất bại!'));
      },
    });
  }

  openDetail(row: InterviewProcessItem): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  openAffirm(row: InterviewProcessItem): void {
    this.affirmInterviewNo = row.recInterviewNo ?? null;
    this.affirmVisible = true;
  }
}
