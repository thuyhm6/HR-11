import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, computed, signal, inject } from '@angular/core';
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
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { LEGACY_TEMPLATE_EXPORT_I18N_KEYS, LegacyTemplateExportService } from '../shared/legacy-template-export.service';
import {
  ArPersonalSingleRow,
  ArPersonalStatItemKey,
  ArPersonalStatRow,
  AuthDeptNode,
  CodeItem,
} from './view-ar-personal-list.model';
import { ViewArPersonalListService } from './view-ar-personal-list.service';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';

/** Số dòng/trang giống DataTables bản gốc (lengthMenu 50/100/200/500). */
const VAPL_PAGE_SIZE_OPTIONS = [50, 100, 200, 500];

/** Mã cha loại nhân viên (ait:SelectSyCodeByCpnyID parentNo="13864" bản gốc). */
const EMP_TYPE_PARENT_CODE = '13864';

/** Toàn bộ key đã có trong 5 file messages*.properties (dùng lại key của JSP bản gốc). */
const I18N_KEYS = [
  'hr.viewPersonalInfo.title.DEPTNAME', 'hr.viewContractByInsert.title.EMPIDANDLOCALNAME', 'ess.infoApply.employee_type',
  'public.title.startDate', 'public.title.endDate', 'public.title.search', 'ess.infoApply.export_to_Excel',
  'ess.infoApply.EMPID', 'public.title.empName', 'ess.infoApply.DEPT_NAME', 'ess.infoApply.Rank',
  'ess.viewpersonalpainfo.heji', 'ar.viewArNavigationPage.NIANJIA.b', 'ess.viewpersonalpainfo.shijia',
  'ess.viewArPersonalList.YIBANBINGJIA.b', 'ess.viewArPersonalList.HAIZIBINGJIA.b',
  'ess.viewArPersonalList.CHANGQIBINGJIA.b', 'ess.viewArPersonalList.GERENHUNJIA.b',
  'ess.viewArPersonalList.HAIZIHUNJIA.b', 'ar.menu.title.gongshangjia', 'ess.viewArPersonalList.YOUXINSANGJIA.b',
  'ar.menu.title.chanjia', 'ar.menu.title.peichanjia', 'ar.menu.title.purujia',
  'ar.arForDeptCountInfoList.CHANQIANJIANCHAJIA.b', 'ar.menu.title.chuchai', 'ar.monthwork.title.kuanggong',
  'ess.title.LOUKA', 'ar.menu.title.keepHelth', 'ess.viewMonthDetailList.COVID19.b', 'ar.menu.title.chumen',
  'ar.monthwork.title.Lateness', 'ess.infoApply.leave_early',
  'public.title.empId', 'hr.viewPersonalInfo.title.LOCAL_NAME', 'ess.message.work_shift', 'ess.infoApply.working_hours',
  'ess.infoApply.date', 'ess.infoApply.attendance_type', 'ess.infoApply.in_door_time', 'ess.infoApply.out_door_time',
  'ess.infoApply.title.startTime', 'ess.infoApply.end_time', 'ess.infoApply.duration',
  'ess.message.rapid_screening', 'ess.message.NOT_FOUND_DATA', 'common.all', 'common.loadFail', 'common.totalRows',
  'common.close', 'mep.msg.loadDeptFailed',
];

/** Cột số lượng theo loại chấm công - đúng thứ tự cột và ITEM_NO khi click (changeURL) của JSP bản gốc. */
interface VaplItemColumn {
  key: ArPersonalStatItemKey;
  itemNo: string;
  labelKey: string;
  fallback: string;
  suffix?: string;
}

