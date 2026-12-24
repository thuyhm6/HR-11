import { CommonModule } from '@angular/common';
import { AfterViewInit, Component, ElementRef, NgZone, OnDestroy, ViewChild, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzInputModule } from 'ng-zorro-antd/input';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { AuthDeptNode, CodeItem } from '../manage-count-info/manage-count-info.model';
import { ManageCountInfoService } from '../manage-count-info/manage-count-info.service';
import { MonthCountInfoDto, MonthCountInfoEmpDto, MonthCountType } from './month-count-info-list.model';
import { MonthCountInfoListService } from './month-count-info-list.service';
import { empIdCell } from '../shared/excel-export.util';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
declare var ApexCharts: any;

const I18N_KEYS = [
  'common.year', 'common.month', 'common.total', 'common.close', 'common.selectAll', 'common.noData',
  'common.stt', 'common.empId', 'common.empName', 'common.deptName', 'common.empGroup', 'common.empType',
  'common.status', 'common.dateJoined', 'common.totalRows', 'his.dateLeft',
  'common.month.01', 'common.month.02', 'common.month.03', 'common.month.04', 'common.month.05', 'common.month.06',
  'common.month.07', 'common.month.08', 'common.month.09', 'common.month.10', 'common.month.11', 'common.month.12',
  'essDept.dept', 'vdp.search.dept.placeholder', 'essDept.search', 'essDept.clearFilter', 'essDept.exportExcel',
  'mci.col.postGrade', 'mci.col.gender', 'mci.msg.loadFailed', 'mci.msg.chartNoData', 'mep.msg.loadDeptFailed',
  'mcil.stats.startOfYear', 'mcil.stats.totalJoin', 'mcil.stats.totalLeave', 'mcil.stats.current',
  'mcil.stats.turnoverRate', 'mcil.chart.title', 'mcil.table.title', 'mcil.hint.clickDetail',
  'mcil.col.join', 'mcil.col.leave', 'mcil.col.net', 'mcil.col.start', 'mcil.col.end', 'mcil.col.turnover',
  'mcil.type.join', 'mcil.type.leave', 'mcil.type.end', 'mcil.detail.title', 'mcil.detail.wholeYear',
  'mcil.chart.headcount', 'mcil.unit.emp',
];

/** Dòng bảng tổng hợp = dữ liệu API + các chỉ số tính thêm ở client. */
interface MonthRow extends MonthCountInfoDto {
  net: number;
  /** % nghỉ việc = nghỉ việc / bình quân (đầu kỳ, cuối kỳ); null nếu không tính được */
  turnover: number | null;
}

/**
 * Trang /ess/viewDept/monthCountInfoList: thống kê nhân viên vào làm / nghỉ việc theo từng tháng của năm,
 * dữ liệu giới hạn theo phòng ban người đăng nhập phụ trách (cùng phạm vi với ManageCountInfoComponent).
 * Bấm số liệu trong bảng hoặc cột/điểm trên biểu đồ để mở danh sách nhân viên tương ứng.
 * Biểu đồ dùng ApexCharts (nạp global ở index.html, giống ManageCountInfoComponent).
 */
@Component({
  selector: 'app-month-count-info-list',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzSelectModule,
    NzButtonModule,
    NzTreeSelectModule,
    NzAlertModule,
    NzModalModule,
    NzInputModule,
    TranslatePipe,
  ],
  templateUrl: './month-count-info-list.component.html',
  styleUrl: './month-count-info-list.component.css',
})
export class MonthCountInfoListComponent implements AfterViewInit, OnDestroy {
  @ViewChild('mcilChartEl') chartEl!: ElementRef<HTMLDivElement>;

  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly yearOptions: number[] = (() => {
    const cur = new Date().getFullYear();
    return Array.from({ length: 11 }, (_, i) => cur - i);
  })();

  // ===== Bộ lọc =====
  year = new Date().getFullYear();
  deptNos: string[] = [];
  postFamily: string | null = null;
  empTypeCode: string | null = null;

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly postFamilyOptions = signal<CodeItem[]>([]);
  readonly empTypeOptions = signal<CodeItem[]>([]);
  readonly deptTreeErrorMessage = signal<string | null>(null);
  private deptChildrenMap = new Map<string, string[]>();

