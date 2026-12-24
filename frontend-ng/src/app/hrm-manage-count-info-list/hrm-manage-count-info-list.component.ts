import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { AuthDeptNode, CodeItem, HmclColumnDef, HmclEmployeeRow, HmclSearchParams } from './hrm-manage-count-info-list.model';
import { HrmManageCountInfoListService } from './hrm-manage-count-info-list.service';
import { HMCL_EXTRA_COLUMNS, HMCL_EXTRA_GROUPS, HMCL_FIXED_COLUMNS } from './hrm-manage-count-info-list.config';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { exportCell } from '../shared/excel-export.util';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Key i18n dùng trong trang - tải trước 1 lần ở ngOnInit. */
const I18N_KEYS = [
  'common.keyword', 'vdp.search.empKeyword.placeholder', 'common.deptName', 'vdp.search.dept.placeholder',
  'common.status', 'common.empType', 'common.selectAll', 'common.search', 'common.clearFilter',
  'common.exportExcel', 'common.stt', 'common.totalRows', 'common.noData', 'common.loadFail',
  'common.cancel', 'common.confirm', 'mep.msg.loadDeptFailed',
  'hmcl.filter.dateStarted', 'hmcl.filter.dateLeft', 'hmcl.btn.chooseColumns', 'hmcl.modal.title',
  'hmcl.modal.selectAll', 'hmcl.modal.clearAll', 'hmcl.modal.selected', 'hmcl.msg.exportEmpty',
  ...HMCL_FIXED_COLUMNS.map((c) => c.labelKey),
  ...HMCL_EXTRA_GROUPS.map((g) => g.labelKey),
  ...HMCL_EXTRA_COLUMNS.map((c) => c.labelKey),
];

/** Mã trạng thái "Đang làm việc" (EMP_OFFICE) - giá trị lọc mặc định. */
const DEFAULT_EMP_OFFICE = '15119';
/** Lưu lựa chọn cột thêm của người dùng giữa các lần mở trang. */
const STORAGE_EXTRA_COLUMNS = 'hmcl.extraColumns';
const STT_WIDTH = 60;

/**
 * Trang HR "Quản lý thống kê nhân sự" (menu /hrm/approve/ManageCountInfoList).
 * Danh sách nhân viên toàn công ty, phân trang server-side; cho phép chọn thêm cột hiển thị (lưu localStorage)
 * và xuất Excel (.xlsx, SheetJS) theo đúng điều kiện lọc + các cột đang hiển thị.
 */
