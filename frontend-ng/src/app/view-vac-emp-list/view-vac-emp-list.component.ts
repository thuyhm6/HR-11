import { Component, OnInit, computed, signal, inject } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { forkJoin } from 'rxjs';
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
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { LEGACY_TEMPLATE_EXPORT_I18N_KEYS, LegacyTemplateExportService } from '../shared/legacy-template-export.service';
import { AuthDeptNode, CodeItem, PayScheduleOption, VacEmpRow, VacEmpSaveItem } from './view-vac-emp-list.model';
import { ViewVacEmpListService } from './view-vac-emp-list.service';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';

/** Các key message.properties dùng trong trang - toàn bộ là key sẵn có (dùng lại đúng key của JSP cũ). */
const I18N_KEYS = [
  'ess.infoApply.NAME_EMPID', 'pa.payear.title.payear', 'org.title.dept', 'common.includeSubDept',
  'ess.infoApply.renzhizhuangtai', 'sys.postManage.title.postGrade', 'common.select', 'common.selectAll',
  'ar.viewVacEmpList.NIANJIAQINGSUAN.b', 'ess.infoApply.SELECT', 'hrm.contract.save', 'ess.infoApply.export_to_Excel',
  'common.quickFilter', 'common.stt', 'ess.infoApply.EMP_ID', 'ess.infoApply.NAME', 'ess.infoApply.DEPT_NAME',
  'hrm.empinfo.DATE_STARTED', 'public.title.startDate', 'public.title.endDate',
  'ar.viewVacEmpList.SHANGNIANSHENGYUNIANJIA.b', 'ar.viewVacEmpList.SHENGCHENGNIANJIA.b',
  'ar.viewVacEmpList.TESHUNIANJIA.b', 'liang.ess.infoApply.title.totalAnnualLeave',
  'ar.viewVacEmpList.YIXIUNIANJIA.b', 'ar.viewVacEmpList.SHENPIGESHU.b',
  'hrm.empinfo.January', 'hrm.empinfo.February', 'hrm.empinfo.March', 'hrm.empinfo.April', 'hrm.empinfo.May',
  'hrm.empinfo.June', 'hrm.empinfo.July', 'hrm.empinfo.August', 'hrm.empinfo.September', 'hrm.empinfo.October',
  'hrm.empinfo.November', 'hrm.empinfo.December', 'ess.infoApply.Remainder', 'org.title.REMARK',
  'org.title.UPDATED_IP', 'hrm.empinfo.UPDATE_DATE', 'common.totalRows', 'common.loadFail', 'mep.msg.loadDeptFailed',
  'ess.message.NO_NEED_TO_SAVE_DATA', 'ess.message.confirm_sava', 'common.confirm', 'common.cancel',
  'alert.message.add_success', 'alert.message.add_fail', 'alert.message.QINGXUANZEDANGQIANNIAN.b',
  'alert.message.QINGSUANZHINENGZAIYIERYUEFEN.b', 'ar.viewVacClearInfo.QINGXUANZEZHIFUJIHUA.b',
  'ess.empInfo.pay_plan', 'display.mutual.liquidation', 'ess.infoApply.close',
  'pa.salary.canShu.caozuo_success', 'pa.salary.canShu.caozuo_fail',
];

/** Mã cha danh mục Trạng thái làm việc (EMP_OFFICE) - parentNo="15118" của JSP cũ. */
const EMP_OFFICE_PARENT_CODE = '15118';
/** Mã cha danh mục Chức cấp - combinParentNo="14015813,14015815" của JSP cũ. */
const POST_GRADE_PARENT_CODES = ['14015813', '14015815'];
/** Giống ait:date yearPlus="10" của JSP cũ. */
const YEAR_RANGE = 10;

/** Các cột tháng 1..12 (USE_VAC_1..12) - key i18n đúng JSP cũ. */
const MONTH_COLUMNS: { field: keyof VacEmpRow; key: string; fallback: string }[] = [
  { field: 'useVac1', key: 'hrm.empinfo.January', fallback: 'Tháng 1' },
  { field: 'useVac2', key: 'hrm.empinfo.February', fallback: 'Tháng 2' },
  { field: 'useVac3', key: 'hrm.empinfo.March', fallback: 'Tháng 3' },
  { field: 'useVac4', key: 'hrm.empinfo.April', fallback: 'Tháng 4' },
  { field: 'useVac5', key: 'hrm.empinfo.May', fallback: 'Tháng 5' },
  { field: 'useVac6', key: 'hrm.empinfo.June', fallback: 'Tháng 6' },
  { field: 'useVac7', key: 'hrm.empinfo.July', fallback: 'Tháng 7' },
  { field: 'useVac8', key: 'hrm.empinfo.August', fallback: 'Tháng 8' },
  { field: 'useVac9', key: 'hrm.empinfo.September', fallback: 'Tháng 9' },
  { field: 'useVac10', key: 'hrm.empinfo.October', fallback: 'Tháng 10' },
  { field: 'useVac11', key: 'hrm.empinfo.November', fallback: 'Tháng 11' },
  { field: 'useVac12', key: 'hrm.empinfo.December', fallback: 'Tháng 12' },
];

