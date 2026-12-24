import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalService } from 'ng-zorro-antd/modal';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { PaWorkerSalaryTableDto } from './view-pa-worker-salary-table.model';
import { ViewPaWorkerSalaryTableService } from './view-pa-worker-salary-table.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Key dùng lại từ bản JSP gốc (pa.viewPaMain.PaWorkerSalaryTable.*, ...) + key mới pa.workerSalaryTable.division.*. */
const I18N_KEYS = [
  'common.search', 'common.confirm', 'common.cancel', 'common.loadFail', 'common.saveSuccess', 'common.saveFail',
  'common.totalRows', 'org.title.status',
  'zxc.pa.insurance.title.BASE_MONTH',
  'ess.affirmApply.title.remark.jinxingzhong', 'ess.affirmApply.title.remark.yiquxiao',
  'button.updateAndSave', 'button.addAndSave',
  'ess.message.confirm_sava', 'org.title.IS_SELECT_EXECUTE',
  'ar.viewPaArSummaryForManageList.QINGXUANZEBAOCUNSHUJU.b',
  'alert.message.pa.insurance.endMonthIsBeforeStartDate',
  'pa.viewPaPayObj.MEIYOUCHAZHAODESHUJU.C',
  'pa.viewPaMain.PaWorkerSalaryTable.Division', 'pa.viewPaMain.PaWorkerSalaryTable.Gross',
  'pa.viewPaMain.PaWorkerSalaryTable.Basic', 'pa.viewPaMain.PaWorkerSalaryTable.TotalAllowance',
  'pa.viewPaMain.PaWorkerSalaryTable.FullAttend', 'pa.viewPaMain.PaWorkerSalaryTable.Transportation',
  'pa.viewPaMain.PaWorkerSalaryTable.Long_Attendance', 'pa.viewPaMain.PaWorkerSalaryTable.StartMonth',
  'pa.viewPaMain.PaWorkerSalaryTable.EndMonth', 'pa.viewPaMain.PaWorkerSalaryTable.StartMonthNotChange',
  'pa.viewPaMain.PaWorkerSalaryTable.EndMonthNotChange',
  'pa.workerSalaryTable.division.1', 'pa.workerSalaryTable.division.2', 'pa.workerSalaryTable.division.3',
  'pa.workerSalaryTable.division.4', 'pa.workerSalaryTable.division.5', 'pa.workerSalaryTable.division.6',
  'pa.workerSalaryTable.division.7', 'pa.workerSalaryTable.division.8', 'pa.workerSalaryTable.division.9',
];

/** Nhãn mặc định (tiếng Việt) cho DIVISION - bản JSP gốc hardcode tiếng Anh. */
const DIVISION_FALLBACK: Record<number, string> = {
  1: 'Thử việc', 2: '2~3 tháng', 3: '4~6 tháng', 4: '7~12 tháng',
  5: '1 năm ~', 6: '2 năm ~', 7: '3 năm ~', 8: '4 năm ~', 9: '5 năm ~',
};

/** Dòng đang chỉnh sửa trên bảng. */
interface WorkerSalaryRow {
  seq: number | null;
  division: number | null;
  basic: number | null;
  fullAttend: number | null;
  transportation: number | null;
  longAttendance: number | null;
  startDate: Date | null;
  endDate: Date | null;
  /** Giá trị gốc 'MMYYYY' từ DB - dùng kiểm tra "chưa đổi tháng" khi Add And Save (giống HIDDEN_START_MONTH bản gốc). */
  origStartMonth: string | null;
  origEndMonth: string | null;
  checked: boolean;
}

/**
 * Bản Angular của pa/workManagement/viewPaWorkerSalaryTable.jsp (Hanwha_HTSV) - bảng lương công nhân theo
 * thâm niên (PA_WORKER_SALARY_TABLE).
 * - Tra cứu theo Tháng chuẩn + Trạng thái (1: đang tiến hành, 0: đã hủy).
 * - Sửa trực tiếp trên bảng: Basic / Full Attend / Transportation / Long Attendance / Start Month / End Month;
 *   Gross và Total Allowance tự tính lại (giống changeNumber() bản gốc); sửa dòng nào tự tick dòng đó.
 * - Update And Save: cập nhật các dòng được tick theo SEQ.
 * - Add And Save: hủy (ACTIVITY=0) toàn bộ bảng hiện hành rồi thêm mới tất cả các dòng đang hiển thị với
 *   tháng bắt đầu/kết thúc mới (bắt buộc đổi tháng so với giá trị cũ, giống bản gốc).
 */
