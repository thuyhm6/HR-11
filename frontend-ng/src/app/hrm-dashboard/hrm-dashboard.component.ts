import { CommonModule } from '@angular/common';
import { AfterViewInit, Component, ElementRef, OnDestroy, ViewChild, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { firstValueFrom } from 'rxjs';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { AuthService } from '../auth/auth.service';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { NotificationService } from '../shell/notification.service';
import { TabService } from '../shell/tab.service';
import { EmpMonthlyStatsRow, HrmDashboardStat, HrmDashboardSummary } from './hrm-dashboard.model';
import { HrmDashboardService } from './hrm-dashboard.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
declare var ApexCharts: any;

const I18N_KEYS = [
  'hrm.welcome.title', 'hrm.dash.subtitle', 'common.refresh', 'common.loadFail', 'common.noData',
  'common.empId', 'common.deptName', 'common.total', 'common.status',
  'hrm.dash.kpi.totalActive', 'hrm.dash.kpi.newThisMonth', 'hrm.dash.kpi.leftThisMonth',
  'hrm.dash.kpi.turnoverYtd', 'hrm.dash.kpi.turnoverHint', 'hrm.dash.kpi.probation',
  'hrm.dash.kpi.avgTenure', 'hrm.dash.kpi.avgAge', 'hrm.dash.kpi.ytd', 'hrm.dash.unit.years',
  'hrm.dash.todo.title', 'hrm.dash.todo.leavePending', 'hrm.dash.todo.anomalyPending',
  'hrm.dash.todo.personalChangePending', 'hrm.dash.todo.contractExpiring', 'hrm.dash.todo.probationEnding',
  'hrm.dash.birthday', 'hrm.alert.noContract', 'dashboard.status.needAction', 'dashboard.status.stable',
  'dashboard.contract.expiring', 'hrm.quickLinks.noContract',
  'topbar.notification.leave', 'topbar.notification.anomaly', 'topbar.notification.personalChange',
  'hrm.chart.personnel.title', 'hrm.chart.export', 'hrm.chart.personnel.totalEmp',
  'hrm.chart.personnel.newJoiner', 'hrm.chart.personnel.leaver', 'hrm.dash.chart.headcount', 'hrm.dash.chart.movement',
  'hrm.dash.chart.byDept', 'hrm.dash.chart.byGender', 'hrm.dash.chart.byEmpType', 'hrm.dash.chart.byAge',
  'hrm.dash.chart.byTenure', 'hrm.dash.chart.byDegree', 'hrm.dash.chart.attTrend',
  'hrm.dash.series.leave', 'hrm.dash.series.ot', 'hrm.dash.series.abnormal', 'hrm.dash.series.employees',
  'hrm.dash.notUpdated', 'hrm.dash.other',
  'hrm.dash.age.LT25', 'hrm.dash.age.A25_29', 'hrm.dash.age.A30_34', 'hrm.dash.age.A35_39',
  'hrm.dash.age.A40_49', 'hrm.dash.age.GE50',
  'hrm.dash.tenure.LT1', 'hrm.dash.tenure.Y1_3', 'hrm.dash.tenure.Y3_5', 'hrm.dash.tenure.Y5_10', 'hrm.dash.tenure.GE10',
  'hrm.dash.list.title', 'hrm.dash.list.probation', 'hrm.dash.col.name', 'hrm.dash.col.endDate',
  'hrm.dash.col.contractType', 'hrm.dash.col.daysLeft', 'hrm.dash.col.probationEnd', 'hrm.dash.col.startDate',
  'hrm.dash.col.birthday', 'hrm.dash.col.age', 'hrm.dash.today', 'hrm.dash.passed',
];

/** Palette phân loại (dataviz reference palette - đã validate CVD), dùng theo thứ tự cố định, không xoay vòng. */
const SERIES = ['#257de0', '#f47230', '#00b894'];
/** Biểu đồ 1 series (độ lớn) dùng 1 màu duy nhất. */
const MAGNITUDE = '#257de0';
const AXIS_TEXT = '#6c757d';
const GRID = '#eef0f3';

/** Số phòng ban hiển thị tối đa - phần còn lại gộp vào "Khác". */
const MAX_DEPT_BARS = 12;
const AGE_ORDER = ['LT25', 'A25_29', 'A30_34', 'A35_39', 'A40_49', 'GE50', 'NA'];
const TENURE_ORDER = ['LT1', 'Y1_3', 'Y3_5', 'Y5_10', 'GE10'];

type ChartKey = 'headcount' | 'movement' | 'dept' | 'gender' | 'empType' | 'age' | 'tenure' | 'degree' | 'trend';

/**
 * Dashboard HR Management System (menu SYS_TYPE=0, mở ở tab trình duyệt riêng qua /sys/hrm).
 * Dành cho người phụ trách HR: KPI nhân sự, việc cần xử lý, biến động theo tháng, cơ cấu lao động,
 * xu hướng chấm công và danh sách theo dõi (hợp đồng sắp hết hạn, hết thử việc, sinh nhật).
 * Biểu đồ dùng ApexCharts đã nạp global ở index.html (giống DashboardComponent ESS).
 */
@Component({
  selector: 'app-hrm-dashboard',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzCardModule, NzTableModule, NzTagModule, NzSelectModule, NzButtonModule,
    NzTabsModule, NzSpinModule, TranslatePipe,
  ],
  templateUrl: './hrm-dashboard.component.html',
  styleUrl: './hrm-dashboard.component.css',
})
export class HrmDashboardComponent implements AfterViewInit, OnDestroy {
  @ViewChild('headcountEl') headcountEl?: ElementRef<HTMLDivElement>;
  @ViewChild('movementEl') movementEl?: ElementRef<HTMLDivElement>;
  @ViewChild('deptEl') deptEl?: ElementRef<HTMLDivElement>;
  @ViewChild('genderEl') genderEl?: ElementRef<HTMLDivElement>;
  @ViewChild('empTypeEl') empTypeEl?: ElementRef<HTMLDivElement>;
  @ViewChild('ageEl') ageEl?: ElementRef<HTMLDivElement>;
  @ViewChild('tenureEl') tenureEl?: ElementRef<HTMLDivElement>;
  @ViewChild('degreeEl') degreeEl?: ElementRef<HTMLDivElement>;
  @ViewChild('trendEl') trendEl?: ElementRef<HTMLDivElement>;

