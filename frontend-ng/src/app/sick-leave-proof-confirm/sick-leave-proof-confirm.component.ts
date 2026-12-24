import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { SickLeaveProofConfirmService } from './sick-leave-proof-confirm.service';
import { AuthDeptNode, CodeItem, SickLeaveProofUiRow } from './sick-leave-proof-confirm.model';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Toàn bộ key đã có sẵn trong 5 file messages*.properties (dùng lại đúng key của JSP gốc). */
const I18N_KEYS = [
  'hr.viewPersonalInfo.title.DEPTNAME', 'hrm.empinfo.nameAndEmpid', 'ess.infoApply.Period',
  'ess.infoApply.employee_type', 'ess.empInfo.submitted_status', 'ess.infoApply.whole',
  'ess.affirmApply.title.remark.weitijiao', 'ess.affirmApply.title.remark.yitijiao',
  'ar.viewSickLeaveProof.QUERENTIJIAO.b', 'hrm.empinfo.QUERY', 'common.clearFilter',
  'hr.viewPersonalInfo.title.EMPID', 'ess.viewApply.title.applyName', 'hrm.empinfo.POST_FAMILY',
  'sys.postManage.title.postGrade', 'ess.viewApply.title.applyDate', 'ar.viewLeaveConfirmList.JUXIUJIAJIESHUSHIJIAN.b',
  'ess.viewApply.title.leaveApplyType', 'ar.viewLeaveConfirmList.SHENQINGSHIDUAN.b',
  'ar.viewLeaveConfirmList.XIUJIASHICHANG.b', 'ar.viewLeaveConfirmList.SHENQINGXIUJIAYUANYIN.b',
  'ar.viewLeaveConfirmList.DAISHENQINGREN.b', 'ar.viewsummaryparameteritem.title.day',
  'ar.viewsummaryparameteritem.title.hour', 'ar.viewPOtApplyInfoConfirmList.QINGXIANGOUXUANCAOZUOSHUJU.b',
  'hrm.alert.empinfo.Perform_operation', 'pa.salary.canShu.caozuo_success', 'pa.salary.canShu.caozuo_fail',
  'common.confirm', 'common.no.serial', 'common.totalRows', 'common.noData', 'common.loadFail',
  'mep.msg.loadDeptFailed', 'applyAtt.sendError',
];

/** Mã cha danh mục Loại nhân viên - đúng parentNo="13864" của JSP gốc. */
const EMP_TYPE_PARENT_CODE = '13864';

const PROOF_OPTIONS: { value: string; labelKey: string; fallback: string }[] = [
  { value: '', labelKey: 'ess.infoApply.whole', fallback: 'Tất cả' },
  { value: '0', labelKey: 'ess.affirmApply.title.remark.weitijiao', fallback: 'Chưa nộp' },
  { value: '1', labelKey: 'ess.affirmApply.title.remark.yitijiao', fallback: 'Đã nộp' },
];

/**
 * Bản Angular của /ess/arConfirm/viewSickLeaveProofConfirmList (Hanwha_HTSV, JSP + DataTables) -
 * HR xác nhận nhân viên đã nộp giấy khám bệnh cho các đơn nghỉ ốm.
 *  - Lọc: phòng ban (gồm phòng ban con), mã NV/họ tên, khoảng thời gian nghỉ, loại NV, trạng thái nộp.
 *  - Checkbox chỉ hiện ở đơn chưa nộp; "Xác nhận" hàng loạt hoặc từng dòng (FLAG = 1).
 *  - Bản gốc tải toàn bộ rồi phân trang client; bản mới phân trang server-side (DataTablesResponse),
 *    nên chọn hàng loạt chỉ áp dụng cho trang đang xem.
 */
