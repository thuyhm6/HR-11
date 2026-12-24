import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, ViewChild, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { HttpErrorResponse } from '@angular/common/http';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { CheckAttendanceExForBatchService } from './check-attendance-ex-for-batch.service';
import { AuthDeptNode, CheckAttendanceExRow, CodeItem } from './check-attendance-ex-for-batch.model';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { AttendanceExApplyDetailComponent } from '../shared/attendance-ex-apply-detail/attendance-ex-apply-detail.component';
import { AttendanceExApplyDetail } from '../shared/attendance-ex-apply-detail/attendance-ex-apply-detail.model';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';

/** Toàn bộ key đã có sẵn trong 5 file messages*.properties (dùng lại key của JSP bản gốc). */
const I18N_KEYS = [
  'ess.infoApply.NAME_EMPID', 'hr.viewPersonalInfo.title.DEPTNAME', 'public.title.startDate', 'public.title.endDate',
  'ess.infoApply.approval_status', 'hrm.empinfo.SEARCH', 'ess.affirmApply.title.quxiaoshenqing',
  'ess.message.rapid_screening', 'ess.message.NOT_FOUND_DATA', 'common.all',
  'ess.infoApply.EMPID', 'ess.infoApply.NAME', 'ess.infoApply.DEPT', 'ess.infoApply.attendance_date',
  'ess.infoApply.yichangleixing', 'ess.infoApply.card_clock_time', 'ess.infoApply.time_quantum',
  'ess.message.work_shift', 'ess.infoApply.working_hours', 'ess.infoApply.Reason', 'evs.affirm.personnel_record.e',
  'ess.infoApply.in_door_card', 'ess.infoApply.out_door_card', 'ess.title.RENSHITONGGUO', 'ess.title.RENSHIFOUJUE',
  'alert.message.ess.affirmApply.chooseApplyRecordFirstForBatch',
  'ar.viewApplyAttenanceManagentInfoList.QUEDINGPILIANGQUXIAOMA.b',
  'ar.viewApplyAttenanceManagentInfoList.MINGXICHAKAN.b',
  'essCommon.cancelSuccess', 'essCommon.cancelFail',
  'common.loadFail', 'common.totalRows', 'common.print', 'common.close', 'mep.msg.loadDeptFailed',
];

/** Mã cha trạng thái phê duyệt (ait:SelectSyCodeCombinByCpnyID combinParentNo="14014304" bản gốc). */
const AFFIRM_FLAG_PARENT_CODE = '14014304';

/** Trạng thái được phép hủy đơn - đúng điều kiện hiển thị checkbox ở bản gốc. */
const CANCELABLE_AFFIRM_FLAGS = new Set(['14014306', '14014307', '14014308']);

/**
 * Bản Angular của /ess/infoApplyLeave/viewCheckAttencetanceExForBatchList (JSP + DataTables) dự án Hanwha_HTSV:
 * quản lý/giám sát tra cứu các đơn xác nhận chấm công bất thường của nhân viên cấp dưới, xem chi tiết phê duyệt
 * (click cột "Phân loại") và hủy hàng loạt các đơn đang chờ duyệt/đang duyệt/đã duyệt.
 */