/**
 * Quản lý sử dụng phép năm - chuyển đổi từ JSP /ar/attendanceSettings/viewVacEmpList (Hanwha_HTSV):
 *  - Tìm kiếm: mã NV/họ tên, năm, phòng ban (+ bao gồm phòng ban con = seach_SON_FLAG), trạng thái, chức cấp.
 *  - Lưới: sửa trực tiếp "Đặc biệt" (ADD_VAC) và "Ghi chú"; Tổng phép / Còn lại tính lại ngay khi sửa (như JSP).
 *  - Lưu: chỉ gửi các dòng đã sửa (saveEmpVacInfo).
 *  - Thanh toán phép năm: chỉ năm hiện tại, tháng 1-2, chọn kế hoạch trả lương (viewVacClearInfo + executeVacClear).
 *  - Xuất Excel .xlsx ở client (thay autoExcel SQL_SEQMEAN=280 của bản gốc).
 * Popup tra cứu nhân viên (viewEmpInfoListTanchu) của JSP được thay bằng tìm theo từ khóa mã NV / họ tên.
 */
@Component({
  selector: 'app-view-vac-emp-list',
  standalone: true,
  imports: [EmpKeywordInputComponent, 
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
  templateUrl: './view-vac-emp-list.component.html',
  styleUrl: './view-vac-emp-list.component.css',
})
export class ViewVacEmpListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly monthColumns = MONTH_COLUMNS;
  readonly yearOptions = this.buildYearOptions();

  readonly rows = signal<VacEmpRow[]>([]);
  readonly loading = signal(false);
  readonly saving = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly empOfficeOptions = signal<CodeItem[]>([]);
  readonly postGradeOptions = signal<CodeItem[]>([]);
  readonly paySchedules = signal<PayScheduleOption[]>([]);

  /** Lọc nhanh client-side - thay ô "sSearch" của DataTables bản gốc. */
  readonly quickFilter = signal('');
  readonly filteredRows = computed(() => {
    const kw = this.quickFilter().trim().toLowerCase();
    if (!kw) return this.rows();
    return this.rows().filter((r) =>
      [r.empId, r.localName, r.deptName, r.postGradeName, r.remark]
        .some((v) => (v || '').toLowerCase().includes(kw)),
    );
  });

  /** vacationNo của các dòng đã sửa (modifyFlag bản gốc). */
  private readonly modified = new Set<string>();

  // Điều kiện tìm kiếm
  keyword = '';
  year = String(new Date().getFullYear());
  deptNo: string | null = null;
  sonFlag = false;
  empOffice: string | null = null;
  postGradeNo: string | null = null;

  // Popup thanh toán phép năm
  clearVisible = false;
  clearYear = '';
  clearPayScheduleNo: string | null = null;
  clearing = false;

  private readonly templateExport = inject(LegacyTemplateExportService);
  readonly exportingTemplate = signal(false);

  constructor(
    private readonly api: ViewVacEmpListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys([...I18N_KEYS, ...LEGACY_TEMPLATE_EXPORT_I18N_KEYS]);
    this.loadDeptTree();
    this.api.getCodeList(EMP_OFFICE_PARENT_CODE).subscribe((list) => this.empOfficeOptions.set(list ?? []));
    forkJoin(POST_GRADE_PARENT_CODES.map((code) => this.api.getCodeList(code))).subscribe((lists) =>
      this.postGradeOptions.set(lists.flatMap((l) => l ?? [])),
    );
  }

  // ==================== Tra cứu ====================

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .getList(this.listFilter())
      .subscribe({
        next: (rows) => {
          this.modified.clear();
          this.rows.set(rows ?? []);
          this.loading.set(false);
        },
        error: (err) => {
          this.errorMessage.set(err?.error?.error || this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.loading.set(false);
        },
      });
  }

  // ==================== Tính toán cột (giống JSP) ====================

  /** Tổng phép năm = Tạo phép năm + Còn lại năm ngoái + Đặc biệt. */
  totalVac(r: VacEmpRow): number {
    return this.round(this.n(r.totVacCnt) + this.n(r.lastYearVac) + this.n(r.addVac));
  }

  /** Đã nghỉ = USE_VAC (CONFIRM) + USE_VAC_CNT. */
  usedVac(r: VacEmpRow): number {
    return this.round(this.n(r.useVac) + this.n(r.useVacCnt));
  }

  /** Còn lại = Tổng phép năm - Đã nghỉ - Chờ duyệt. */
  remainVac(r: VacEmpRow): number {
    return this.round(this.totalVac(r) - this.usedVac(r) - this.n(r.affirmUseVac));
  }

  monthValue(r: VacEmpRow, field: keyof VacEmpRow): number | string {
    const v = r[field];
    return v === null || v === undefined || v === '' ? '' : this.round(Number(v));
  }

  fmt(v: number | null | undefined): number | string {
    return v === null || v === undefined ? '' : this.round(Number(v));
  }

  markModified(r: VacEmpRow): void {
    this.modified.add(r.vacationNo);
  }

  isModified(r: VacEmpRow): boolean {
    return this.modified.has(r.vacationNo);
  }

  // ==================== Lưu ====================

  save(): void {
    const items: VacEmpSaveItem[] = this.rows()
      .filter((r) => this.modified.has(r.vacationNo))
      .map((r) => ({ vacationNo: r.vacationNo, addVac: r.addVac ?? 0, remark: r.remark ?? '' }));
    if (!items.length) {
      this.message.info(this.i18n.t('ess.message.NO_NEED_TO_SAVE_DATA', 'Không có dữ liệu cần lưu'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('ess.message.confirm_sava', 'Đồng ý lưu không?'),
      nzOkText: this.i18n.t('common.confirm', 'Xác nhận'),
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: () => {
        this.saving.set(true);
        this.api.save(items).subscribe({
          next: (res) => {
            this.saving.set(false);
            this.message.success(res?.message || this.i18n.t('alert.message.add_success', 'Thêm thành công!'));
            this.search();
          },
          error: (err) => {
            this.saving.set(false);
            this.message.error(err?.error?.error || this.i18n.t('alert.message.add_fail', 'Lưu thất bại!'));
          },
        });
      },
    });
  }

  // ==================== Thanh toán phép năm ====================

  openClear(): void {
    const now = new Date();
    const currentYear = String(now.getFullYear());
    if (this.year !== currentYear) {
      this.message.error(
        this.i18n.t('alert.message.QINGXUANZEDANGQIANNIAN.b', 'Xin chọn năm hiện tại để tính ngày phép năm!'),
      );
      return;
    }
    const month = now.getMonth() + 1;
    if (month !== 1 && month !== 2) {
      this.message.error(
        this.i18n.t(
          'alert.message.QINGSUANZHINENGZAIYIERYUEFEN.b',
          'Phép năm còn lại năm ngoái chỉ có thể quyết toán vào tháng 1, 2 năm nay!',
        ),
      );
      return;
    }
    this.clearYear = currentYear;
    this.clearPayScheduleNo = null;
    this.clearVisible = true;
    this.api.getPaySchedules().subscribe({
      next: (list) => {
        this.paySchedules.set(list ?? []);
        // JSP cũ: select không có option trống -> mặc định chọn kế hoạch mới nhất (đầu danh sách).
        this.clearPayScheduleNo = list?.length ? list[0].payScheduleNo : null;
      },
      error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
    });
  }

  executeClear(): void {
    if (!this.clearPayScheduleNo) {
      this.message.error(this.i18n.t('ar.viewVacClearInfo.QINGXUANZEZHIFUJIHUA.b', 'Xin chọn kế hoạch trả lương!'));
      return;
    }
    this.clearing = true;
    this.api.executeVacClear(this.clearPayScheduleNo, this.clearYear).subscribe({
      next: (res) => {
        this.clearing = false;
        this.clearVisible = false;
        this.message.success(res?.message || this.i18n.t('pa.salary.canShu.caozuo_success', 'Thực hiện thành công!'));
        this.search();
      },
      error: (err) => {
        this.clearing = false;
        this.message.error(err?.error?.error || this.i18n.t('pa.salary.canShu.caozuo_fail', 'Thực hiện thất bại!'));
      },
    });
  }

  payScheduleLabel(p: PayScheduleOption): string {
    return `${p.payDate ?? ''} ${p.salaryDistinName ?? ''}`.trim();
  }

  // ==================== Xuất Excel ====================

  /** Bộ lọc hiện tại - dùng chung cho API list và nút "Xuất theo mẫu" (cùng tên field với tham số API list). */
  private listFilter() {
    return {
      keyword: this.keyword.trim(),
      year: this.year,
      deptNo: this.deptNo ?? '',
      sonFlag: this.sonFlag ? '1' : '',
      empOffice: this.empOffice ?? '',
      postGradeNo: this.postGradeNo ?? '',
    };
  }

  /**
   * Xuất Excel theo file mẫu gốc Hanwha_HTSV templates/report/280.xlsx (bản gốc: SQL_SEQMEAN=280) - toàn bộ dữ liệu
   * theo bộ lọc hiện tại, backend chạy lại query của màn hình (ScreenListReportDataProvider).
   */
  exportTemplate(): void {
    this.exportingTemplate.set(true);
    this.templateExport.export('280', this.listFilter()).subscribe({
      next: () => this.exportingTemplate.set(false),
      error: () => this.exportingTemplate.set(false),
    });
  }

  /** Xuất .xlsx client-side đúng các cột trên màn hình (thay autoExcel SQL_SEQMEAN=280 bản gốc). */
  exportExcel(): void {
    const t = (key: string, fb: string) => this.i18n.t(key, fb);
    const headers = [
      'No.',
      t('ess.infoApply.EMP_ID', 'Mã nhân viên'),
      t('ess.infoApply.NAME', 'Họ tên'),
      t('ess.infoApply.DEPT_NAME', 'Phòng ban'),
      t('sys.postManage.title.postGrade', 'Chức vụ'),
      t('hrm.empinfo.DATE_STARTED', 'Ngày vào làm'),
      t('public.title.startDate', 'Ngày bắt đầu'),
      t('public.title.endDate', 'Ngày kết thúc'),
      t('ar.viewVacEmpList.SHANGNIANSHENGYUNIANJIA.b', 'Còn lại năm ngoái'),
      t('ar.viewVacEmpList.SHENGCHENGNIANJIA.b', 'Tạo phép năm'),
      t('ar.viewVacEmpList.TESHUNIANJIA.b', 'Đặc biệt'),
      t('liang.ess.infoApply.title.totalAnnualLeave', 'Tổng phép năm'),
      t('ar.viewVacEmpList.YIXIUNIANJIA.b', 'Đã nghỉ'),
      t('ar.viewVacEmpList.SHENPIGESHU.b', 'Chờ duyệt'),
      ...MONTH_COLUMNS.map((m) => t(m.key, m.fallback)),
      t('ess.infoApply.Remainder', 'Còn lại'),
      t('org.title.REMARK', 'Ghi chú'),
      t('org.title.UPDATED_IP', 'Người thay đổi'),
      t('hrm.empinfo.UPDATE_DATE', 'Thời gian thay đổi'),
    ];
    const dataRows = this.filteredRows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.postGradeName, r.dateStarted, r.strtDate, r.endDate,
      this.fmt(r.lastYearVac), this.fmt(r.totVacCnt), this.fmt(r.addVac), this.totalVac(r), this.usedVac(r),
      this.fmt(r.affirmUseVac), ...MONTH_COLUMNS.map((m) => this.monthValue(r, m.field)), this.remainVac(r),
      r.remark ?? '', r.updatedBy ?? '', r.updateDate ?? '',
    ]);
    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'VacEmpList');
    XLSX.writeFile(workbook, `vac_emp_list_${this.year}.xlsx`);
  }

  // ==================== Phòng ban ====================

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
    const roots: NzTreeNodeOptions[] = [];
    map.forEach((node) => {
      if (node.parent && node.parent !== '0' && map.has(node.parent)) {
        map.get(node.parent)!.children!.push(node);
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

  // ==================== Tiện ích ====================

  private buildYearOptions(): string[] {
    const cur = new Date().getFullYear();
    const years: string[] = [];
    for (let y = cur + 1; y >= cur - YEAR_RANGE; y--) years.push(String(y));
    return years;
  }

  private n(v: number | null | undefined): number {
    const x = Number(v);
    return Number.isFinite(x) ? x : 0;
  }

  /** Làm tròn 2 chữ số để tránh sai số dấu phẩy động khi cộng/trừ ngày phép lẻ (0.5). */
  private round(v: number): number {
    return Math.round(v * 100) / 100;
  }
}