  readonly loading = signal(false);
  readonly summary = signal<HrmDashboardSummary | null>(null);
  readonly selectedYear = signal<number>(new Date().getFullYear());
  readonly years: number[];
  readonly today = new Date();

  readonly kpi = computed(() => this.summary()?.kpi ?? null);

  /** Tỷ lệ nghỉ việc từ đầu năm = số nghỉ việc YTD / nhân sự bình quân (đầu năm, hiện tại) x 100. */
  readonly turnoverYtd = computed<number | null>(() => {
    const k = this.kpi();
    if (!k || k.leftYtd == null) return null;
    const avg = ((k.headcountYearStart ?? 0) + (k.totalActive ?? 0)) / 2;
    return avg > 0 ? Math.round((k.leftYtd / avg) * 1000) / 10 : null;
  });

  private readonly charts = new Map<ChartKey, any>();
  private destroyed = false;

  constructor(
    readonly auth: AuthService,
    readonly i18n: I18nService,
    readonly notifications: NotificationService,
    private readonly tabs: TabService,
    private readonly api: HrmDashboardService,
    private readonly message: NzMessageService
  ) {
    const currentYear = new Date().getFullYear();
    this.years = Array.from({ length: 5 }, (_, i) => currentYear - i);
  }

  async ngAfterViewInit(): Promise<void> {
    // Chờ tải xong text đa ngôn ngữ trước khi vẽ biểu đồ (tên series/nhãn trục nằm trong options ApexCharts).
    await this.i18n.loadKeys(I18N_KEYS);
    if (this.destroyed) return;
    this.refresh();
  }

  ngOnDestroy(): void {
    this.destroyed = true;
    this.charts.forEach((c) => c?.destroy());
    this.charts.clear();
  }

  refresh(): void {
    this.loadSummary();
    this.loadMonthly(this.selectedYear());
    this.notifications.refresh();
  }

  onYearChange(year: number): void {
    this.selectedYear.set(year);
    this.loadMonthly(year);
  }

  exportUrl(): string {
    return '/hrm/api/empMonthlyStats/export?year=' + this.selectedYear();
  }

  // ---------------------------------------------------------------- Điều hướng

  /** Mở trang xác nhận theo cùng cơ chế dropdown thông báo (trang đích tự tra cứu khi mở từ đây). */
  openPending(path: string, titleKey: string, fallback: string): void {
    this.notifications.requestOpen(path);
    this.tabs.openTab(path, this.i18n.t(titleKey, fallback), 'route');
  }