  // ===== Dữ liệu tổng hợp =====
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  /** Năm của dữ liệu đang hiển thị (bộ lọc có thể đã đổi nhưng chưa bấm Tra cứu). */
  readonly loadedYear = signal(this.year);
  readonly rows = signal<MonthRow[]>([]);

  readonly totalJoin = computed(() => this.rows().reduce((s, r) => s + (r.joinCount || 0), 0));
  readonly totalLeave = computed(() => this.rows().reduce((s, r) => s + (r.leaveCount || 0), 0));
  readonly startOfYear = computed(() => this.rows()[0]?.startCount ?? null);
  /** Số NV cuối kỳ: tháng cuối cùng đã có số liệu (năm hiện tại = tháng hiện tại). */
  readonly latestEnd = computed(() => {
    const done = this.rows().filter((r) => r.endCount !== null);
    return done.length ? done[done.length - 1] : null;
  });
  readonly yearTurnover = computed(() => {
    const start = this.startOfYear();
    const end = this.latestEnd()?.endCount ?? null;
    return this.calcTurnover(this.totalLeave(), start, end);
  });

  // ===== Danh sách chi tiết (modal) =====
  readonly detailVisible = signal(false);
  readonly detailLoading = signal(false);
  readonly detailRows = signal<MonthCountInfoEmpDto[]>([]);
  readonly detailType = signal<MonthCountType>('JOIN');
  /** null = cả năm */
  readonly detailMonth = signal<number | null>(null);
  readonly detailTitle = computed(() => {
    const period = this.detailMonth() === null
      ? `${this.i18n.t('mcil.detail.wholeYear', 'Cả năm')} ${this.loadedYear()}`
      : `${this.monthLabel(this.detailMonth()!)}/${this.loadedYear()}`;
    return `${this.i18n.t('mcil.detail.title', 'Danh sách nhân viên')} - ${this.typeLabel(this.detailType())} - ${period}`;
  });

  private chart: any = null;

  constructor(
    private readonly api: MonthCountInfoListService,
    private readonly commonApi: ManageCountInfoService,
    private readonly i18n: I18nService,
    private readonly zone: NgZone,
  ) {}

  async ngAfterViewInit(): Promise<void> {
    this.loadDeptTree();
    this.loadCodeOptions();
    // Chờ tải key i18n trước để nhãn biểu đồ (vẽ bằng JS, không qua pipe) hiển thị đúng ngôn ngữ.
    await this.i18n.loadKeys(I18N_KEYS).catch(() => undefined);
    this.search();
  }

  ngOnDestroy(): void {
    this.destroyChart();
  }