const ITEM_COLUMNS: VaplItemColumn[] = [
  { key: 'nianjia', itemNo: '141456', labelKey: 'ar.viewArNavigationPage.NIANJIA.b', fallback: 'Nghỉ phép năm' },
  { key: 'shijia', itemNo: '141454', labelKey: 'ess.viewpersonalpainfo.shijia', fallback: 'Nghỉ việc riêng' },
  { key: 'yibanbingjia', itemNo: '141464', labelKey: 'ess.viewArPersonalList.YIBANBINGJIA.b', fallback: 'Nghỉ ốm thường' },
  { key: 'haizibingjia', itemNo: '90000286', labelKey: 'ess.viewArPersonalList.HAIZIBINGJIA.b', fallback: 'Con ốm' },
  { key: 'changqibingjia', itemNo: '90000287', labelKey: 'ess.viewArPersonalList.CHANGQIBINGJIA.b', fallback: 'Nghỉ ốm dài ngày' },
  { key: 'gerenhunjia', itemNo: '90000289', labelKey: 'ess.viewArPersonalList.GERENHUNJIA.b', fallback: 'Bản thân kết hôn' },
  { key: 'haizihunjia', itemNo: '90000290', labelKey: 'ess.viewArPersonalList.HAIZIHUNJIA.b', fallback: 'Con kết hôn' },
  { key: 'gongshangjia', itemNo: '90000288', labelKey: 'ar.menu.title.gongshangjia', fallback: 'Nghỉ do TNLĐ' },
  { key: 'youxinsangjia', itemNo: '90000291', labelKey: 'ess.viewArPersonalList.YOUXINSANGJIA.b', fallback: 'Nghỉ hiếu có lương' },
  { key: 'chanjia', itemNo: '141461', labelKey: 'ar.menu.title.chanjia', fallback: 'Nghỉ thai sản' },
  { key: 'peichanjia', itemNo: '90000292', labelKey: 'ar.menu.title.peichanjia', fallback: 'Nghỉ thai sản cho nam' },
  { key: 'burujia', itemNo: '90000293', labelKey: 'ar.menu.title.purujia', fallback: 'Nghỉ cho con bú' },
  { key: 'chanqianjianchajia', itemNo: '141460', labelKey: 'ar.arForDeptCountInfoList.CHANQIANJIANCHAJIA.b', fallback: 'Nghỉ khám thai định kỳ' },
  { key: 'chuchai', itemNo: '90000294', labelKey: 'ar.menu.title.chuchai', fallback: 'Công tác' },
  { key: 'kuanggong', itemNo: '141443', labelKey: 'ar.monthwork.title.kuanggong', fallback: 'Nghỉ không phép' },
  { key: 'forgetCards', itemNo: '14015448', labelKey: 'ess.title.LOUKA', fallback: 'Quên quẹt thẻ' },
  { key: 'houbingjia', itemNo: '14013784', labelKey: 'ar.menu.title.keepHelth', fallback: 'Nghỉ dưỡng sức' },
  { key: 'tempLeave', itemNo: '14013790', labelKey: 'ess.viewMonthDetailList.COVID19.b', fallback: 'Nghỉ ngừng việc' },
  { key: 'temp50Leave', itemNo: '90000504', labelKey: 'ess.viewMonthDetailList.COVID19.b', fallback: 'Nghỉ ngừng việc', suffix: ' 50%' },
  { key: 'chumen', itemNo: '141468', labelKey: 'ar.menu.title.chumen', fallback: 'Xin ra ngoài' },
  { key: 'chidao', itemNo: '141441', labelKey: 'ar.monthwork.title.Lateness', fallback: 'Đến muộn' },
  { key: 'zaotui', itemNo: '141442', labelKey: 'ess.infoApply.leave_early', fallback: 'Về sớm' },
];

/**
 * Bản Angular của /ess/viewDept/viewArPersonalList (JSP + DataTables) dự án Hanwha_HTSV: thống kê chấm công
 * (AR_DETAIL_HTSV) theo từng nhân viên thuộc phạm vi quản lý, click số lượng để xem chi tiết từng ngày
 * (viewArPersonalSingleList). Xuất Excel phía client (.xlsx) thay cho autoExcel SQL_SEQMEAN=146 của bản gốc.
 */
@Component({
  selector: 'app-view-ar-personal-list',
  standalone: true,
  imports: [EmpKeywordInputComponent, 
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
    NzAlertModule,
    TranslatePipe,
  ],
  templateUrl: './view-ar-personal-list.component.html',
  styleUrl: './view-ar-personal-list.component.css',
})
export class ViewArPersonalListComponent implements OnInit {
  readonly pageSizeOptions = VAPL_PAGE_SIZE_OPTIONS;
  readonly itemColumns = ITEM_COLUMNS;

  readonly rows = signal<ArPersonalStatRow[]>([]);
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly deptTreeErrorMessage = signal<string | null>(null);
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly empTypeOptions = signal<CodeItem[]>([]);

  /** Lọc nhanh phía client (ô "Lọc nhanh" của DataTables bản gốc). */
  readonly quickFilter = signal('');
  readonly filteredRows = computed(() => {
    const kw = this.quickFilter().trim().toLowerCase();
    const list = this.rows();
    if (!kw) return list;
    return list.filter((r) =>
      [r.empId, r.localName, r.deptName, r.postGradeName].some((v) => (v ?? '').toLowerCase().includes(kw)),
    );
  });

  keyword = '';
  deptNos: string[] = [];
  empTypeCode: string | null = null;
  startDate: Date | null = null;
  endDate: Date | null = null;

  /** Khoảng ngày của lần tra cứu gần nhất - dùng khi mở chi tiết (bản gốc đọc lại ô ngày trên form). */
  private searchedStart = '';
  private searchedEnd = '';

  readonly detailVisible = signal(false);
  readonly detailTitle = signal('');
  readonly detailLoading = signal(false);
  readonly detailErrorMessage = signal<string | null>(null);
  readonly detailRows = signal<ArPersonalSingleRow[]>([]);

  private deptChildrenMap = new Map<string, string[]>();

  private readonly templateExport = inject(LegacyTemplateExportService);
  readonly exportingTemplate = signal(false);