@Component({
  selector: 'app-check-attendance-ex-for-batch',
  standalone: true,
  imports: [EmpKeywordInputComponent, 
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzSelectModule,
    NzButtonModule,
    NzCheckboxModule,
    NzDatePickerModule,
    NzTreeSelectModule,
    NzAlertModule,
    NzModalModule,
    AttendanceExApplyDetailComponent,
    TranslatePipe,
  ],
  templateUrl: './check-attendance-ex-for-batch.component.html',
  styleUrl: './check-attendance-ex-for-batch.component.css',
})
export class CheckAttendanceExForBatchComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<CheckAttendanceExRow[]>([]);
  readonly loading = signal(false);
  readonly cancelling = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly affirmFlagOptions = signal<CodeItem[]>([]);

  /** Lọc nhanh phía client (tương đương ô "Lọc nhanh" của DataTables bản gốc). */
  readonly quickFilter = signal('');
  readonly filteredRows = computed(() => {
    const kw = this.quickFilter().trim().toLowerCase();
    const list = this.rows();
    if (!kw) return list;
    return list.filter((r) =>
      [r.empId, r.localName, r.deptName, r.arDateStr, r.itemName, r.shiftName, r.applyReason, r.affirmFlagName, r.hrComment]
        .some((v) => (v ?? '').toString().toLowerCase().includes(kw)),
    );
  });

  readonly checkedIds = signal<Set<string>>(new Set());
  readonly cancelableRows = computed(() => this.filteredRows().filter((r) => this.isCancelable(r)));
  readonly allChecked = computed(() => {
    const list = this.cancelableRows();
    return list.length > 0 && list.every((r) => this.checkedIds().has(r.applyNo));
  });
  readonly indeterminate = computed(() => {
    const list = this.cancelableRows();
    const n = list.filter((r) => this.checkedIds().has(r.applyNo)).length;
    return n > 0 && n < list.length;
  });

  keyword = '';
  deptNos: string[] = [];
  fromDate: Date | null = null;
  toDate: Date | null = null;
  affirmFlag: string | null = null;

  readonly detailVisible = signal(false);
  readonly detailLoading = signal(false);
  readonly detailErrorMessage = signal<string | null>(null);
  readonly detailData = signal<AttendanceExApplyDetail | null>(null);

  @ViewChild(AttendanceExApplyDetailComponent) private caefbDetail?: AttendanceExApplyDetailComponent;

  /** id -> danh sách id con trực tiếp - dùng để mở rộng lựa chọn cây phòng ban khi tra cứu. */
  private deptChildrenMap = new Map<string, string[]>();

  constructor(
    private readonly api: CheckAttendanceExForBatchService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.initDefaultDateRange();
    this.loadDeptTree();
    this.api.getCodeList(AFFIRM_FLAG_PARENT_CODE).subscribe({
      next: (list) => this.affirmFlagOptions.set(list ?? []),
      error: () => this.affirmFlagOptions.set([]),
    });
  }

  /** Bản gốc: lần đầu vào trang mặc định từ ngày 1 đến ngày cuối tháng hiện tại. */
  private initDefaultDateRange(): void {
    const now = new Date();
    this.fromDate = new Date(now.getFullYear(), now.getMonth(), 1);
    this.toDate = new Date(now.getFullYear(), now.getMonth() + 1, 0);
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.checkedIds.set(new Set());
    this.api
      .getList({
        keyword: this.keyword.trim(),
        deptNos: this.expandDeptSelection(this.deptNos).join(','),
        fromDate: this.formatDmy(this.fromDate),
        toDate: this.formatDmy(this.toDate),
        affirmFlag: this.affirmFlag ?? '',
      })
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

  trackByRow = (_: number, row: CheckAttendanceExRow): string => row.applyNo;

  // ==================== Chọn dòng & hủy đơn hàng loạt ====================

  isCancelable(row: CheckAttendanceExRow): boolean {
    return CANCELABLE_AFFIRM_FLAGS.has(String(row.affirmFlag ?? ''));
  }

  isChecked(row: CheckAttendanceExRow): boolean {
    return this.checkedIds().has(row.applyNo);
  }

  onItemChecked(row: CheckAttendanceExRow, checked: boolean): void {
    const next = new Set(this.checkedIds());
    if (checked) next.add(row.applyNo);
    else next.delete(row.applyNo);
    this.checkedIds.set(next);
  }

  onAllChecked(checked: boolean): void {
    const next = new Set(this.checkedIds());
    this.cancelableRows().forEach((r) => (checked ? next.add(r.applyNo) : next.delete(r.applyNo)));
    this.checkedIds.set(next);
  }

  onQuickFilterChange(value: string): void {
    this.quickFilter.set(value ?? '');
  }

  cancelSelected(): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    const selected = this.rows().filter((r) => this.isCancelable(r) && this.checkedIds().has(r.applyNo));
    if (!selected.length) {
      this.message.error(
        t('alert.message.ess.affirmApply.chooseApplyRecordFirstForBatch', 'Vui lòng chọn đơn cần thao tác!'),
      );
      return;
    }
    this.modal.confirm({
      nzTitle: t('ess.affirmApply.title.quxiaoshenqing', 'Hủy bỏ'),
      nzContent: t('ar.viewApplyAttenanceManagentInfoList.QUEDINGPILIANGQUXIAOMA.b', 'Đồng ý hủy bỏ không?'),
      nzOnOk: () => this.runCancel(selected.map((r) => r.applyNo)),
    });
  }

  private runCancel(applyNos: string[]): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    this.cancelling.set(true);
    this.api.cancel(applyNos).subscribe({
      next: (res) => {
        this.cancelling.set(false);
        if (res?.success) {
          this.message.success(res.message || t('essCommon.cancelSuccess', 'Hủy bỏ thành công.'));
          this.search();
        } else {
          this.message.error(res?.error || t('essCommon.cancelFail', 'Hủy bỏ thất bại.'));
        }
      },
      error: (err: HttpErrorResponse) => {
        this.cancelling.set(false);
        this.message.error(err?.error?.error || t('essCommon.cancelFail', 'Hủy bỏ thất bại.'));
      },
    });
  }

  // ==================== Modal chi tiết (click cột "Phân loại" - changeURL_ess3466 bản gốc) ====================

  openDetail(row: CheckAttendanceExRow): void {
    if (!row.applyNo) return;
    this.detailVisible.set(true);
    this.detailLoading.set(true);
    this.detailErrorMessage.set(null);
    this.detailData.set(null);

    this.api.getDetail(row.applyNo, row.itemNo).subscribe({
      next: (res) => {
        this.detailData.set(res ? { ...res, approvalList: res.approvalList ?? [] } : null);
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

  printDetail(): void {
    this.caefbDetail?.print();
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

  /** nz-tree-select chỉ trả key của node được tick trực tiếp - tự mở rộng xuống phòng ban con
   *  (bản gốc lọc START WITH ... CONNECT BY theo phòng ban đã chọn). */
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

  /** Gửi lên BE dạng dd/MM/yyyy (mapper chuyển TO_DATE(...,'DD/MM/YYYY') như bản gốc). */
  private formatDmy(d: Date | null): string {
    return d ? formatDate(d, 'dd/MM/yyyy', 'en-US') : '';
  }
}