@Component({
  selector: 'app-view-pa-worker-salary-table',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzSelectModule,
    NzDatePickerModule,
    NzInputNumberModule,
    NzButtonModule,
    NzCheckboxModule,
    NzAlertModule,
    TranslatePipe,
  ],
  templateUrl: './view-pa-worker-salary-table.component.html',
  styleUrl: './view-pa-worker-salary-table.component.css',
})
export class ViewPaWorkerSalaryTableComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<WorkerSalaryRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly errorMessage = signal<string | null>(null);

  readonly allChecked = computed(() => this.rows().length > 0 && this.rows().every((r) => r.checked));
  readonly indeterminate = computed(() => !this.allChecked() && this.rows().some((r) => r.checked));

  searchMonth: Date | null = new Date();
  searchActivity = 1;

  readonly formatterNumber = (v: number | null): string =>
    v === null || v === undefined || (v as unknown) === '' ? '' : String(v).replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  readonly parserNumber = (v: string): number => Number((v ?? '').replace(/,/g, ''));

  constructor(
    private readonly api: ViewPaWorkerSalaryTableService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.search();
  }

  // ==================== Tra cứu ====================

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api.getList(this.toYyyyMm(this.searchMonth), this.searchActivity).subscribe({
      next: (list) => {
        this.rows.set((list ?? []).map((d) => this.toRow(d)));
        this.loading.set(false);
      },
      error: (err) => {
        this.errorMessage.set(err?.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.rows.set([]);
        this.loading.set(false);
      },
    });
  }

  // ==================== Chọn dòng / tính toán ====================

  /** Đổi trạng thái tick tại chỗ (giữ nguyên object để *ngFor không render lại dòng → không mất focus ô đang nhập),
   *  rồi set mảng mới để các computed (allChecked/indeterminate) tính lại. */
  onAllChecked(checked: boolean): void {
    const list = this.rows();
    list.forEach((r) => (r.checked = checked));
    this.rows.set([...list]);
  }

  onItemChecked(row: WorkerSalaryRow, checked: boolean): void {
    row.checked = checked;
    this.rows.set([...this.rows()]);
  }

  /** Sửa ô nào thì tự tick dòng đó (giống onChange bản gốc). */
  markChanged(row: WorkerSalaryRow): void {
    if (!row.checked) this.onItemChecked(row, true);
  }

  /** Kiểm tra tháng kết thúc ngay khi chọn (checkStartMonthAndEndMonth bản gốc). */
  onEndMonthChange(row: WorkerSalaryRow): void {
    this.markChanged(row);
    if (this.isEndBeforeStart(row)) {
      this.message.error(this.endBeforeStartMsg());
    }
  }

  totalAllowance(row: WorkerSalaryRow): number {
    return (row.fullAttend ?? 0) + (row.transportation ?? 0) + (row.longAttendance ?? 0);
  }

  gross(row: WorkerSalaryRow): number {
    return (row.basic ?? 0) + this.totalAllowance(row);
  }

  divisionLabel(division: number | null): string {
    if (division === null || division === undefined) return '';
    return this.i18n.t(`pa.workerSalaryTable.division.${division}`, DIVISION_FALLBACK[division] ?? String(division));
  }

  // ==================== Update And Save ====================

  updateAndSave(): void {
    const selected = this.rows().filter((r) => r.checked);
    if (selected.length === 0) {
      this.message.warning(this.i18n.t('ar.viewPaArSummaryForManageList.QINGXUANZEBAOCUNSHUJU.b', 'Xin chọn dữ liệu cần lưu'));
      return;
    }
    if (selected.some((r) => this.isEndBeforeStart(r))) {
      this.message.error(this.endBeforeStartMsg());
      return;
    }
    this.confirm(this.i18n.t('ess.message.confirm_sava', 'Đồng ý lưu không?'), () => {
      this.saving.set(true);
      this.api.update(selected.map((r) => this.toDto(r))).subscribe({
        next: (res) => this.onSaved(res?.message),
        error: (err) => this.onSaveError(err),
      });
    });
  }

  // ==================== Add And Save ====================

  addAndSave(): void {
    const all = this.rows();
    if (all.length === 0) {
      this.message.warning(this.i18n.t('ar.viewPaArSummaryForManageList.QINGXUANZEBAOCUNSHUJU.b', 'Xin chọn dữ liệu cần lưu'));
      return;
    }
    // Bản gốc: tháng bắt đầu / kết thúc của mọi dòng phải khác giá trị cũ mới cho thêm phiên bản mới.
    if (all.some((r) => this.sameMonth(this.toMmYyyy(r.startDate), r.origStartMonth))) {
      this.message.error(this.i18n.t('pa.viewPaMain.PaWorkerSalaryTable.StartMonthNotChange',
        'Tháng bắt đầu chưa thay đổi, vui lòng đổi tháng bắt đầu rồi lưu!'));
      return;
    }
    if (all.some((r) => this.sameMonth(this.toMmYyyy(r.endDate), r.origEndMonth))) {
      this.message.error(this.i18n.t('pa.viewPaMain.PaWorkerSalaryTable.EndMonthNotChange',
        'Tháng kết thúc chưa thay đổi, vui lòng đổi tháng kết thúc rồi lưu!'));
      return;
    }
    if (all.some((r) => this.isEndBeforeStart(r))) {
      this.message.error(this.endBeforeStartMsg());
      return;
    }
    this.confirm(this.i18n.t('org.title.IS_SELECT_EXECUTE', 'Đồng ý thực hiện không?'), () => {
      this.saving.set(true);
      this.api.add(all.map((r) => ({ ...this.toDto(r), seq: null }))).subscribe({
        next: (res) => {
          // Sau khi thêm phiên bản mới, bảng cũ đã bị hủy → xem lại danh sách đang tiến hành.
          this.searchActivity = 1;
          this.onSaved(res?.message);
        },
        error: (err) => this.onSaveError(err),
      });
    });
  }

  // ==================== Helpers ====================

  private confirm(content: string, onOk: () => void): void {
    this.modal.confirm({
      nzTitle: this.i18n.t('common.confirm', 'Xác nhận'),
      nzContent: content,
      nzOkText: this.i18n.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: onOk,
    });
  }

  private onSaved(msg?: string): void {
    this.saving.set(false);
    this.message.success(msg || this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
    this.search();
  }

  private onSaveError(err: { error?: { error?: string } }): void {
    this.saving.set(false);
    this.message.error(err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
  }

  private endBeforeStartMsg(): string {
    return this.i18n.t('alert.message.pa.insurance.endMonthIsBeforeStartDate',
      'Tháng kết thúc không được sớm hơn tháng bắt đầu, xin nhập lại!');
  }

  private isEndBeforeStart(row: WorkerSalaryRow): boolean {
    if (!row.startDate || !row.endDate) return false;
    const s = row.startDate.getFullYear() * 12 + row.startDate.getMonth();
    const e = row.endDate.getFullYear() * 12 + row.endDate.getMonth();
    return e < s;
  }

  /** Giống parseInt(a) == parseInt(b) bản gốc: ô rỗng (NaN) không bao giờ bị coi là "chưa đổi". */
  private sameMonth(a: string | null, b: string | null): boolean {
    return !!a && !!b && a === b;
  }

  private toRow(d: PaWorkerSalaryTableDto): WorkerSalaryRow {
    return {
      seq: d.seq,
      division: d.division,
      basic: d.basic,
      fullAttend: d.fullAttend,
      transportation: d.transportation,
      longAttendance: d.longAttendance,
      startDate: this.parseMmYyyy(d.startMonth),
      endDate: this.parseMmYyyy(d.endMonth),
      origStartMonth: d.startMonth || null,
      origEndMonth: d.endMonth || null,
      checked: false,
    };
  }

  private toDto(r: WorkerSalaryRow): PaWorkerSalaryTableDto {
    return {
      seq: r.seq,
      division: r.division,
      basic: r.basic,
      fullAttend: r.fullAttend,
      transportation: r.transportation,
      longAttendance: r.longAttendance,
      startMonth: this.toMmYyyy(r.startDate),
      endMonth: this.toMmYyyy(r.endDate),
    };
  }

  /** 'MMYYYY' → Date (ngày 1). */
  private parseMmYyyy(v: string | null): Date | null {
    if (!v || v.length !== 6) return null;
    const m = parseInt(v.substring(0, 2), 10);
    const y = parseInt(v.substring(2), 10);
    return m >= 1 && m <= 12 && y ? new Date(y, m - 1, 1) : null;
  }

  private toMmYyyy(d: Date | null): string | null {
    return d ? String(d.getMonth() + 1).padStart(2, '0') + d.getFullYear() : null;
  }

  private toYyyyMm(d: Date | null): string | null {
    return d ? d.getFullYear() + String(d.getMonth() + 1).padStart(2, '0') : null;
  }
}