  constructor(
    private readonly api: ViewArPersonalListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys([...I18N_KEYS, ...LEGACY_TEMPLATE_EXPORT_I18N_KEYS]);
    this.initDefaultDateRange();
    this.loadDeptTree();
    this.api.getCodeList(EMP_TYPE_PARENT_CODE).subscribe({
      next: (list) => this.empTypeOptions.set(list ?? []),
      error: () => this.empTypeOptions.set([]),
    });
  }

  /** Bản gốc: mặc định từ ngày 1 tháng hiện tại đến hôm nay. */
  private initDefaultDateRange(): void {
    const now = new Date();
    this.startDate = new Date(now.getFullYear(), now.getMonth(), 1);
    this.endDate = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.searchedStart = this.formatDmy(this.startDate);
    this.searchedEnd = this.formatDmy(this.endDate);
    this.api
      .getStatList(this.listFilter())
      .subscribe({
        next: (list) => {
          this.rows.set(list ?? []);
          this.loading.set(false);
        },
        error: () => {
          this.errorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.loading.set(false);
        },
      });
  }

  onQuickFilterChange(value: string): void {
    this.quickFilter.set(value ?? '');
  }

  trackByRow = (_: number, row: ArPersonalStatRow): string => row.personId;

  itemValue(row: ArPersonalStatRow, col: VaplItemColumn): number {
    return Number(row[col.key] ?? 0);
  }

  columnLabel(col: VaplItemColumn): string {
    return this.i18n.t(col.labelKey, col.fallback) + (col.suffix ?? '');
  }

  // ==================== Chi tiết (changeURL -> viewArPersonalSingleList bản gốc) ====================

  openDetail(row: ArPersonalStatRow, col: VaplItemColumn): void {
    this.detailTitle.set(this.columnLabel(col));
    this.detailVisible.set(true);
    this.detailLoading.set(true);
    this.detailErrorMessage.set(null);
    this.detailRows.set([]);
    this.api.getSingleList(row.personId, col.itemNo, this.searchedStart, this.searchedEnd).subscribe({
      next: (list) => {
        this.detailRows.set(list ?? []);
        this.detailLoading.set(false);
      },
      error: () => {
        this.detailErrorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
        this.detailLoading.set(false);
      },
    });
  }

  closeDetail(): void {
    this.detailVisible.set(false);
  }

  // ==================== Xuất Excel (.xlsx phía client) ====================

  /** Bộ lọc hiện tại - dùng chung cho API list và nút "Xuất theo mẫu" (cùng tên field với tham số API list). */
  private listFilter() {
    return {
      keyword: this.keyword.trim(),
      deptNos: this.expandDeptSelection(this.deptNos).join(','),
      empTypeCode: this.empTypeCode ?? '',
      startDate: this.formatDmy(this.startDate),
      endDate: this.formatDmy(this.endDate),
    };
  }

  /**
   * Xuất Excel theo file mẫu gốc Hanwha_HTSV templates/report/146.xlsx (bản gốc: SQL_SEQMEAN=146) - toàn bộ dữ liệu
   * theo bộ lọc hiện tại, backend chạy lại query của màn hình (ScreenListReportDataProvider).
   */
  exportTemplate(): void {
    this.exportingTemplate.set(true);
    this.templateExport.export('146', this.listFilter()).subscribe({
      next: () => this.exportingTemplate.set(false),
      error: () => this.exportingTemplate.set(false),
    });
  }

  exportExcel(): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    const data = this.filteredRows();
    if (!data.length) {
      this.message.warning(t('ess.message.NOT_FOUND_DATA', 'Không tìm thấy dữ liệu!'));
      return;
    }
    const heji = t('ess.viewpersonalpainfo.heji', 'Tổng');
    const headers = [
      'NO', t('ess.infoApply.EMPID', 'Mã nhân viên'), t('public.title.empName', 'Họ tên'),
      t('ess.infoApply.DEPT_NAME', 'Phòng ban'), t('ess.infoApply.Rank', 'Chức vụ'),
      heji, `${heji} (late, early, go out)`,
      ...this.itemColumns.map((c) => this.columnLabel(c)),
    ];
    const body = data.map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName ?? '', r.postGradeName ?? '',
      Number(r.heji ?? 0), Number(r.hejiLateEarlyGoOut ?? 0),
      ...this.itemColumns.map((c) => this.itemValue(r, c)),
    ]);
    const ws = XLSX.utils.aoa_to_sheet([headers, ...body]);
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, 'ArPersonalList');
    XLSX.writeFile(wb, `ArPersonalList_${formatDate(new Date(), 'yyyyMMdd_HHmmss', 'en-US')}.xlsx`);
  }

  // ==================== Cây phòng ban ====================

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

  /** nz-tree-select chỉ trả key node được tick - tự mở rộng xuống phòng ban con
   *  (bản gốc lọc START WITH DEPT_NO CONNECT BY PRIOR ...). */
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

  private formatDmy(d: Date | null): string {
    return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : '';
  }
}