@Component({
  selector: 'app-sick-leave-proof-confirm',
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
    NzCheckboxModule,
    NzTagModule,
    NzTreeSelectModule,
    NzModalModule,
    NzAlertModule,
    TranslatePipe,
  ],
  templateUrl: './sick-leave-proof-confirm.component.html',
  styleUrl: './sick-leave-proof-confirm.component.css',
})
export class SickLeaveProofConfirmComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly proofOptions = PROOF_OPTIONS;

  readonly rows = signal<SickLeaveProofUiRow[]>([]);
  readonly loading = signal(false);
  readonly submitting = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly recordsTotal = signal(0);
  readonly empTypeOptions = signal<CodeItem[]>([]);
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  // Điều kiện tìm kiếm
  deptNo: string | null = null;
  keyword = '';
  startDate: Date | null = null;
  endDate: Date | null = null;
  empTypeCode: string | null = null;
  proofYn = '';

  pageIndex = 1;
  pageSize = 50; // iDisplayLength = 50 bản gốc

  constructor(
    private readonly api: SickLeaveProofConfirmService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.api.getCodeList(EMP_TYPE_PARENT_CODE).subscribe((list) => this.empTypeOptions.set(list ?? []));
    this.loadDeptTree();
    // Bản gốc hiển thị danh sách ngay khi mở trang
    this.loadPage();
  }

  // ==================== Tra cứu & phân trang ====================

  search(): void {
    this.pageIndex = 1;
    this.loadPage();
  }

  clearSearch(): void {
    this.deptNo = null;
    this.keyword = '';
    this.startDate = null;
    this.endDate = null;
    this.empTypeCode = null;
    this.proofYn = '';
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
    this.api
      .getPageList({
        deptNo: this.deptNo ?? '',
        keyword: this.keyword.trim(),
        startDate: this.formatYmd(this.startDate),
        endDate: this.formatYmd(this.endDate),
        empTypeCode: this.empTypeCode ?? '',
        proofYn: this.proofYn,
        draw: this.pageIndex,
        start: (this.pageIndex - 1) * this.pageSize,
        length: this.pageSize,
      })
      .subscribe({
        next: (res) => {
          if (res.error) {
            this.errorMessage.set(res.error);
            this.rows.set([]);
            this.recordsTotal.set(0);
          } else {
            this.rows.set((res.data ?? []).map((r) => ({ ...r, selected: false })));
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

  // ==================== Chọn dòng (chỉ đơn chưa nộp) ====================

  isSubmitted(row: SickLeaveProofUiRow): boolean {
    return row.proofYn === '1';
  }

  private selectableRows(): SickLeaveProofUiRow[] {
    return this.rows().filter((r) => !this.isSubmitted(r));
  }

  get allSelected(): boolean {
    const rows = this.selectableRows();
    return rows.length > 0 && rows.every((r) => r.selected);
  }

  get someSelected(): boolean {
    return this.selectableRows().some((r) => r.selected) && !this.allSelected;
  }

  toggleSelectAll(checked: boolean): void {
    this.selectableRows().forEach((r) => (r.selected = checked));
  }

  // ==================== Xác nhận nộp giấy khám bệnh ====================

  /** Nút "Xác nhận" trên thanh công cụ - leaveConfirmBatch(1) bản gốc. */
  confirmBatch(): void {
    const applyNos = this.selectableRows()
      .filter((r) => r.selected)
      .map((r) => r.applyNo);
    this.askAndConfirm(applyNos);
  }

  /** Link "Xác nhận" trên từng dòng - sickLeaveProofConfirmSingle(1, index) bản gốc. */
  confirmSingle(row: SickLeaveProofUiRow): void {
    this.askAndConfirm([row.applyNo]);
  }

  private askAndConfirm(applyNos: string[]): void {
    if (!applyNos.length) {
      this.message.warning(
        this.i18n.t('ar.viewPOtApplyInfoConfirmList.QINGXIANGOUXUANCAOZUOSHUJU.b', 'Xin chọn dữ liệu thực hiện'),
      );
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('common.confirm', 'Xác nhận'),
      nzContent: this.i18n.t('hrm.alert.empinfo.Perform_operation', 'Đồng ý thực hiện không?'),
      nzOnOk: () => this.runConfirm(applyNos),
    });
  }

  private runConfirm(applyNos: string[]): void {
    this.submitting.set(true);
    this.api.confirm(applyNos).subscribe({
      next: (res) => {
        this.submitting.set(false);
        if (res.success) {
          this.message.success(this.i18n.t('pa.salary.canShu.caozuo_success', 'Thực hiện thành công!'));
          this.loadPage();
        } else {
          this.message.error(res.error || this.i18n.t('pa.salary.canShu.caozuo_fail', 'Thực hiện thất bại!'), {
            nzDuration: 6000,
          });
        }
      },
      error: () => {
        this.submitting.set(false);
        this.message.error(this.i18n.t('applyAtt.sendError', 'Lỗi khi gửi dữ liệu!'), { nzDuration: 6000 });
      },
    });
  }

  // ==================== Hiển thị ====================

  /** Cột "Cách kết thúc nghỉ phép": <= 0 thì "0 Ngày", ngược lại "x Ngày y Tiếng" (đúng JSP gốc). */
  overText(row: SickLeaveProofUiRow): string {
    const day = parseInt(row.overDay ?? '', 10) || 0;
    const hour = parseInt(row.overHour ?? '', 10) || 0;
    const dayLbl = this.i18n.t('ar.viewsummaryparameteritem.title.day', 'Ngày');
    if (day <= 0 && hour <= 0) return `0 ${dayLbl}`;
    return `${day} ${dayLbl} ${hour} ${this.i18n.t('ar.viewsummaryparameteritem.title.hour', 'Tiếng')}`;
  }

  /** Thời lượng quy đổi Ngày/Tiếng theo DAY_HOURS - đúng initEditFun_ar0903() bản gốc. */
  durationText(row: SickLeaveProofUiRow): string {
    const len = parseFloat(row.applyLength ?? '');
    const dh = parseFloat(row.dayHours ?? '');
    const dayLbl = this.i18n.t('ar.viewsummaryparameteritem.title.day', 'Ngày');
    const hourLbl = this.i18n.t('ar.viewsummaryparameteritem.title.hour', 'Tiếng');
    if (isNaN(len)) return '';
    if (isNaN(dh) || dh <= 0) return `${len} ${hourLbl}`;
    const days = Math.floor(len / dh);
    const hours = Math.round((len % dh) * 100) / 100;
    const parts: string[] = [];
    if (days > 0) parts.push(`${days} ${dayLbl}`);
    if (hours > 0) parts.push(`${hours} ${hourLbl}`);
    return parts.length ? parts.join(' ') : `0 ${hourLbl}`;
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

  private formatYmd(d: Date | null): string {
    return d ? formatDate(d, 'yyyy-MM-dd', 'en-US') : '';
  }
}