  openExpiredContractTab(): void {
    this.tabs.openTab('/expired-contract-list', this.i18n.t('dashboard.contract.expiring', 'Hợp đồng sắp hết hạn'), 'route');
  }

  openNoContractTab(): void {
    this.tabs.openTab('/contract-info-list', this.i18n.t('hrm.quickLinks.noContract', 'Chưa có hợp đồng'), 'route');
  }

  // ---------------------------------------------------------------- Hiển thị

  fmt(v: number | null | undefined, digits = 0): string {
    if (v == null) return '-';
    return v.toLocaleString('vi-VN', { minimumFractionDigits: digits, maximumFractionDigits: digits });
  }

  /** Màu tag theo số ngày còn lại: <= 7 ngày đỏ, <= 15 ngày cam, còn lại xanh. */
  daysTagColor(days: number | null): string {
    if (days == null) return 'default';
    if (days <= 7) return 'error';
    if (days <= 15) return 'warning';
    return 'processing';
  }

  // ---------------------------------------------------------------- Tải dữ liệu

  private async loadSummary(): Promise<void> {
    this.loading.set(true);
    try {
      const data = await firstValueFrom(this.api.getSummary());
      if (this.destroyed) return;
      this.summary.set(data);
      this.renderStructureCharts(data);
    } catch {
      this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
    } finally {
      this.loading.set(false);
    }
  }

  private async loadMonthly(year: number): Promise<void> {
    let rows: EmpMonthlyStatsRow[] = [];
    try {
      rows = (await firstValueFrom(this.api.getEmpMonthlyStats(year))) ?? [];
    } catch {
      rows = [];
    }
    if (!this.destroyed) this.renderMonthlyCharts(rows);
  }

  // ---------------------------------------------------------------- Biểu đồ

  private renderMonthlyCharts(rows: EmpMonthlyStatsRow[]): void {
    const labels = Array.from({ length: 12 }, (_, i) => 'T' + (i + 1));
    const emp = new Array(12).fill(0);
    const joiners = new Array(12).fill(0);
    const leavers = new Array(12).fill(0);
    rows.forEach((r) => {
      const idx = r.monthNum - 1;
      if (idx < 0 || idx > 11) return;
      emp[idx] = r.empCount;
      joiners[idx] = r.newJoinerCount;
      leavers[idx] = r.leaverCount;
    });

    // Tổng nhân sự và số vào/nghỉ có thang đo rất khác nhau -> tách 2 biểu đồ (không dùng 2 trục y).
    this.draw('headcount', this.headcountEl, {
      ...this.baseOptions(240),
      chart: { ...this.baseOptions(240).chart, type: 'area' },
      series: [{ name: this.i18n.t('hrm.chart.personnel.totalEmp', 'Tổng nhân viên'), data: emp }],
      colors: [SERIES[0]],
      stroke: { width: 2, curve: 'straight' },
      fill: { type: 'gradient', gradient: { opacityFrom: 0.25, opacityTo: 0.02 } },
      markers: { size: 4, strokeWidth: 2, strokeColors: '#fff', hover: { size: 6 } },
      xaxis: { categories: labels, ...this.axisStyle() },
      yaxis: { labels: { formatter: (v: number) => this.fmt(v), style: { colors: AXIS_TEXT } } },
      legend: { show: false },
    });

    this.draw('movement', this.movementEl, {
      ...this.baseOptions(240),
      chart: { ...this.baseOptions(240).chart, type: 'bar' },
      series: [
        { name: this.i18n.t('hrm.chart.personnel.newJoiner', 'Nhân viên mới'), data: joiners },
        { name: this.i18n.t('hrm.chart.personnel.leaver', 'Nhân viên nghỉ việc'), data: leavers },
      ],
      colors: [SERIES[2], SERIES[1]],
      plotOptions: { bar: { columnWidth: '55%', borderRadius: 4, borderRadiusApplication: 'end' } },
      stroke: { show: true, width: 2, colors: ['transparent'] },
      xaxis: { categories: labels, ...this.axisStyle() },
      yaxis: { min: 0, forceNiceScale: true, labels: { formatter: (v: number) => (Number.isInteger(v) ? v : ''), style: { colors: AXIS_TEXT } } },
      legend: { position: 'top', horizontalAlign: 'right', fontSize: '12px' },
    });
  }

