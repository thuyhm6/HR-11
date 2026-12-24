import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CodeItem } from '../hrm-info-search/hrm-info-search.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { REC_COMMON_I18N_KEYS } from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import { RecAffirmListComponent } from '../shared/recruit/rec-affirm-list/rec-affirm-list.component';
import { ISCF_CONFIRM, IscfRow, RecSearchCriteria } from './interview-schedule-confirm.model';
import { InterviewScheduleConfirmService } from './interview-schedule-confirm.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'hr.main.page.interviewscheduleConfirm', 'ess.title.WEIQUEREN', 'ess.title.YIQUEREN', 'sys.affirm.title.confirm',
  'hrm.interviewSchedule.interviewer.k', 'hrm.recruit.msg.selectCandidate',
];

/**
 * Bản Angular của /hrm/recruit/interviewScheduleConfirm (interviewScheduleConfirm.jsp, Hanwha_HTSV) -
 * Xác nhận kế hoạch phỏng vấn: hồ sơ đã lên lịch (REC_TYPE = 3), lọc theo Chưa/Đã xác nhận; dòng chưa xác nhận
 * được sửa thời gian/địa điểm rồi bấm "Xác nhận" (CONFIRM = 1). Ứng viên đã có kết quả phỏng vấn thì không sửa được.
 * Tiền tố id/class: "iscf".
 */
@Component({
  selector: 'app-interview-schedule-confirm',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzDatePickerModule, NzModalModule, TranslatePipe, RecCandidateDetailComponent, RecAffirmListComponent,
  ],
  templateUrl: './interview-schedule-confirm.component.html',
  styleUrl: './interview-schedule-confirm.component.css',
})
export class InterviewScheduleConfirmComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly CONFIRM = ISCF_CONFIRM;
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  searchConfirm: string = ISCF_CONFIRM.NO;
  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);

  readonly rows = signal<IscfRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly checked = signal<Set<string>>(new Set());
  pageIndex = 1;
  pageSize = 50;

  detailVisible = false;
  detailNo: string | null = null;
  affirmVisible = false;
  affirmEmployeeNo: string | null = null;

  constructor(
    private readonly api: InterviewScheduleConfirmService,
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

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  isEditable(row: IscfRow): boolean {
    return (row.confirm ?? ISCF_CONFIRM.NO) === ISCF_CONFIRM.NO;
  }

  // ==================== Danh sách ====================

  search(): void {
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: this.searchPostType,
      finalEduCode: this.searchFinalEdu,
      confirm: this.searchConfirm,
    };
    this.loading.set(true);
    this.api.getList(criteria).subscribe({
      next: (res) => {
        this.loading.set(false);
        if (!res.success) {
          this.message.error(this.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          return;
        }
        this.rows.set((res.data ?? []).map((r) => ({ ...r, timeDate: this.parseDateTime(r.interviewTime) })));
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

  isChecked(row: IscfRow): boolean {
    return !!row.recEmployeeNo && this.checked().has(row.recEmployeeNo);
  }

  toggle(row: IscfRow, value: boolean): void {
    if (!row.recEmployeeNo) return;
    const next = new Set(this.checked());
    if (value) next.add(row.recEmployeeNo);
    else next.delete(row.recEmployeeNo);
    this.checked.set(next);
  }

  get allChecked(): boolean {
    const rows = this.rows();
    return rows.length > 0 && rows.every((r) => this.isChecked(r));
  }

  get someChecked(): boolean {
    return this.checked().size > 0 && !this.allChecked;
  }

  toggleAll(value: boolean): void {
    this.checked.set(value ? new Set(this.rows().map((r) => r.recEmployeeNo!).filter(Boolean)) : new Set());
  }

  // ==================== Xác nhận ====================

  confirm(): void {
    const selected = this.rows().filter((r) => this.isChecked(r));
    if (!selected.length) {
      this.message.warning(this.t('hrm.recruit.msg.selectCandidate', 'Vui lòng chọn ứng viên!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doConfirm(selected),
    });
  }

  private doConfirm(selected: IscfRow[]): void {
    const candidates = selected.map((r) => ({
      recEmployeeNo: r.recEmployeeNo!,
      interviewTime: r.timeDate ? formatDate(r.timeDate, 'dd/MM/yyyy HH:mm', 'en-US') : '',
      interviewAddress: r.interviewAddress ?? '',
    }));
    this.saving.set(true);
    this.api.confirm(candidates).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          const who = res.errorCode === 'INTERVIEW_STARTED'
            ? this.rows().find((r) => r.recEmployeeNo === res.errorMessage)?.empName : null;
          this.message.error(this.common.errorText(res) + (who ? ` (${who})` : ''));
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

  openDetail(row: IscfRow): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  openAffirm(row: IscfRow): void {
    this.affirmEmployeeNo = row.recEmployeeNo ?? null;
    this.affirmVisible = true;
  }

  /** dd/MM/yyyy HH:mm → Date. */
  private parseDateTime(s: string | null | undefined): Date | null {
    const m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})(?:\s+(\d{1,2}):(\d{2}))?$/.exec((s ?? '').trim());
    if (!m) return null;
    const d = new Date(+m[3], +m[2] - 1, +m[1], +(m[4] ?? 0), +(m[5] ?? 0));
    return isNaN(d.getTime()) ? null : d;
  }
}
