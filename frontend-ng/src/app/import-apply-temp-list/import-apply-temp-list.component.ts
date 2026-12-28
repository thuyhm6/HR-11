import { CommonModule } from '@angular/common';
import { Component, computed, effect, inject, signal, untracked } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { TabService } from '../shell/tab.service';
import { ImportApplyTempRow, ImportApplyType } from './import-apply-temp-list.model';
import { ImportApplyTempListService } from './import-apply-temp-list.service';

const I18N_KEYS = [
  'impOt.title', 'impOt.line', 'impOt.fullName', 'impOt.otDate', 'impOt.fromTime', 'impOt.toTime', 'impOt.totalMonth',
  'impOt.otLimit', 'impOt.deductYn', 'impOt.specialYn', 'impOt.validationResult', 'impOt.uploadBy', 'impOt.uploadTime',
  'impAtt.title', 'impAtt.leaveType', 'impAtt.startDate', 'impAtt.startTime', 'impAtt.endDate', 'impAtt.endTime',
  'impAtt.duration', 'impOt.onlyError', 'pa.inputItemData.importValidCount', 'pa.inputItemData.importErrorCount',
  'pa.inputItemData.importNoError', 'pa.inputItemData.importHasError', 'pa.inputItemData.importFileErrors',
  'hrm.uniform.import.ok', 'common.empId', 'common.deptName', 'common.hours', 'common.reason', 'common.status',
  'common.error', 'common.yes', 'common.no', 'common.confirm', 'common.totalRows', 'common.noData', 'common.loadFail',
  'common.saveSuccess', 'common.saveFail',
];

/**
 * Kết quả nhập Excel đơn tăng ca / nghỉ phép - thay trang Thymeleaf đã gỡ viewImportOtTempList / viewImportAttendanceTempList.
 * Upload mới chỉ ghi vào bảng tạm (đã kiểm tra từng dòng); bấm Xác nhận mới tạo đơn. Còn dòng lỗi thì không cho xác nhận:
 * procedure nghỉ phép từ chối cả lô, procedure tăng ca bỏ dòng lỗi rồi xóa luôn khỏi bảng tạm.
 */
@Component({
  selector: 'app-import-apply-temp-list',
  standalone: true,
  imports: [
    CommonModule, FormsModule, NzAlertModule, NzButtonModule, NzCardModule, NzCheckboxModule, NzTableModule, NzTagModule,
    TableQuickFilterDirective, TranslatePipe,
  ],
  templateUrl: './import-apply-temp-list.component.html',
  styleUrl: './import-apply-temp-list.component.css',
})
export class ImportApplyTempListComponent {
  private readonly api = inject(ImportApplyTempListService);
  private readonly tabs = inject(TabService);
  private readonly message = inject(NzMessageService);
  private readonly i18n = inject(I18nService);

  readonly type: ImportApplyType = inject(ActivatedRoute).snapshot.data['importType'] === 'leave' ? 'leave' : 'ot';
  readonly isOt = this.type === 'ot';
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  private readonly context = this.api.contexts[this.type];

  readonly rows = signal<ImportApplyTempRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly systemError = signal<string | null>(null);
  readonly errorOnly = signal(false);

  readonly fileErrors = computed(() => this.context()?.fileErrors ?? []);
  readonly errorCount = computed(() => this.rows().filter((r) => this.isErrorRow(r)).length);
  readonly validCount = computed(() => this.rows().length - this.errorCount());
  readonly hasError = computed(() => this.errorCount() > 0 || this.fileErrors().length > 0);
  readonly canConfirm = computed(
    () => !this.loading() && !this.systemError() && !this.hasError() && this.rows().length > 0,
  );
  readonly displayRows = computed(() => (this.errorOnly() ? this.rows().filter((r) => this.isErrorRow(r)) : this.rows()));

  constructor() {
    this.i18n.loadKeys(I18N_KEYS);
    effect(() => {
      this.context();
      untracked(() => this.load());
    });
  }

  load(): void {
    this.rows.set([]);
    this.errorOnly.set(false);
    this.systemError.set(null);
    this.loading.set(true);
    this.api.getList(this.type).subscribe({
      next: (rows) => {
        this.rows.set(rows ?? []);
        this.loading.set(false);
      },
      error: () => {
        this.systemError.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.loading.set(false);
      },
    });
  }

  confirm(): void {
    if (!this.canConfirm() || this.saving()) return;
    this.saving.set(true);
    this.api.save(this.type).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res?.success) {
          // Procedure kiểm tra lại khi lưu -> tải lại để hiện lỗi mới nhất
          this.message.error(res?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'), { nzDuration: 6000 });
          this.load();
          return;
        }
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        const ctx = this.context();
        this.rows.set([]);
        ctx?.onSaved();
        this.tabs.closeTab(this.tabs.activePath());
        if (ctx) this.tabs.switchTab(ctx.sourceTabPath);
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  isErrorRow(r: ImportApplyTempRow): boolean {
    return !!r.uploadErrorMsg?.trim() || r.resultFlag === 'E';
  }

  /** Số dòng trong file Excel (LINE_ID lưu chỉ số từ 0). */
  excelLine(r: ImportApplyTempRow): string {
    const n = parseInt(r.lineId ?? '', 10);
    return Number.isNaN(n) ? '' : String(n + 1);
  }

  /** 'yyyy-MM-dd' -> 'dd/MM/yyyy'; ngày sai định dạng thì hiện nguyên văn. */
  displayDate(value: string | null | undefined): string {
    const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value ?? '');
    return m ? `${m[3]}/${m[2]}/${m[1]}` : value ?? '';
  }
}