  private renderStructureCharts(data: HrmDashboardSummary): void {
    const notUpdated = this.i18n.t('hrm.dash.notUpdated', 'Chưa cập nhật');
    const nameOf = (s: HrmDashboardStat) => s.name || (s.code ? s.code : notUpdated);

    // Phòng ban: top N, phần còn lại gộp "Khác".
    const dept = [...(data.byDept ?? [])];
    let deptRows = dept.slice(0, MAX_DEPT_BARS).map((s) => ({ label: nameOf(s), value: s.value }));
    if (dept.length > MAX_DEPT_BARS) {
      const rest = dept.slice(MAX_DEPT_BARS).reduce((sum, s) => sum + s.value, 0);
      deptRows = [...deptRows, { label: this.i18n.t('hrm.dash.other', 'Khác'), value: rest }];
    }
    this.drawHorizontalBar('dept', this.deptEl, deptRows);

    this.drawDonut('gender', this.genderEl, (data.byGender ?? []).map((s) => ({ label: nameOf(s), value: s.value })));

    this.drawHorizontalBar('empType', this.empTypeEl, (data.byEmpType ?? []).map((s) => ({ label: nameOf(s), value: s.value })));
    this.drawHorizontalBar('degree', this.degreeEl, (data.byDegree ?? []).map((s) => ({ label: nameOf(s), value: s.value })));

    this.drawColumn('age', this.ageEl, this.orderedBands(data.byAge, AGE_ORDER, 'hrm.dash.age', {
      LT25: 'Dưới 25', A25_29: '25 - 29', A30_34: '30 - 34', A35_39: '35 - 39', A40_49: '40 - 49', GE50: 'Từ 50', NA: notUpdated,
    }));
    this.drawColumn('tenure', this.tenureEl, this.orderedBands(data.byTenure, TENURE_ORDER, 'hrm.dash.tenure', {
      LT1: 'Dưới 1 năm', Y1_3: '1 - 3 năm', Y3_5: '3 - 5 năm', Y5_10: '5 - 10 năm', GE10: 'Từ 10 năm',
    }));

    const trend = data.attendanceTrend ?? [];
    this.draw('trend', this.trendEl, {
      ...this.baseOptions(280),
      chart: { ...this.baseOptions(280).chart, type: 'line' },
      series: [
        { name: this.i18n.t('hrm.dash.series.leave', 'Nghỉ phép'), data: trend.map((t) => t.leaveCount) },
        { name: this.i18n.t('hrm.dash.series.ot', 'Tăng ca'), data: trend.map((t) => t.otCount) },
        { name: this.i18n.t('hrm.dash.series.abnormal', 'Bất thường chấm công'), data: trend.map((t) => t.abnormalCount) },
      ],
      colors: SERIES,
      stroke: { width: 2, curve: 'straight' },
      markers: { size: 4, strokeWidth: 2, strokeColors: '#fff', hover: { size: 6 } },
      xaxis: { categories: trend.map((t) => t.arDate), ...this.axisStyle() },
      yaxis: { min: 0, forceNiceScale: true, labels: { formatter: (v: number) => (Number.isInteger(v) ? v : ''), style: { colors: AXIS_TEXT } } },
      tooltip: { shared: true, intersect: false },
      legend: { position: 'top', horizontalAlign: 'right', fontSize: '12px' },
    });
  }

  /** Sắp các nhóm khoảng (tuổi/thâm niên) theo thứ tự cố định, bỏ nhóm "Chưa cập nhật" nếu rỗng. */
  private orderedBands(
    stats: HrmDashboardStat[] | undefined,
    order: string[],
    keyPrefix: string,
    fallbacks: Record<string, string>
  ): { label: string; value: number }[] {
    const byCode = new Map((stats ?? []).map((s) => [s.code ?? 'NA', s.value]));
    return order
      .filter((code) => code !== 'NA' || (byCode.get('NA') ?? 0) > 0)
      .map((code) => ({
        label: code === 'NA' ? fallbacks[code] : this.i18n.t(`${keyPrefix}.${code}`, fallbacks[code]),
        value: byCode.get(code) ?? 0,
      }));
  }

