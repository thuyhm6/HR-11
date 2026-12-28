import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzTagModule } from 'ng-zorro-antd/tag';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmpWorkingTimefoListService } from './emp-working-timefo-list.service';
import {
  AuthDeptNode,
  EmpWorkingTimefoDayDto,
  EmpWorkingTimefoDto,
  EmpWorkingTimefoSearchParams,
} from './emp-working-timefo-list.model';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell, EXPORT_MAX_ROWS } from '../shared/excel-export.util';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'common.search.empIdOrName', 'common.placeholder.enterEmpId', 'common.fromDate', 'common.toDate',
  'common.deptName', 'common.search', 'common.clearFilter', 'common.exportExcel', 'common.select',
  'common.stt', 'common.empId', 'common.empName', 'common.position', 'common.detail', 'common.close',
  'common.loadFail', 'common.exportFail', 'common.totalRows', 'common.noData', 'attSearch.workDate', 'attSearch.shiftType',
  'mep.msg.loadDeptFailed',
  'ewtl.minDays', 'ewtl.hint', 'ewtl.col.dayCount', 'ewtl.col.detailDayCount', 'ewtl.col.inTime',
  'ewtl.col.outTime', 'ewtl.col.swipeCount', 'ewtl.col.hasDetail', 'ewtl.detail.title', 'ewtl.msg.selectDate',
  'ewtl.days',
];

/** Giá trị mặc định ban đầu của ô "Số ngày OUT liên tiếp tối thiểu" - người dùng có thể nhập số khác (>= 1). */
const DEFAULT_MIN_DAYS = 13;

/**
 * Theo dõi tình trạng quẹt thẻ (URL menu cũ /ar/countAttendance/empWorkingTimefoList).
 * Liệt kê các chuỗi ngày nhân viên có dữ liệu quẹt thẻ OUT (AR_MAC_RECORDS_HTSV) liên tiếp từ N ngày trở lên (N do người dùng nhập)
 * và có dữ liệu chấm công chi tiết (AR_DETAIL_HTSV) trong chuỗi đó. Click 1 dòng để xem chi tiết từng ngày.
 * Bộ lọc phòng ban / phân trang server-side bám theo ViewArCardRecordComponent.
 */