@Component({
  selector: 'app-hrm-manage-count-info-list',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzSelectModule,
    NzButtonModule,
    NzDatePickerModule,
    NzTreeSelectModule,
    NzModalModule,
    NzCheckboxModule,
    NzBadgeModule,
    TranslatePipe,
  ],
  templateUrl: './hrm-manage-count-info-list.component.html',
  styleUrl: './hrm-manage-count-info-list.component.css',
})
export class HrmManageCountInfoListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly fixedColumns = HMCL_FIXED_COLUMNS;
  readonly extraGroups = HMCL_EXTRA_GROUPS;

  readonly rows = signal<HmclEmployeeRow[]>([]);
  readonly loading = signal(false);
  readonly exporting = signal(false);
  readonly recordsTotal = signal(0);
  readonly deptTreeError = signal<string | null>(null);

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly empTypeOptions = signal<CodeItem[]>([]);
  readonly empOfficeOptions = signal<CodeItem[]>([]);

  /** Key cột chọn thêm đang áp dụng. */
  readonly extraColumns = signal<string[]>(this.loadSavedExtraColumns());
  /** Bản nháp trong modal chọn cột (chỉ áp dụng khi bấm Xác nhận). */
  readonly draftExtraColumns = signal<Set<string>>(new Set());
  readonly columnModalVisible = signal(false);

  /** Cột đang hiển thị = cố định + chọn thêm (theo thứ tự cấu hình). */
  readonly visibleColumns = computed<HmclColumnDef[]>(() => {
    const selected = new Set(this.extraColumns());
    return [...HMCL_FIXED_COLUMNS, ...HMCL_EXTRA_COLUMNS.filter((c) => selected.has(c.field))];
  });
  readonly scrollX = computed(
    () => `${this.visibleColumns().reduce((sum, c) => sum + parseInt(c.width, 10), STT_WIDTH)}px`,
  );

  // Điều kiện lọc
  keyword = '';
  deptNos: string[] = [];
  empOffice: string | null = DEFAULT_EMP_OFFICE;
  empTypeCode: string | null = null;
  dateStartedRange: Date[] = [];
  dateLeftRange: Date[] = [];

  pageIndex = 1;
  pageSize = PAGE_SIZE_OPTIONS[0];

  /** id phòng ban -> id con trực tiếp, để mở rộng lựa chọn xuống phòng ban con. */
  private deptChildrenMap = new Map<string, string[]>();

  constructor(
    private readonly api: HrmManageCountInfoListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.loadDeptTree();
    this.loadCodeOptions();
    this.loadPage();
  }

  // ===================== Tìm kiếm / phân trang =====================

  search(): void {
    this.pageIndex = 1;
    this.loadPage();
  }

  clearSearch(): void {
    this.keyword = '';
    this.deptNos = [];
    this.empOffice = DEFAULT_EMP_OFFICE;
    this.empTypeCode = null;
    this.dateStartedRange = [];
    this.dateLeftRange = [];
    this.search();
  }

  onPageIndexChange(pageIndex: number): void {
    this.pageIndex = pageIndex;
    this.loadPage();
  }

  onPageSizeChange(pageSize: number): void {
    this.pageSize = pageSize;
    this.pageIndex = 1;
    this.loadPage();
  }

  private loadPage(): void {
    this.loading.set(true);
    const params: HmclSearchParams = {
      ...this.buildFilterParams(),
      draw: this.pageIndex,
      start: (this.pageIndex - 1) * this.pageSize,
      length: this.pageSize,
    };
    this.api.getList(params).subscribe({
      next: (res) => {
        if (res?.error) {
          this.message.error(res.error);
        }
        this.rows.set(res?.data ?? []);
        this.recordsTotal.set(res?.recordsTotal ?? 0);
        this.loading.set(false);
      },
      error: (err) => {
        this.message.error(err?.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.rows.set([]);
        this.recordsTotal.set(0);
        this.loading.set(false);
      },
    });
  }

  private buildFilterParams(): HmclSearchParams {
    return {
      keyword: this.keyword.trim(),
      deptNos: this.expandDeptSelection(this.deptNos).join(','),
      empOffice: this.empOffice ?? '',
      empTypeCode: this.empTypeCode ?? '',
      dateStartedFrom: this.formatDay(this.dateStartedRange?.[0]),
      dateStartedTo: this.formatDay(this.dateStartedRange?.[1]),
      dateLeftFrom: this.formatDay(this.dateLeftRange?.[0]),
      dateLeftTo: this.formatDay(this.dateLeftRange?.[1]),
      extraColumns: this.extraColumns().join(','),
    };
  }

  private formatDay(d: Date | null | undefined): string {
    return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : '';
  }

  rowNo(index: number): number {
    return (this.pageIndex - 1) * this.pageSize + index + 1;
  }

  // ===================== Chọn thêm cột hiển thị =====================

  openColumnModal(): void {
    this.draftExtraColumns.set(new Set(this.extraColumns()));
    this.columnModalVisible.set(true);
  }

  isDraftChecked(field: string): boolean {
    return this.draftExtraColumns().has(field);
  }

  toggleDraft(field: string, checked: boolean): void {
    const next = new Set(this.draftExtraColumns());
    if (checked) next.add(field);
    else next.delete(field);
    this.draftExtraColumns.set(next);
  }

  /** Trạng thái checkbox của cả nhóm: true = chọn hết, false = chưa chọn, null = chọn 1 phần. */
  groupState(fields: HmclColumnDef[]): boolean | null {
    const draft = this.draftExtraColumns();
    const count = fields.filter((c) => draft.has(c.field)).length;
    if (count === 0) return false;
    return count === fields.length ? true : null;
  }

  toggleGroup(fields: HmclColumnDef[], checked: boolean): void {
    const next = new Set(this.draftExtraColumns());
    fields.forEach((c) => (checked ? next.add(c.field) : next.delete(c.field)));
    this.draftExtraColumns.set(next);
  }

  selectAllDraft(checked: boolean): void {
    this.draftExtraColumns.set(checked ? new Set(HMCL_EXTRA_COLUMNS.map((c) => c.field)) : new Set());
  }

  applyColumns(): void {
    const draft = this.draftExtraColumns();
    const selected = HMCL_EXTRA_COLUMNS.filter((c) => draft.has(c.field)).map((c) => c.field);
    this.extraColumns.set(selected);
    this.saveExtraColumns(selected);
    this.columnModalVisible.set(false);
    // Cột thêm được tính ở server → tải lại trang hiện tại
    this.loadPage();
  }

  private loadSavedExtraColumns(): string[] {
    try {
      const raw = localStorage.getItem(STORAGE_EXTRA_COLUMNS);
      const saved: unknown = raw ? JSON.parse(raw) : [];
      const valid = new Set(HMCL_EXTRA_COLUMNS.map((c) => c.field));
      return Array.isArray(saved) ? saved.filter((f): f is string => typeof f === 'string' && valid.has(f)) : [];
    } catch {
      return [];
    }
  }

  private saveExtraColumns(fields: string[]): void {
    try {
      localStorage.setItem(STORAGE_EXTRA_COLUMNS, JSON.stringify(fields));
    } catch {
      // localStorage không khả dụng - bỏ qua
    }
  }

  // ===================== Xuất Excel =====================

  /** Lấy toàn bộ dữ liệu theo điều kiện lọc (không chỉ trang hiện tại) và các cột đang hiển thị. */
  exportExcel(): void {
    this.exporting.set(true);
    const columns = this.visibleColumns();
    this.api.getExportList(this.buildFilterParams()).subscribe({
      next: (list) => {
        this.exporting.set(false);
        if (!list?.length) {
          this.message.warning(this.i18n.t('hmcl.msg.exportEmpty', 'Không có dữ liệu để xuất'));
          return;
        }
        const headers = [this.i18n.t('common.stt', 'STT'), ...columns.map((c) => this.i18n.t(c.labelKey, c.fallback))];
        const dataRows = list.map((r, i) => [i + 1, ...columns.map((c) => exportCell(c.field, r[c.field] ?? ''))]);
        const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
        worksheet['!cols'] = [{ wch: 6 }, ...columns.map((c) => ({ wch: Math.round(parseInt(c.width, 10) / 7) }))];
        const workbook = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(workbook, worksheet, 'DanhSach');
        XLSX.writeFile(workbook, `thong_ke_nhan_su_${formatDate(new Date(), 'yyyyMMdd_HHmm', 'en-US')}.xlsx`);
      },
      error: (err) => {
        this.exporting.set(false);
        this.message.error(err?.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ===================== Dữ liệu bộ lọc =====================

  private loadCodeOptions(): void {
    this.api.getCodeList('13864').subscribe((list) => this.empTypeOptions.set(list ?? []));
    this.api.getCodeList('15118').subscribe((list) => this.empOfficeOptions.set(list ?? []));
  }

  private loadDeptTree(): void {
    this.api.getAllDepartments().subscribe({
      next: (list) => this.deptNodes.set(this.buildDeptTree(list ?? [])),
      error: () => this.deptTreeError.set(this.i18n.t('mep.msg.loadDeptFailed', 'Lỗi khi tải danh sách phòng ban')),
    });
  }

  private buildDeptTree(list: AuthDeptNode[]): NzTreeNodeOptions[] {
    const map = new Map<string, NzTreeNodeOptions & { parent: string }>();
    list.forEach((d) => map.set(d.id, { title: d.text, key: d.id, parent: d.parent, children: [] }));

    this.deptChildrenMap = new Map<string, string[]>();
    const roots: NzTreeNodeOptions[] = [];
    map.forEach((node) => {
      if (node.parent && node.parent !== '0' && map.has(node.parent)) {
        map.get(node.parent)!.children!.push(node);
        const siblings = this.deptChildrenMap.get(node.parent) ?? [];
        siblings.push(node.key);
        this.deptChildrenMap.set(node.parent, siblings);
      } else {
        roots.push(node);
      }
    });

    const markLeaf = (nodes: NzTreeNodeOptions[]) =>
      nodes.forEach((n) => {
        n.isLeaf = !n.children?.length;
        if (n.children?.length) markLeaf(n.children);
      });
    markLeaf(roots);
    return roots;
  }

  /** nz-tree-select không tự cascade xuống phòng ban con - mở rộng thủ công (giống EmployeeSearchComponent). */
  private expandDeptSelection(selected: string[]): string[] {
    const result = new Set<string>();
    const stack = [...selected];
    while (stack.length) {
      const id = stack.pop()!;
      if (result.has(id)) continue;
      result.add(id);
      const children = this.deptChildrenMap.get(id);
      if (children) stack.push(...children);
    }
    return Array.from(result);
  }
}
