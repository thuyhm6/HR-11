import { Component, effect, input, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import { Subscription } from 'rxjs';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { CodeItem, OrgDeptBusinessDto } from './view-common-org-tree-info.model';
import { ViewCommonOrgTreeInfoService } from './view-common-org-tree-info.service';

const I18N_KEYS = [
  'org.title.INSERT', 'org.title.DELETE', 'org.title.SAVE', 'org.title.exportLOtImportExcel', 'org.title.dept',
  'org.title.MAIN_BUSINESS', 'org.title.IS_DEFAULT', 'org.title.UPDATED_IP', 'org.title.UPDATE_DATE',
  'org.title.NOTSAVE_DATA', 'org.title.SAVE_CONFIRM', 'org.title.SELECT_DELETEDATA', 'button.delete.sure',
  'orgBusiness.msg.pleaseSelectDept', 'orgCommonTree.msg.pleaseSelectBusiness', 'common.stt', 'common.selectOne',
  'common.noData', 'common.totalRows', 'common.loadFail', 'common.saveFail', 'common.deleteFail', 'common.confirm',
  'common.cancel',
];

interface BusinessRow extends OrgDeptBusinessDto {
  /** Giá trị lúc tải - để chỉ gửi các dòng thực sự thay đổi. */
  origCodeNo: string | null;
  origDefault: boolean;
  checked: boolean;
}

/**
 * Quản lý nghiệp vụ của phòng ban (viewBusinessManagerInfo): sửa trực tiếp trên bảng. Khác bản gốc: nút Thêm chỉ tạo
 * dòng trên màn hình, đến khi Lưu mới insert (bản gốc insert dòng rỗng vào DB rồi xóa khi mở lại trang).
 */
@Component({
  selector: 'app-org-tree-business-panel',
  standalone: true,
  imports: [
    FormsModule, NzButtonModule, NzCheckboxModule, NzModalModule, NzSelectModule, NzTableModule,
    TableQuickFilterDirective, TranslatePipe,
  ],
  templateUrl: './org-tree-business-panel.component.html',
  styleUrl: './view-common-org-tree-info.component.css',
})
export class OrgTreeBusinessPanelComponent {
  readonly resumeNo = input.required<string | null>();
  readonly deptNo = input.required<string>();
  readonly deptName = input.required<string>();

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly codes = signal<CodeItem[]>([]);
  readonly rows = signal<BusinessRow[]>([]);
  readonly selected = signal<BusinessRow | null>(null);
  readonly loading = signal(false);
  readonly saving = signal(false);
  private loadSub?: Subscription;

  constructor(
    private readonly api: ViewCommonOrgTreeInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {
    void this.i18n.loadKeys(I18N_KEYS);
    this.api.getBusinessCodes().subscribe({
      next: (list) => this.codes.set(list ?? []),
      error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
    });
    effect((onCleanup) => {
      this.load(this.resumeNo(), this.deptNo());
      onCleanup(() => this.loadSub?.unsubscribe());
    });
  }

  private load(resumeNo: string | null, deptNo: string): void {
    this.loadSub?.unsubscribe();
    this.rows.set([]);
    this.selected.set(null);
    this.loading.set(!!resumeNo && !!deptNo);
    if (!resumeNo || !deptNo) return;
    this.loadSub = this.api.getBusinessList(resumeNo, deptNo).subscribe({
      next: (list) => {
        this.rows.set((list ?? []).map((r) => {
          const checked = r.isDefault === '1';
          return { ...r, origCodeNo: r.codeNo, origDefault: checked, checked };
        }));
        this.loading.set(false);
      },
      error: () => {
        this.loading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  /** Mã đã lưu nhưng không còn trong danh mục vẫn phải hiển thị được tên. */
  isUnknownCode(row: BusinessRow): boolean {
    return !!row.codeNo && !this.codes().some((c) => c.codeNo === row.codeNo);
  }

  add(): void {
    if (!this.resumeNo() || !this.deptNo()) {
      this.message.warning(this.i18n.t('orgBusiness.msg.pleaseSelectDept', 'Vui lòng chọn phòng ban để xem danh sách nghiệp vụ!'));
      return;
    }
    const row: BusinessRow = {
      seq: null, deptName: this.deptName(), codeNo: null, codeName: null, isDefault: '0', updatedEmpId: null,
      updatedName: null, updatedIp: null, updateDate: null, origCodeNo: null, origDefault: false, checked: false,
    };
    this.rows.update((list) => [row, ...list]);
    this.selected.set(row);
  }

  /** Mỗi phòng ban chỉ có 1 nghiệp vụ mặc định. */
  onDefaultChange(row: BusinessRow, checked: boolean): void {
    this.rows().forEach((r) => (r.checked = r === row && checked));
  }

  save(): void {
    const resumeNo = this.resumeNo();
    const changed = this.rows().filter((r) => !r.seq || r.codeNo !== r.origCodeNo || r.checked !== r.origDefault);
    if (!resumeNo || changed.length === 0) {
      this.message.info(this.i18n.t('org.title.NOTSAVE_DATA', 'Không có dữ liệu cần lưu'));
      return;
    }
    if (changed.some((r) => !r.codeNo)) {
      this.message.warning(this.i18n.t('orgCommonTree.msg.pleaseSelectBusiness', 'Vui lòng chọn công việc!'));
      return;
    }
    const deptNo = this.deptNo();
    this.confirm(this.i18n.t('org.title.SAVE_CONFIRM', 'Đồng ý lưu không?'), () => {
      this.saving.set(true);
      const payload = changed.map((r) => ({ seq: r.seq, codeNo: r.codeNo, isDefault: r.checked ? '1' : '0' }));
      this.api.saveBusiness(resumeNo, deptNo, payload).subscribe({
        next: (res) => {
          this.saving.set(false);
          this.message.success(res.message);
          this.load(this.resumeNo(), this.deptNo());
        },
        error: (err) => {
          this.saving.set(false);
          this.message.error(err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
        },
      });
    });
  }

  remove(): void {
    const row = this.selected();
    if (!row) {
      this.message.info(this.i18n.t('org.title.SELECT_DELETEDATA', 'Xin chọn dữ liệu cần xóa'));
      return;
    }
    const seq = row.seq;
    if (!seq) {
      this.dropRow(row);
      return;
    }
    this.confirm(this.i18n.t('button.delete.sure', 'Đồng ý xóa không?'), () => {
      this.api.deleteBusiness(seq).subscribe({
        next: (res) => {
          this.message.success(res.message);
          this.dropRow(row);
        },
        error: (err) => this.message.error(err?.error?.error || this.i18n.t('common.deleteFail', 'Xóa thất bại!')),
      });
    });
  }

  private dropRow(row: BusinessRow): void {
    this.rows.update((list) => list.filter((r) => r !== row));
    if (this.selected() === row) this.selected.set(null);
  }

  updatedBy(row: BusinessRow): string {
    return row.updatedEmpId ? `[${row.updatedEmpId}]${row.updatedName ?? ''} ${row.updatedIp ?? ''}` : (row.updatedIp ?? '');
  }

  exportExcel(): void {
    const saved = this.rows().filter((r) => r.seq);
    if (saved.length === 0) {
      this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
      return;
    }
    const t = (k: string, f: string) => this.i18n.t(k, f);
    const header = [
      t('common.stt', 'STT'), t('org.title.dept', 'Phòng ban'), t('org.title.MAIN_BUSINESS', 'Công việc'),
      t('org.title.IS_DEFAULT', 'Mặc định'), t('org.title.UPDATED_IP', 'Người thay đổi'),
      t('org.title.UPDATE_DATE', 'Thời gian thay đổi'),
    ];
    const body = saved.map((r, i) => [
      i + 1, r.deptName ?? '', r.codeName ?? r.origCodeNo ?? '', r.origDefault ? 'Y' : 'N', this.updatedBy(r), r.updateDate ?? '',
    ]);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, XLSX.utils.aoa_to_sheet([header, ...body]), 'Sheet1');
    XLSX.writeFile(wb, 'org_business.xlsx');
  }

  private confirm(title: string, onOk: () => void): void {
    this.modal.confirm({
      nzTitle: title,
      nzOkText: this.i18n.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: onOk,
    });
  }
}
