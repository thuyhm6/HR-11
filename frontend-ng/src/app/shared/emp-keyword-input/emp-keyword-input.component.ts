import { CommonModule } from '@angular/common';
import { Component, EventEmitter, Input, OnInit, Output, forwardRef, signal } from '@angular/core';
import { ControlValueAccessor, FormsModule, NG_VALUE_ACCESSOR } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzTreeNodeOptions } from 'ng-zorro-antd/core/tree';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { I18nService } from '../../i18n/i18n.service';
import { TranslatePipe } from '../../i18n/translate.pipe';
import { buildDeptTree } from '../dept-tree.util';
import { PAGE_SIZE_OPTIONS } from '../table.constants';
import { EmpPickerCodeItem, EmpPickerRow } from './emp-keyword-input.model';
import { EmpKeywordInputService } from './emp-keyword-input.service';

import { TableQuickFilterDirective } from '../../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'empSearch.title', 'empSearch.field.keyword', 'empSearch.placeholder.keyword', 'empSearch.field.dept',
  'empSearch.field.empOffice', 'empSearch.col.no', 'vdp.search.dept.placeholder', 'common.selectAll',
  'common.search', 'common.empId', 'common.empName', 'common.deptName', 'common.position', 'common.noData',
  'common.loadFail',
];

/**
 * Ô tìm kiếm "Mã nhân viên/Họ tên" dùng chung + nút kính lúp mở popup danh sách nhân viên.
 * - Dùng thay trực tiếp cho `<input nz-input [(ngModel)]="keyword" name="keyword">` (ControlValueAccessor).
 * - Bấm kính lúp: tìm theo từ khóa đang nhập; nếu tìm được đúng 1 nhân viên thì điền luôn mã NV vào ô,
 *   ngược lại mở popup (điều kiện: Mã nhân viên/Họ tên, Bộ phận, Trạng thái EMP_OFFICE) để chọn.
 * - Mặc định loại tài khoản admin; chỉ các trang Cài đặt hệ thống truyền [includeAdmin]="true".
 * - (picked) trả về nguyên dòng nhân viên cho trang nào cần personId...
 */
@Component({
  selector: 'app-emp-keyword-input',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzInputModule, NzButtonModule, NzModalModule, NzTableModule, NzSelectModule,
    NzTreeSelectModule, TranslatePipe,
  ],
  providers: [{ provide: NG_VALUE_ACCESSOR, useExisting: forwardRef(() => EmpKeywordInputComponent), multi: true }],
  templateUrl: './emp-keyword-input.component.html',
  styleUrl: './emp-keyword-input.component.css',
})
export class EmpKeywordInputComponent implements ControlValueAccessor, OnInit {
  /** id của ô input (giữ id cũ của từng trang). */
  @Input() inputId: string | null = null;
  @Input() placeholder: string | null = null;
  /** true = cho tìm cả tài khoản admin (chỉ module Cài đặt hệ thống). */
  @Input() includeAdmin = false;
  /** Kích thước ô input (nz-input nzSize). */
  @Input() size: 'large' | 'small' | 'default' = 'default';
  /** Nhân viên được chọn từ popup (hoặc tự áp dụng khi chỉ có 1 kết quả). */
  @Output() picked = new EventEmitter<EmpPickerRow>();

  value = '';
  disabled = false;

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly visible = signal(false);
  readonly loading = signal(false);
  readonly rows = signal<EmpPickerRow[]>([]);
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly empOfficeOptions = signal<EmpPickerCodeItem[]>([]);

  pickerKeyword = '';
  pickerDeptNo: string | null = null;
  pickerEmpOffice: string | null = null;

  private onChange: (v: string) => void = () => {};
  private onTouched: () => void = () => {};
  private lookupsLoaded = false;

  constructor(
    private readonly api: EmpKeywordInputService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  // ==================== ControlValueAccessor ====================

  writeValue(v: string | null): void {
    this.value = v ?? '';
  }

  registerOnChange(fn: (v: string) => void): void {
    this.onChange = fn;
  }

  registerOnTouched(fn: () => void): void {
    this.onTouched = fn;
  }

  setDisabledState(isDisabled: boolean): void {
    this.disabled = isDisabled;
  }

  onInput(v: string): void {
    this.value = v;
    this.onChange(v);
  }

  onBlur(): void {
    this.onTouched();
  }

  // ==================== Popup ====================

  /** Bấm kính lúp: tìm theo từ khóa đang nhập; 1 kết quả thì áp dụng luôn, ngược lại mở popup. */
  openPicker(): void {
    if (this.disabled || this.loading()) return;
    this.pickerKeyword = (this.value ?? '').trim();
    this.pickerDeptNo = null;
    this.pickerEmpOffice = null;
    this.loadLookups();
    this.runSearch(true);
  }

  /** Bấm Tìm kiếm trong popup. */
  pickerSearch(): void {
    this.runSearch(false);
  }

  select(row: EmpPickerRow): void {
    this.value = row.empId;
    this.onChange(row.empId);
    this.onTouched();
    this.visible.set(false);
    this.picked.emit(row);
  }

  close(): void {
    this.visible.set(false);
  }

  private runSearch(fromButton: boolean): void {
    this.loading.set(true);
    this.api
      .search({
        keyword: this.pickerKeyword.trim(),
        deptNo: this.pickerDeptNo,
        empOffice: this.pickerEmpOffice,
        includeAdmin: this.includeAdmin,
      })
      .subscribe({
        next: (list) => {
          const rows = list ?? [];
          this.loading.set(false);
          if (rows.length === 1) {
            this.select(rows[0]);
            return;
          }
          this.rows.set(rows);
          if (fromButton) this.visible.set(true);
        },
        error: () => {
          this.loading.set(false);
          this.rows.set([]);
          if (fromButton) this.visible.set(true);
          this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        },
      });
  }

  private loadLookups(): void {
    if (this.lookupsLoaded) return;
    this.lookupsLoaded = true;
    this.api.getDepartments().subscribe((list) => this.deptNodes.set(buildDeptTree(list ?? [])));
    this.api.getEmpOffices().subscribe((list) => this.empOfficeOptions.set(list ?? []));
  }
}