  private drawHorizontalBar(key: ChartKey, el: ElementRef<HTMLDivElement> | undefined, rows: { label: string; value: number }[]): void {
    const height = Math.max(160, rows.length * 30 + 50);
    this.draw(key, el, {
      ...this.baseOptions(height),
      chart: { ...this.baseOptions(height).chart, type: 'bar' },
      series: [{ name: this.i18n.t('hrm.dash.series.employees', 'Nhân viên'), data: rows.map((r) => r.value) }],
      colors: [MAGNITUDE],
      plotOptions: { bar: { horizontal: true, barHeight: '60%', borderRadius: 4, borderRadiusApplication: 'end' } },
      dataLabels: { enabled: true, offsetX: 0, style: { fontSize: '11px', colors: ['#fff'] }, formatter: (v: number) => this.fmt(v) },
      xaxis: { categories: rows.map((r) => r.label), labels: { style: { colors: AXIS_TEXT } }, axisBorder: { show: false } },
      yaxis: { labels: { maxWidth: 200, style: { colors: AXIS_TEXT } } },
      grid: { borderColor: GRID, xaxis: { lines: { show: true } }, yaxis: { lines: { show: false } } },
      legend: { show: false },
    });
  }

  private drawColumn(key: ChartKey, el: ElementRef<HTMLDivElement> | undefined, rows: { label: string; value: number }[]): void {
    this.draw(key, el, {
      ...this.baseOptions(240),
      chart: { ...this.baseOptions(240).chart, type: 'bar' },
      series: [{ name: this.i18n.t('hrm.dash.series.employees', 'Nhân viên'), data: rows.map((r) => r.value) }],
      colors: [MAGNITUDE],
      plotOptions: { bar: { columnWidth: '55%', borderRadius: 4, borderRadiusApplication: 'end', dataLabels: { position: 'top' } } },
      dataLabels: { enabled: true, offsetY: -18, style: { fontSize: '11px', colors: [AXIS_TEXT] }, formatter: (v: number) => this.fmt(v) },
      xaxis: { categories: rows.map((r) => r.label), ...this.axisStyle() },
      yaxis: { min: 0, forceNiceScale: true, labels: { formatter: (v: number) => (Number.isInteger(v) ? v : ''), style: { colors: AXIS_TEXT } } },
      legend: { show: false },
    });
  }

  private drawDonut(key: ChartKey, el: ElementRef<HTMLDivElement> | undefined, rows: { label: string; value: number }[]): void {
    // Donut chỉ hợp lý với ít nhóm: tối đa 3 màu phân loại, nhóm thứ 4 trở đi gộp "Khác".
    let slices = rows;
    if (rows.length > SERIES.length) {
      const rest = rows.slice(SERIES.length - 1).reduce((sum, r) => sum + r.value, 0);
      slices = [...rows.slice(0, SERIES.length - 1), { label: this.i18n.t('hrm.dash.other', 'Khác'), value: rest }];
    }
    const totalLabel = this.i18n.t('common.total', 'Tổng');
    this.draw(key, el, {
      chart: { type: 'donut', height: 260, fontFamily: 'inherit', animations: { enabled: false } },
      series: slices.map((s) => s.value),
      labels: slices.map((s) => s.label),
      colors: SERIES.slice(0, slices.length),
      stroke: { width: 2, colors: ['#fff'] },
      dataLabels: { enabled: true, formatter: (v: number) => v.toFixed(1) + '%', dropShadow: { enabled: false } },
      plotOptions: {
        pie: {
          donut: {
            size: '62%',
            labels: { show: true, total: { show: true, label: totalLabel, formatter: (w: any) => this.fmt(w.globals.seriesTotals.reduce((a: number, b: number) => a + b, 0)) } },
          },
        },
      },
      legend: { position: 'bottom', fontSize: '12px' },
      noData: { text: this.i18n.t('common.noData', 'Không có dữ liệu') },
    });
  }

  private baseOptions(height: number): any {
    return {
      chart: { height, toolbar: { show: false }, animations: { enabled: false }, fontFamily: 'inherit', zoom: { enabled: false } },
      dataLabels: { enabled: false },
      grid: { borderColor: GRID, strokeDashArray: 3 },
      noData: { text: this.i18n.t('common.noData', 'Không có dữ liệu'), align: 'center', verticalAlign: 'middle' },
    };
  }

  private axisStyle(): any {
    return { labels: { style: { colors: AXIS_TEXT } }, axisBorder: { show: false }, axisTicks: { show: false } };
  }

  private draw(key: ChartKey, el: ElementRef<HTMLDivElement> | undefined, options: any): void {
    const host = el?.nativeElement;
    if (!host || typeof ApexCharts === 'undefined') return;
    const existing = this.charts.get(key);
    if (existing) {
      existing.updateOptions(options, true, false);
      return;
    }
    const chart = new ApexCharts(host, options);
    chart.render();
    this.charts.set(key, chart);
  }
}
