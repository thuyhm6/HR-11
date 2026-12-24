import { CommonModule, formatDate } from '@angular/common';
import { Component, DestroyRef, OnInit, computed, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { catchError, map, of, switchMap } from 'rxjs';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { TabService } from '../shell/tab.service';
import { PaParamDataTempRow } from '../view-pa-input-item-data/view-pa-input-item-data.model';
import { ViewPaInputItemDataService } from '../view-pa-input-item-data/view-pa-input-item-data.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'pa.inputItemData.importConfirmTitle', 'pa.inputItemData.configItem', 'pa.inputItemData.importValidCount',
  'pa.inputItemData.importErrorCount', 'pa.inputItemData.importNoError', 'pa.inputItemData.importHasError',
  'pa.inputItemData.importFileErrors', 'pa.inputItemData.importErrorOnly', 'pa.inputItemData.importLine',
  'pa.inputItemData.importErrorMsg', 'pa.inputItemData.empId', 'pa.inputItemData.localName',
  'pa.inputItemData.returnValue', 'pa.inputItemData.remark',
  'common.startDate', 'common.endDate', 'common.status', 'common.error', 'hrm.uniform.import.ok',
  'common.confirm', 'al.btn.cancel', 'common.totalRows', 'common.noData', 'common.loadFail',
  'common.saveSuccess', 'common.saveFail',
];

/** Route của chính trang này - dùng tìm lại tab để đóng. */
const SELF_ROUTE = '/view-import-excel-temp-pa-param-list';

/**
 * Tab Xác nhận import Excel dữ liệu tiêu chuẩn (tương ứng trang gốc /pa/salary/viewImportExcelTempPaParamList).
 * Mở từ ViewPaInputItemDataComponent sau khi upload file thành công (dữ liệu đã nằm ở PA_PARAM_DATA_TEMP):
 * - Gọi /importTemp/validate (PR_VALID_TEMP_PAPARAM_DATA) đánh dấu dòng lỗi - CHƯA ghi bảng chính thức,
 *   rồi tải toàn bộ dòng temp để hiển thị kèm trạng thái/nội dung lỗi.
 * - Xác nhận: chỉ cho phép khi không có lỗi -> /importTemp/save (PR_IMPORT_PAPARAM_DATA) ghi bảng chính thức,
 *   báo trang nhập dữ liệu tải lại (importConfirmed$) rồi đóng tab này.
 * - Hủy bỏ: xóa dữ liệu temp của người upload rồi đóng tab.
 * Dùng chung service/model của ViewPaInputItemDataComponent (cùng API PaInputItemDataController) nên không
 * tạo service riêng. Component được TabRouteReuseStrategy giữ lại khi đóng tab -> tải lại theo queryParam
 * (paramNo + t đổi mỗi lần upload) thay vì chỉ ở ngOnInit.
 */
