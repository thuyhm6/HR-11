import { CommonModule, formatDate } from '@angular/common';
import { Component, DestroyRef, OnInit, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { Subject, debounceTime, distinctUntilChanged, switchMap, of, catchError } from 'rxjs';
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
import { CPNY_HAE, REC_COMMON_I18N_KEYS } from '../shared/recruit/recruit-common.model';
import { RecruitCommonService } from '../shared/recruit/recruit-common.service';
import { RecCandidateDetailComponent } from '../shared/recruit/rec-candidate-detail/rec-candidate-detail.component';
import {
  ISC_MAX_INTERVIEWER, ISC_STEP_MINUTES, Interviewer, IscRow, RecSearchCriteria,
} from './interview-schedule.model';
import { InterviewScheduleService } from './interview-schedule.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  ...REC_COMMON_I18N_KEYS,
  'hrm.interviewSchedule.saveInterviewer.k', 'hrm.interviewSchedule.interviewer.k', 'edu.planManager.QINGCHU.a',
  'ess.message.all_reaction', 'hrm.recruit.schedule.selectInterviewer', 'hrm.recruit.schedule.applyAllHint',
  'hrm.recruit.level', 'edu.planManager.GONGHAO.a', 'hr.empinfo.name', 'public.title.deptName',
  'ess.trans.title.postGradeName', 'org.title.INPUT_KEY_SELECT', 'hrm.recruit.msg.selectCandidate',
  'hrm.recruit.msg.noInterviewer',
];

/**
 * Bản Angular của /hrm/recruit/interviewSchedule (interviewSchedule.jsp, Hanwha_HTSV) - Sắp xếp phỏng vấn:
 * hồ sơ đã chọn "Sắp xếp phỏng vấn" (REC_TYPE = 1) → nhập thời gian / địa điểm cho từng người (hoặc áp dụng
 * hàng loạt, mỗi người cách nhau 20 phút) + chọn tối đa 5 cấp người phỏng vấn → Lưu (tạo REC_INTERVIEW,
 * REC_AFFIRM, chuyển REC_TYPE = 3). Tiền tố id/class: "isc".
 */
@Component({
  selector: 'app-interview-schedule',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzTableModule, NzCardModule, NzInputModule, NzSelectModule, NzButtonModule,
    NzDatePickerModule, NzModalModule, TranslatePipe, RecCandidateDetailComponent,
  ],
  templateUrl: './interview-schedule.component.html',
  styleUrl: './interview-schedule.component.css',
})
export class InterviewScheduleComponent implements OnInit {
  private readonly destroyRef = inject(DestroyRef);

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly levels = Array.from({ length: ISC_MAX_INTERVIEWER }, (_, i) => i);
  readonly cpnyId = signal('');

  // ── Tìm kiếm ──
  searchKeyword = '';
  searchPostType: string | null = null;
  searchFinalEdu: string | null = null;
  readonly postTypeOptions = signal<CodeItem[]>([]);
  readonly finalEduOptions = signal<CodeItem[]>([]);

  // ── Áp dụng hàng loạt ──
  allTime: Date | null = null;
  allAddress = '';

  readonly rows = signal<IscRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly checked = signal<Set<string>>(new Set());
  pageIndex = 1;
  pageSize = 50;

  // ── Người phỏng vấn (5 cấp) ──
  readonly interviewerOptions = signal<Interviewer[][]>(this.levels.map(() => []));
  readonly interviewerSearching = signal<boolean[]>(this.levels.map(() => false));
  selectedInterviewerIds: (string | null)[] = this.levels.map(() => null);
  selectedInterviewers: (Interviewer | null)[] = this.levels.map(() => null);
  private readonly searchSubjects = this.levels.map(() => new Subject<string>());

  detailVisible = false;
  detailNo: string | null = null;

  constructor(
    private readonly api: InterviewScheduleService,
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
    this.searchSubjects.forEach((subject, idx) => {
      subject
        .pipe(
          debounceTime(300),
          distinctUntilChanged(),
          switchMap((kw) => {
            this.setSearching(idx, true);
            return kw.trim()
              ? this.api.searchInterviewer(kw.trim()).pipe(catchError(() => of({ success: false, data: [] as Interviewer[] })))
              : of({ success: true, data: [] as Interviewer[] });
          }),
          takeUntilDestroyed(this.destroyRef),
        )
        .subscribe((res) => {
          this.setSearching(idx, false);
          const list = res.data ?? [];
          // Giữ lại người đang chọn trong danh sách để nz-select vẫn hiển thị nhãn
          const current = this.selectedInterviewers[idx];
          const merged = current && !list.some((p) => p.personId === current.personId) ? [current, ...list] : list;
          this.interviewerOptions.update((opts) => opts.map((o, i) => (i === idx ? merged : o)));
        });
    });
  }

