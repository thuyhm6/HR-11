import { CommonModule } from '@angular/common';
import { Component, computed, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { cellText, readExcelRows, takeFile, writeExcel } from '../edu-common/edu-excel.util';
import {
  OverTimeLimitCodeItem,
  OverTimeLimitDeptNode,
  OverTimeLimitRow,
  OverTimeLimitSaveItem,
} from './over-time-limit.model';
import { OverTimeLimitService } from './over-time-limit.service';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Mã cha nhóm nhân viên (POST_FAMILY) - đúng parentNo="14015812" bản gốc. */
const POST_FAMILY_PARENT_CODE = '14015812';

const I18N_KEYS = [
  'essDept.keyword', 'vdp.search.empKeyword.placeholder', 'essDept.dept', 'vdp.search.dept.placeholder',
  'mep.msg.loadDeptFailed', 'essDept.empGroup', 'essDept.search',
  'common.all', 'common.yes', 'common.no', 'common.save', 'common.confirm',
  'common.downloadTemplate', 'common.importExcel', 'common.exportExcel',
  'common.stt', 'common.empId', 'common.empName', 'common.deptName', 'common.updater',
  'common.totalRows', 'common.noData', 'common.saveSuccess', 'common.saveFail', 'common.loadFail',
  'ar.overTimeLimit.otLimit40', 'ar.overTimeLimit.otLimit300', 'ar.overTimeLimit.otMonthGte',
  'ar.overTimeLimit.otAccumulated', 'ar.overTimeLimit.thisYear', 'ar.overTimeLimit.thisMonth',
  'ar.overTimeLimit.weekday', 'ar.overTimeLimit.weekend', 'ar.overTimeLimit.holiday',
  'ar.overTimeLimit.updateDate', 'ar.overTimeLimit.bulkTitle', 'ar.overTimeLimit.applyAll',
  'ar.overTimeLimit.quickSearch', 'ar.overTimeLimit.lockHint',
  'ar.overTimeLimit.msg.selectRow', 'ar.overTimeLimit.msg.confirmSave', 'ar.overTimeLimit.msg.importEmpty',
  'ar.overTimeLimit.msg.importSuccess', 'ar.overTimeLimit.msg.importFailed', 'ar.overTimeLimit.msg.readFileFail',
  'ar.overTimeLimit.msg.errEmptyEmp', 'ar.overTimeLimit.msg.errInvalidFlag', 'ar.overTimeLimit.msg.errNotFound',
];

/**
 * Giới hạn tăng ca (menu cũ /ar/attendanceMintenance/viewOverTimeLimit - bản JSP Hanwha_HTSV).
 * - Tra cứu nhân viên văn phòng 15119 (trừ loại 10418) kèm trạng thái khóa tăng ca 40h / 300h và tăng ca lũy kế.
 * - Sửa trực tiếp cờ khóa trên bảng (đổi giá trị tự tick dòng), "Áp dụng tất cả" cho các dòng đã tick, Lưu.
 * - Tải file mẫu / Import Excel (cập nhật theo mã nhân viên) / Xuất Excel - đều xử lý file ở client (SheetJS).
 */
@Component({
  selector: 'app-over-time-limit',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzInputNumberModule,
    NzSelectModule,
    NzButtonModule,
    NzCheckboxModule,
    NzTreeSelectModule,
    NzAlertModule,
    NzModalModule,
    TranslatePipe,
  ],
  templateUrl: './over-time-limit.component.html',
  styleUrl: './over-time-limit.component.css',
})
export class OverTimeLimitComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  // ---- Điều kiện tìm kiếm ----
  keyword = '';
  deptNos: string[] = [];
  searchOtLimit = '';
  searchOtLimit100 = '';
  postFamily = '';
  otTotalMonth: number | null = 0;

  // ---- Áp dụng hàng loạt ----
  fillOtLimit = '';
  fillOtLimit100 = '';

  readonly quickSearch = signal('');
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly deptTreeErrorMessage = signal<string | null>(null);
  readonly postFamilyOptions = signal<OverTimeLimitCodeItem[]>([]);

  readonly rows = signal<OverTimeLimitRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly importing = signal(false);
  readonly errorMessage = signal<string | null>(null);
  /** personId của các dòng đang được tick. */
  readonly checkedIds = signal<Set<string>>(new Set());

  /** Lọc nhanh trên dữ liệu đã tải (tương ứng ô Search của DataTables bản gốc). */
  readonly filteredRows = computed(() => {
    const kw = this.quickSearch().trim().toLowerCase();
    if (!kw) return this.rows();
    return this.rows().filter((r) =>
      [r.empId, r.localName, r.deptName].some((v) => (v ?? '').toLowerCase().includes(kw)),
    );
  });

  readonly allChecked = computed(() => {
    const list = this.filteredRows();
    const ids = this.checkedIds();
    return list.length > 0 && list.every((r) => ids.has(r.personId));
  });

  readonly indeterminate = computed(() => {
    const list = this.filteredRows();
    const ids = this.checkedIds();
    const n = list.filter((r) => ids.has(r.personId)).length;
    return n > 0 && n < list.length;
  });

  private deptChildrenMap = new Map<string, string[]>();

  constructor(
    private readonly api: OverTimeLimitService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.loadDeptTree();
    this.api.getCodeList(POST_FAMILY_PARENT_CODE).subscribe({
      next: (list) => this.postFamilyOptions.set(list ?? []),
      error: () => this.postFamilyOptions.set([]),
    });
    // Bản gốc mở trang là hiển thị danh sách ngay.
    this.search();
  }

  // ================= Tra cứu =================

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .getList({
        keyword: this.keyword.trim(),
        deptNos: this.expandDeptSelection(this.deptNos).join(','),
        otLimit: this.searchOtLimit,
        otLimit100: this.searchOtLimit100,
        postFamily: this.postFamily ?? '',
        otTotalMonth: this.otTotalMonth,
      })
      .subscribe({
        next: (list) => {
          this.rows.set(list ?? []);
          this.checkedIds.set(new Set());
          this.loading.set(false);
        },
        error: (err) => {
          this.errorMessage.set(err?.error?.error ?? this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.checkedIds.set(new Set());
          this.loading.set(false);
        },
      });
  }

  // ================= Tick dòng =================

  isChecked(row: OverTimeLimitRow): boolean {
    return this.checkedIds().has(row.personId);
  }

  onItemChecked(row: OverTimeLimitRow, checked: boolean): void {
    const next = new Set(this.checkedIds());
    if (checked) next.add(row.personId);
    else next.delete(row.personId);
    this.checkedIds.set(next);
  }

  onAllChecked(checked: boolean): void {
    const next = new Set(this.checkedIds());
    this.filteredRows().forEach((r) => (checked ? next.add(r.personId) : next.delete(r.personId)));
    this.checkedIds.set(next);
  }

  /** Đổi cờ khóa trên dòng -> tự tick dòng đó (giống onchange bản gốc). */
  onLimitChange(row: OverTimeLimitRow, field: 'otLimit' | 'otLimit100', value: string): void {
    row[field] = value;
    this.onItemChecked(row, true);
  }

  /** "Áp dụng tất cả" - gán giá trị ở khung áp dụng hàng loạt cho các dòng đã tick (fillItem_ar0701). */
  applyAll(): void {
    const ids = this.checkedIds();
    if (ids.size === 0) {
      this.message.warning(this.i18n.t('ar.overTimeLimit.msg.selectRow', 'Vui lòng chọn dòng cần sửa.'));
      return;
    }
    if (!this.fillOtLimit && !this.fillOtLimit100) return;
    this.rows.update((list) =>
      list.map((r) => {
        if (!ids.has(r.personId)) return r;
        return {
          ...r,
          otLimit: this.fillOtLimit || r.otLimit,
          otLimit100: this.fillOtLimit100 || r.otLimit100,
        };
      }),
    );
  }

  // ================= Lưu =================

  save(): void {
    const ids = this.checkedIds();
    const items: OverTimeLimitSaveItem[] = this.rows()
      .filter((r) => ids.has(r.personId))
      .map((r) => ({ personId: r.personId, otLimit: r.otLimit, otLimit100: r.otLimit100 }));
    if (items.length === 0) {
      this.message.warning(this.i18n.t('ar.overTimeLimit.msg.selectRow', 'Vui lòng chọn dòng cần sửa.'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('common.confirm', 'Xác nhận'),
      nzContent: this.i18n.t('ar.overTimeLimit.msg.confirmSave', 'Bạn có chắc muốn lưu các dòng đã chọn?'),
      nzOnOk: () => this.doSave(items),
    });
  }

  private doSave(items: OverTimeLimitSaveItem[]): void {
    this.saving.set(true);
    this.api.update(items).subscribe({
      next: (res) => {
        this.saving.set(false);
        this.message.success(res?.message || this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
        this.search();
      },
      error: (err) => {
        this.saving.set(false);
        this.message.error(err?.error?.error ?? this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  // ================= Excel =================

  private templateHeaders(): string[] {
    const hint = this.i18n.t('ar.overTimeLimit.lockHint', '(1: Khóa, 0: Mở khóa)');
    return [
      this.i18n.t('common.empId', 'Mã nhân viên'),
      this.i18n.t('common.empName', 'Họ tên'),
      `${this.i18n.t('ar.overTimeLimit.otLimit40', 'Khóa tăng ca 40 giờ')} ${hint}`,
      `${this.i18n.t('ar.overTimeLimit.otLimit300', 'Khóa tăng ca 300 giờ')} ${hint}`,
    ];
  }

  /** File mẫu import - tương ứng overTimeLimitImportDemo bản gốc (Over_Time_Limit). */
  downloadTemplate(): void {
    writeExcel('Over_Time_Limit.xlsx', this.templateHeaders(), [['43170001', 'Employee 1', 0, 0]]);
  }

  async onImportFile(event: Event): Promise<void> {
    const file = takeFile(event);
    if (!file) return;
    let excelRows: unknown[][];
    try {
      excelRows = await readExcelRows(file);
    } catch {
      this.message.error(this.i18n.t('ar.overTimeLimit.msg.readFileFail', 'Không đọc được file Excel.'));
      return;
    }
    // Cột A: mã NV, B: họ tên (bỏ qua), C: khóa 40h, D: khóa 300h. Dòng 1 là tiêu đề -> dữ liệu bắt đầu dòng 2.
    const items: OverTimeLimitSaveItem[] = excelRows
      .map((r, i) => ({
        rowNo: i + 2,
        empId: cellText(r[0]),
        otLimit: cellText(r[2]) || null,
        otLimit100: cellText(r[3]) || null,
      }))
      .filter((it) => it.empId || it.otLimit || it.otLimit100);
    if (items.length === 0) {
      this.message.warning(this.i18n.t('ar.overTimeLimit.msg.importEmpty', 'File Excel không có dữ liệu.'));
      return;
    }

    this.importing.set(true);
    this.api.importRows(items).subscribe({
      next: (res) => {
        this.importing.set(false);
        if (res?.success) {
          this.message.success(
            this.i18n.t('ar.overTimeLimit.msg.importSuccess', 'Import thành công {0} dòng.').replace('{0}', String(res.updated)),
          );
          this.search();
        } else {
          this.showImportErrors(res?.errors ?? []);
        }
      },
      error: (err) => {
        this.importing.set(false);
        this.message.error(err?.error?.error ?? this.i18n.t('ar.overTimeLimit.msg.importFailed', 'Import thất bại.'));
      },
    });
  }

  private showImportErrors(errors: string[]): void {
    const lines = errors.map((e) => {
      const [rowNo, code, empId] = e.split('|');
      switch (code) {
        case 'EMPTY_EMP':
          return this.i18n.t('ar.overTimeLimit.msg.errEmptyEmp', 'Dòng {0}: thiếu mã nhân viên.').replace('{0}', rowNo);
        case 'INVALID_FLAG':
          return this.i18n
            .t('ar.overTimeLimit.msg.errInvalidFlag', 'Dòng {0} ({1}): giá trị khóa chỉ được là 0 hoặc 1.')
            .replace('{0}', rowNo)
            .replace('{1}', empId ?? '');
        default:
          return this.i18n
            .t('ar.overTimeLimit.msg.errNotFound', 'Dòng {0}: không tìm thấy mã nhân viên {1}.')
            .replace('{0}', rowNo)
            .replace('{1}', empId ?? '');
      }
    });
    const container = document.createElement('div');
    container.className = 'votl-import-errors';
    lines.forEach((l) => {
      const div = document.createElement('div');
      div.textContent = l;
      container.appendChild(div);
    });
    this.modal.error({
      nzTitle: this.i18n.t('ar.overTimeLimit.msg.importFailed', 'Import thất bại.'),
      nzContent: container.innerHTML,
      nzWidth: 560,
    });
  }

  /** Xuất Excel danh sách đang hiển thị - header 2 hàng có ô gộp giống bảng trên màn hình. */
  exportExcel(): void {
    const t = (k: string, f: string) => this.i18n.t(k, f);
    const yesNo = (v: string | null) => (v === '1' ? t('common.yes', 'Có') : v === '0' ? t('common.no', 'Không') : '');
    const header1 = [
      t('common.stt', 'STT'), t('common.empId', 'Mã nhân viên'), t('common.empName', 'Họ tên'),
      t('common.deptName', 'Phòng ban'), t('ar.overTimeLimit.otLimit40', 'Khóa tăng ca 40 giờ'),
      t('ar.overTimeLimit.otLimit300', 'Khóa tăng ca 300 giờ'), t('ar.overTimeLimit.otAccumulated', 'Tăng ca lũy kế'),
      '', '', '', '', t('common.updater', 'Người sửa'), t('ar.overTimeLimit.updateDate', 'Ngày sửa'),
    ];
    const header2 = [
      '', '', '', '', '', '',
      t('ar.overTimeLimit.thisYear', 'Năm nay'), t('ar.overTimeLimit.thisMonth', 'Tháng này'),
      t('ar.overTimeLimit.weekday', 'Ngày thường'), t('ar.overTimeLimit.weekend', 'Cuối tuần'),
      t('ar.overTimeLimit.holiday', 'Ngày lễ'), '', '',
    ];
    const data = this.filteredRows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, yesNo(r.otLimit), yesNo(r.otLimit100),
      r.otTotal ?? 0, r.otTotalMonth ?? 0, r.weekdayOtTotal ?? 0, r.weekendOtTotal ?? 0, r.holidayOtTotal ?? 0,
      this.updaterText(r), r.updateOtLimitDate ?? '',
    ]);
    const ws = XLSX.utils.aoa_to_sheet([header1, header2, ...data]);
    ws['!merges'] = [
      ...[0, 1, 2, 3, 4, 5, 11, 12].map((c) => ({ s: { r: 0, c }, e: { r: 1, c } })),
      { s: { r: 0, c: 6 }, e: { r: 0, c: 10 } },
    ];
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, 'OverTimeLimit');
    XLSX.writeFile(wb, 'Over_Time_Limit_List.xlsx');
  }

  // ================= Hiển thị =================

  updaterText(r: OverTimeLimitRow): string {
    if (!r.updatedOtLimitById && !r.updatedOtLimitByName) return '';
    return `${r.updatedOtLimitById ?? ''} - ${r.updatedOtLimitByName ?? ''}`;
  }

  fmtQty(v: number | null): string {
    const n = Number(v ?? 0);
    if (isNaN(n) || n === 0) return '0';
    return n % 1 === 0 ? String(n) : n.toFixed(2).replace(/\.?0+$/, '');
  }

  // ================= Cây phòng ban (giống ot-month-limit-list) =================

  private loadDeptTree(): void {
    this.api.getAuthorizedDepartments().subscribe({
      next: (list) => this.deptNodes.set(this.buildDeptTree(list ?? [])),
      error: () =>
        this.deptTreeErrorMessage.set(this.i18n.t('mep.msg.loadDeptFailed', 'Lỗi khi tải danh sách phòng ban')),
    });
  }

  private buildDeptTree(list: OverTimeLimitDeptNode[]): NzTreeNodeOptions[] {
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
        n.isLeaf = !n.children || n.children.length === 0;
        if (n.children?.length) markLeaf(n.children);
      });
    markLeaf(roots);
    return roots;
  }

  /** nz-tree-select chỉ trả key node được tick trực tiếp - mở rộng xuống phòng ban con (giống CONNECT BY bản gốc). */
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