@Component({
  selector: 'app-emp-working-timefo-list',
  standalone: true,
  imports: [TableQuickFilterDirective, EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzInputNumberModule,
    NzButtonModule,
    NzDatePickerModule,
    NzTreeSelectModule,
    NzModalModule,
    NzAlertModule,
    NzTagModule,
    TranslatePipe,
  ],
  templateUrl: './emp-working-timefo-list.component.html',
  styleUrl: './emp-working-timefo-list.component.css',
})
export class EmpWorkingTimefoListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  /** Số ngày tối thiểu đã dùng cho lần tra cứu gần nhất (dùng cho hint + màu tag, không đổi khi đang gõ). */
  readonly appliedMinDays = signal(DEFAULT_MIN_DAYS);

  readonly rows = signal<EmpWorkingTimefoDto[]>([]);
  readonly loading = signal(false);
  readonly exporting = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly recordsTotal = signal(0);
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  readonly detailVisible = signal(false);
  readonly detailLoading = signal(false);
  readonly detailRow = signal<EmpWorkingTimefoDto | null>(null);
  readonly detailDays = signal<EmpWorkingTimefoDayDto[]>([]);

  keyword = '';
  deptNos: string[] = [];
  fromDate: Date | null = null;
  toDate: Date | null = null;
  minDays: number | null = DEFAULT_MIN_DAYS;

  pageIndex = 1;
  pageSize = 25;

  /** Điều kiện của lần tải dữ liệu gần nhất - xuất Excel dùng lại để khớp với dữ liệu đang hiển thị. */
  private lastQuery: EmpWorkingTimefoSearchParams | null = null;

  private deptChildrenMap = new Map<string, string[]>();

  constructor(
    private readonly api: EmpWorkingTimefoListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.initDefaultDateRange();
    this.loadDeptTree();
  }

  /** Mặc định 2 tháng gần nhất - đủ rộng để bắt chuỗi dài vắt qua đầu tháng (muốn tìm chuỗi dài hơn thì nới khoảng ngày). */
  private initDefaultDateRange(): void {
    const today = new Date();
    const from = new Date(today);
    from.setMonth(from.getMonth() - 2);
    this.fromDate = from;
    this.toDate = today;
  }

  // ==================== Tìm kiếm + phân trang server-side ====================

  search(): void {
    if (!this.fromDate || !this.toDate) {
      this.message.warning(this.i18n.t('ewtl.msg.selectDate', 'Vui lòng chọn khoảng thời gian tra cứu'));
      return;
    }
    // Lấy đúng số ngày người dùng nhập (số nguyên >= 1); để trống thì dùng mặc định
    const days = Math.floor(Number(this.minDays));
    this.minDays = Number.isFinite(days) && days >= 1 ? days : DEFAULT_MIN_DAYS;
    this.appliedMinDays.set(this.minDays);
    this.pageIndex = 1;
    this.loadPage();
  }

  clearSearch(): void {
    this.keyword = '';
    this.deptNos = [];
    this.minDays = DEFAULT_MIN_DAYS;
    this.initDefaultDateRange();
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
    this.errorMessage.set(null);
    const query: EmpWorkingTimefoSearchParams = {
      keyword: this.keyword.trim(),
      deptNos: this.expandDeptSelection(this.deptNos).join(','),
      fromDate: this.formatYmd(this.fromDate),
      toDate: this.formatYmd(this.toDate),
      minDays: this.appliedMinDays(),
      draw: this.pageIndex,
      start: (this.pageIndex - 1) * this.pageSize,
      length: this.pageSize,
    };
    this.lastQuery = query;
    this.api
      .getPageList(query)
      .subscribe({
        next: (res) => {
          if (res.error) {
            this.errorMessage.set(res.error);
            this.rows.set([]);
            this.recordsTotal.set(0);
          } else {
            this.rows.set(res.data ?? []);
            this.recordsTotal.set(res.recordsTotal ?? 0);
          }
          this.loading.set(false);
        },
        error: () => {
          this.errorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.recordsTotal.set(0);
          this.loading.set(false);
        },
      });
  }

  // ==================== Chi tiết theo ngày ====================

  openDetail(row: EmpWorkingTimefoDto): void {
    this.detailRow.set(row);
    this.detailDays.set([]);
    this.detailVisible.set(true);
    this.detailLoading.set(true);
    this.api.getStreakDays(row.personId, row.streakFrom, row.streakTo).subscribe({
      next: (list) => {
        this.detailDays.set(list ?? []);
        this.detailLoading.set(false);
      },
      error: () => {
        this.detailLoading.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  closeDetail(): void {
    this.detailVisible.set(false);
  }

  // ==================== Xuất Excel (client-side, toàn bộ dữ liệu của tất cả các trang) ====================

  exportExcel(): void {
    if (!this.lastQuery || this.exporting()) return;
    this.exporting.set(true);
    this.api.getPageList({ ...this.lastQuery, start: 0, length: EXPORT_MAX_ROWS }).subscribe({
      next: (res) => {
        this.exporting.set(false);
        if (res.error) {
          this.message.error(res.error);
          return;
        }
        this.writeExcel(res.data ?? []);
      },
      error: () => {
        this.exporting.set(false);
        this.message.error(this.i18n.t('common.exportFail', 'Xuất Excel thất bại!'));
      },
    });
  }

  private writeExcel(rows: EmpWorkingTimefoDto[]): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    const headers = [
      t('common.stt', 'STT'), t('common.empId', 'Mã nhân viên'), t('common.empName', 'Họ tên'),
      t('common.deptName', 'Phòng ban'), t('common.position', 'Chức vụ'), t('common.fromDate', 'Từ ngày'),
      t('common.toDate', 'Đến ngày'), t('ewtl.col.dayCount', 'Số ngày OUT liên tiếp'),
      t('ewtl.col.detailDayCount', 'Số ngày có chấm công'),
    ];
    const dataRows = rows.map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.postGradeName,
      r.streakFrom, r.streakTo, r.dayCount, r.detailDayCount,
    ]);
    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'TheoDoiQuetThe');
    XLSX.writeFile(workbook, 'theo_doi_quet_the.xlsx');
  }

  // ==================== Cây phòng ban (giống ViewArCardRecordComponent) ====================

  private loadDeptTree(): void {
    this.api.getAuthorizedDepartments().subscribe({
      next: (list) => this.deptNodes.set(this.buildDeptTree(list ?? [])),
      error: () =>
        this.deptTreeErrorMessage.set(this.i18n.t('mep.msg.loadDeptFailed', 'Lỗi khi tải danh sách phòng ban')),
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

    const markLeaf = (nodes: NzTreeNodeOptions[]) => {
      nodes.forEach((n) => {
        n.isLeaf = !n.children || n.children.length === 0;
        if (n.children?.length) markLeaf(n.children);
      });
    };
    markLeaf(roots);
    return roots;
  }

  /** nz-tree-select không tự cascade xuống phòng ban con - backend lọc đúng từng mã nên phải tự mở rộng. */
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

  private formatYmd(d: Date | null): string {
    return d ? formatDate(d, 'yyyy-MM-dd', 'vi') : '';
  }
}