  get isHae(): boolean {
    return this.cpnyId() === CPNY_HAE;
  }

  private t(key: string, fallback: string): string {
    return this.i18n.t(key, fallback);
  }

  // ==================== Danh sách ====================

  search(): void {
    const criteria: RecSearchCriteria = {
      keyword: this.searchKeyword.trim(),
      postTypeCode: this.isHae ? null : this.searchPostType,
      finalEduCode: this.searchFinalEdu,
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

  isChecked(row: IscRow): boolean {
    return !!row.recEmployeeNo && this.checked().has(row.recEmployeeNo);
  }

  toggle(row: IscRow, value: boolean): void {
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

  /** Sửa thời gian/địa điểm thì tự đánh dấu chọn dòng đó. */
  onRowEdited(row: IscRow): void {
    this.toggle(row, true);
  }

  // ==================== Áp dụng hàng loạt ====================

  clearAll(): void {
    this.allTime = null;
    this.allAddress = '';
  }

  /** Áp dụng thời gian/địa điểm cho các dòng đã chọn - mỗi người sau cộng thêm 20 phút (viewInterviewSchdule_feedback). */
  applyAll(): void {
    const selected = this.rows().filter((r) => this.isChecked(r));
    if (!selected.length) {
      this.message.warning(this.t('hrm.recruit.msg.selectCandidate', 'Vui lòng chọn ứng viên!'));
      return;
    }
    let time = this.allTime ? new Date(this.allTime.getTime()) : null;
    for (const row of selected) {
      row.timeDate = time ? new Date(time.getTime()) : null;
      row.interviewAddress = this.allAddress;
      if (time) time = new Date(time.getTime() + ISC_STEP_MINUTES * 60_000);
    }
    this.rows.set([...this.rows()]);
  }

  // ==================== Người phỏng vấn ====================

  onInterviewerSearch(idx: number, keyword: string): void {
    this.searchSubjects[idx].next(keyword ?? '');
  }

  onInterviewerChange(idx: number, personId: string | null): void {
    this.selectedInterviewerIds[idx] = personId;
    this.selectedInterviewers[idx] = personId
      ? this.interviewerOptions()[idx].find((p) => p.personId === personId) ?? null
      : null;
  }

  interviewerLabel(p: Interviewer): string {
    return `${p.empId ?? ''} - ${p.localName ?? ''}`;
  }

  private setSearching(idx: number, value: boolean): void {
    this.interviewerSearching.update((arr) => arr.map((v, i) => (i === idx ? value : v)));
  }

  // ==================== Lưu ====================

  save(): void {
    const selected = this.rows().filter((r) => this.isChecked(r));
    if (!selected.length) {
      this.message.warning(this.t('hrm.recruit.msg.selectCandidate', 'Vui lòng chọn ứng viên!'));
      return;
    }
    const affirmorIds = this.selectedInterviewerIds.filter((id): id is string => !!id);
    if (!affirmorIds.length) {
      this.message.warning(this.t('hrm.recruit.msg.noInterviewer', 'Vui lòng chọn ít nhất một người phỏng vấn!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.t('common.confirm', 'Xác nhận'),
      nzContent: this.t('zxc.hr.viewEvaluate.title.SAVE_CONFIRM', 'Đồng ý lưu không?'),
      nzOkText: this.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doSave(selected, affirmorIds),
    });
  }

  private doSave(selected: IscRow[], affirmorIds: string[]): void {
    const candidates = selected.map((r) => ({
      recEmployeeNo: r.recEmployeeNo!,
      interviewTime: r.timeDate ? formatDate(r.timeDate, 'dd/MM/yyyy HH:mm', 'en-US') : '',
      interviewAddress: r.interviewAddress ?? '',
    }));
    this.saving.set(true);
    this.api.save({ candidates, affirmorIds }).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          this.message.error(this.common.errorText(res));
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

  openDetail(row: IscRow): void {
    this.detailNo = row.recEmployeeNo ?? null;
    this.detailVisible = true;
  }

  /** dd/MM/yyyy HH:mm → Date. */
  private parseDateTime(s: string | null | undefined): Date | null {
    const m = /^(\d{1,2})\/(\d{1,2})\/(\d{4})(?:\s+(\d{1,2}):(\d{2}))?$/.exec((s ?? '').trim());
    if (!m) return null;
    const d = new Date(+m[3], +m[2] - 1, +m[1], +(m[4] ?? 0), +(m[5] ?? 0));
    return isNaN(d.getTime()) ? null : d;
  }
}