@Component({
  selector: 'app-view-import-excel-temp-pa-param-list',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule,
    FormsModule,
    NzAlertModule,
    NzButtonModule,
    NzCardModule,
    NzCheckboxModule,
    NzTableModule,
    NzTagModule,
    TranslatePipe,
  ],
  templateUrl: './view-import-excel-temp-pa-param-list.component.html',
  styleUrl: './view-import-excel-temp-pa-param-list.component.css',
})
export class ViewImportExcelTempPaParamListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly paramNo = signal<string | null>(null);
  readonly paramName = signal('');
  readonly fileErrors = signal<string[]>([]);
  readonly rows = signal<PaParamDataTempRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly cancelling = signal(false);
  /** Lỗi hệ thống khi kiểm tra / tải dữ liệu (khác lỗi theo dòng). */
  readonly systemError = signal<string | null>(null);
  readonly errorOnly = signal(false);

  readonly errorCount = computed(() => this.rows().filter((r) => this.isErrorRow(r)).length);
  readonly validCount = computed(() => this.rows().length - this.errorCount());
  readonly hasError = computed(
    () => !!this.systemError() || this.errorCount() > 0 || this.fileErrors().length > 0,
  );
  readonly canConfirm = computed(
    () => !this.loading() && !this.hasError() && this.rows().length > 0 && !!this.paramNo(),
  );
  readonly displayRows = computed(() =>
    this.errorOnly() ? this.rows().filter((r) => this.isErrorRow(r)) : this.rows(),
  );

  private sourceTabPath: string | null = null;

  constructor(
    private readonly api: ViewPaInputItemDataService,
    private readonly route: ActivatedRoute,
    private readonly tabs: TabService,
    private readonly message: NzMessageService,
    private readonly destroyRef: DestroyRef,
    readonly i18n: I18nService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.route.queryParamMap.pipe(takeUntilDestroyed(this.destroyRef)).subscribe((params) => {
      const paramNo = params.get('paramNo');
      this.paramNo.set(paramNo);
      const ctx = this.api.importContext();
      const sameCtx = !!ctx && ctx.paramNo === paramNo;
      this.paramName.set(sameCtx ? ctx!.paramName : '');
      this.fileErrors.set(sameCtx ? ctx!.fileErrors : []);
      this.sourceTabPath = sameCtx ? ctx!.sourceTabPath : null;
      this.errorOnly.set(false);
      this.load();
    });
  }

  /** Kiểm tra temp (đánh dấu dòng lỗi) rồi tải toàn bộ dòng temp để hiển thị. */
  load(): void {
    const paramNo = this.paramNo();
    this.rows.set([]);
    this.systemError.set(null);
    if (!paramNo) return;
    this.loading.set(true);
    this.api.validateImportTemp(paramNo).pipe(
      map((res) => (res.success ? null : res.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'))),
      catchError(() => of(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'))),
      switchMap((sysErr) => {
        this.systemError.set(sysErr);
        return this.api.getImportTempList();
      }),
    ).subscribe({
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
    const paramNo = this.paramNo();
    if (!paramNo || !this.canConfirm()) return;
    this.saving.set(true);
    this.api.saveImportTemp(paramNo).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (!res.success) {
          // Package kiểm tra lại khi ghi - có lỗi thì tải lại để hiển thị dòng lỗi mới nhất
          this.message.error(res.error || res.message || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
          this.load();
          return;
        }
        this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.api.importConfirmed$.next(paramNo);
        this.closeSelf();
      },
      error: (err) => {
        this.saving.set(false);
        this.message.error(err?.error?.error || err?.error?.message || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  /** Hủy bỏ: xóa dữ liệu temp (lỗi xóa không chặn việc đóng tab - lần upload sau cũng xóa temp cũ). */
  cancel(): void {
    this.cancelling.set(true);
    this.api.clearImportTemp().subscribe({
      next: () => {
        this.cancelling.set(false);
        this.closeSelf();
      },
      error: () => {
        this.cancelling.set(false);
        this.closeSelf();
      },
    });
  }

  /** Đóng tab này và quay lại tab trang nhập dữ liệu (nếu còn mở). */
  private closeSelf(): void {
    this.api.importContext.set(null);
    const active = this.tabs.activePath();
    const selfPath = active.startsWith(SELF_ROUTE)
      ? active
      : this.tabs.tabs().find((t) => t.path.startsWith(SELF_ROUTE))?.path;
    const source = this.sourceTabPath;
    if (selfPath) this.tabs.closeTab(selfPath);
    if (source && this.tabs.tabs().some((t) => t.path === source)) this.tabs.switchTab(source);
  }

  isErrorRow(r: PaParamDataTempRow): boolean {
    return !!r.uploadErrorMsg?.trim() || r.resultFlag === 'E';
  }

  /** 'YYYY-MM-DD' -> 'dd/MM/yyyy'; chưa quy đổi được (tháng sai định dạng) thì hiện nguyên tháng MMYYYY. */
  displayDate(iso: string | null | undefined, month: string | null | undefined): string {
    if (iso && iso.length >= 10) {
      const [y, m, d] = iso.substring(0, 10).split('-').map((v) => parseInt(v, 10));
      if (![y, m, d].some((v) => Number.isNaN(v))) return formatDate(new Date(y, m - 1, d), 'dd/MM/yyyy', 'vi');
    }
    return month ?? '';
  }

  formatNumber(value: string | null | undefined): string {
    if (value == null || value === '') return '';
    const n = Number(String(value).replace(/,/g, ''));
    return Number.isNaN(n) ? value : `${n}`.replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  }
}