  // ===================== Tra cứu =====================

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    const year = this.year;
    this.api.getSummary(this.buildParams()).subscribe({
      next: (list) => {
        this.loadedYear.set(year);
        this.rows.set((list ?? []).map((r) => this.toRow(r)));
        this.loading.set(false);
        this.renderChart();
      },
      error: (err) => {
        this.errorMessage.set(err?.error?.error || this.i18n.t('mci.msg.loadFailed', 'Tải dữ liệu thất bại'));
        this.rows.set([]);
        this.loading.set(false);
        this.renderChart();
      },
    });
  }

  clearSearch(): void {
    this.year = new Date().getFullYear();
    this.deptNos = [];
    this.postFamily = null;
    this.empTypeCode = null;
    this.search();
  }

  private buildParams() {
    return {
      year: this.year,
      deptNos: this.expandDeptSelection(this.deptNos).join(','),
      postFamily: this.postFamily ?? '',
      empTypeCode: this.empTypeCode ?? '',
    };
  }

  private toRow(r: MonthCountInfoDto): MonthRow {
    const join = r.joinCount || 0;
    const leave = r.leaveCount || 0;
    return {
      ...r,
      joinCount: join,
      leaveCount: leave,
      net: join - leave,
      turnover: this.calcTurnover(leave, r.startCount, r.endCount),
    };
  }

  /** Tỷ lệ nghỉ việc (%) = số nghỉ việc / bình quân (đầu kỳ + cuối kỳ) / 2 × 100. */
  private calcTurnover(leave: number, start: number | null, end: number | null): number | null {
    if (start === null || end === null) return null;
    const avg = (start + end) / 2;
    return avg > 0 ? Math.round((leave / avg) * 10000) / 100 : null;
  }

  // ===================== Chi tiết =====================

  /** month = null: cả năm. END chỉ cho phép theo tháng đã có số liệu. */
  openDetail(type: MonthCountType, month: number | null): void {
    if (type === 'END' && month !== null) {
      const row = this.rows().find((r) => r.month === month);
      if (!row || row.endCount === null) return;
    }
    this.detailType.set(type);
    this.detailMonth.set(month);
    this.detailRows.set([]);
    this.detailVisible.set(true);
    this.detailLoading.set(true);

    // Dùng lại bộ lọc của dữ liệu đang hiển thị (năm đã tra cứu).
    const params = { ...this.buildParams(), year: this.loadedYear(), month, type };
    this.api.getEmpList(params).subscribe({
      next: (list) => {
        this.detailRows.set(list ?? []);
        this.detailLoading.set(false);
      },
      error: (err) => {
        this.detailLoading.set(false);
        this.detailVisible.set(false);
        this.errorMessage.set(err?.error?.error || this.i18n.t('mci.msg.loadFailed', 'Tải dữ liệu thất bại'));
      },
    });
  }

  closeDetail(): void {
    this.detailVisible.set(false);
  }

  typeLabel(type: MonthCountType): string {
    switch (type) {
      case 'JOIN': return this.i18n.t('mcil.type.join', 'Vào làm');
      case 'LEAVE': return this.i18n.t('mcil.type.leave', 'Nghỉ việc');
      default: return this.i18n.t('mcil.type.end', 'Đang làm việc cuối kỳ');
    }
  }

  monthLabel(month: number): string {
    const mm = String(month).padStart(2, '0');
    return this.i18n.t(`common.month.${mm}`, `Tháng ${mm}`);
  }

  // ===================== Xuất Excel =====================

  exportSummaryExcel(): void {
    const headers = [
      this.i18n.t('common.month', 'Tháng'),
      this.i18n.t('mcil.col.start', 'NV đầu tháng'),
      this.i18n.t('mcil.col.join', 'Vào làm'),
      this.i18n.t('mcil.col.leave', 'Nghỉ việc'),
      this.i18n.t('mcil.col.net', 'Chênh lệch'),
      this.i18n.t('mcil.col.end', 'NV cuối tháng'),
      this.i18n.t('mcil.col.turnover', 'Tỷ lệ nghỉ việc (%)'),
    ];
    const data = this.rows().map((r) => [
      this.monthLabel(r.month), r.startCount ?? '', r.joinCount, r.leaveCount, r.net, r.endCount ?? '', r.turnover ?? '',
    ]);
    data.push([
      this.i18n.t('common.total', 'Tổng'), this.startOfYear() ?? '', this.totalJoin(), this.totalLeave(),
      this.totalJoin() - this.totalLeave(), this.latestEnd()?.endCount ?? '', this.yearTurnover() ?? '',
    ]);
    this.writeExcel([headers, ...data], `month_count_info_${this.loadedYear()}.xlsx`);
  }

  exportDetailExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('common.empId', 'Mã NV'),
      this.i18n.t('common.empName', 'Họ tên'),
      this.i18n.t('common.deptName', 'Phòng ban'),
      this.i18n.t('common.empGroup', 'Nhóm NV'),
      this.i18n.t('mci.col.postGrade', 'Chức danh'),
      this.i18n.t('common.empType', 'Loại NV'),
      this.i18n.t('mci.col.gender', 'Giới tính'),
      this.i18n.t('common.dateJoined', 'Ngày vào làm'),
      this.i18n.t('his.dateLeft', 'Ngày nghỉ việc'),
      this.i18n.t('common.status', 'Trạng thái'),
    ];
    const data = this.detailRows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.postFamilyName, r.postGradeName,
      r.empTypeName, r.sexName, r.dateStarted, r.dateLeft, r.empOfficeName,
    ]);
    const m = this.detailMonth();
    const suffix = m === null ? 'all' : String(m).padStart(2, '0');
    this.writeExcel([headers, ...data],
      `month_count_emp_${this.detailType().toLowerCase()}_${this.loadedYear()}_${suffix}.xlsx`);
  }

  private writeExcel(aoa: unknown[][], fileName: string): void {
    const ws = XLSX.utils.aoa_to_sheet(aoa);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, 'Data');
    XLSX.writeFile(wb, fileName);
  }

  // ===================== Biểu đồ =====================

  private destroyChart(): void {
    this.chart?.destroy?.();
    this.chart = null;
  }

  /** Cột: vào làm / nghỉ việc; đường: số NV cuối tháng (trục phải). Bấm cột/điểm → mở danh sách. */
  private renderChart(): void {
    this.destroyChart();
    const el = this.chartEl?.nativeElement;
    if (!el) return;
    el.innerHTML = '';
    const rows = this.rows();
    if (!rows.length) {
      el.innerHTML = `<p class="text-center text-muted small py-3">${this.i18n.t('mci.msg.chartNoData', 'Không có dữ liệu thống kê')}</p>`;
      return;
    }
    const unit = this.i18n.t('mcil.unit.emp', 'NV');
    const joinName = this.i18n.t('mcil.col.join', 'Vào làm');
    const leaveName = this.i18n.t('mcil.col.leave', 'Nghỉ việc');
    const endName = this.i18n.t('mcil.chart.headcount', 'Số NV cuối tháng');
    const seriesTypes: MonthCountType[] = ['JOIN', 'LEAVE', 'END'];

    const options = {
      chart: {
        type: 'line',
        height: 360,
        toolbar: { show: false },
        events: {
          dataPointSelection: (_e: unknown, _ctx: unknown, cfg: { seriesIndex: number; dataPointIndex: number }) => {
            const type = seriesTypes[cfg.seriesIndex];
            const month = rows[cfg.dataPointIndex]?.month;
            if (type && month) this.zone.run(() => this.openDetail(type, month));
          },
        },
      },
      series: [
        { name: joinName, type: 'column', data: rows.map((r) => r.joinCount) },
        { name: leaveName, type: 'column', data: rows.map((r) => r.leaveCount) },
        { name: endName, type: 'line', data: rows.map((r) => r.endCount) },
      ],
      colors: ['#52c41a', '#f5222d', '#1a3fa0'],
      stroke: { width: [0, 0, 3], curve: 'smooth' },
      markers: { size: [0, 0, 5] },
      plotOptions: { bar: { columnWidth: '55%', borderRadius: 3 } },
      dataLabels: { enabled: true, enabledOnSeries: [0, 1], style: { fontSize: '11px' } },
      xaxis: { categories: rows.map((r) => this.monthLabel(r.month)) },
      yaxis: [
        { seriesName: joinName, title: { text: `${joinName} / ${leaveName}` }, min: 0, forceNiceScale: true,
          labels: { formatter: (v: number) => (v == null ? '' : Math.round(v).toString()) } },
        { seriesName: joinName, show: false },
        { seriesName: endName, opposite: true, title: { text: endName }, forceNiceScale: true,
          labels: { formatter: (v: number) => (v == null ? '' : Math.round(v).toString()) } },
      ],
      tooltip: { shared: true, intersect: false, y: { formatter: (v: number | null) => (v == null ? '-' : `${v} ${unit}`) } },
      legend: { position: 'top' },
    };
    this.chart = new ApexCharts(el, options);
    this.chart.render();
  }

  // ===================== Danh mục / cây phòng ban =====================

  private loadCodeOptions(): void {
    this.commonApi.getCodeList('14015812').subscribe((list) => this.postFamilyOptions.set(list ?? []));
    this.commonApi.getCodeList('13864').subscribe((list) => this.empTypeOptions.set(list ?? []));
  }

  private loadDeptTree(): void {
    this.commonApi.getAuthorizedDepartments().subscribe({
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
    const markLeaf = (nodes: NzTreeNodeOptions[]) =>
      nodes.forEach((n) => {
        n.isLeaf = !n.children || n.children.length === 0;
        if (n.children?.length) markLeaf(n.children);
      });
    markLeaf(roots);
    return roots;
  }

  /** nz-tree-select chỉ trả key node được tick trực tiếp - mở rộng thêm toàn bộ phòng ban con. */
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
