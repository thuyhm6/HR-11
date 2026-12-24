import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { ViewArCardRecordService } from '../view-ar-card-record/view-ar-card-record.service';
import { ArCardRecordDto, AuthDeptNode, INSERT_BY_PENDING } from '../view-ar-card-record/view-ar-card-record.model';
import { ViewArCardRecordApproveService } from './view-ar-card-record-approve.service';
import { ArCardRecordApproveStatus } from './view-ar-card-record-approve.model';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
const I18N_KEYS = [
  'common.search.empIdOrName', 'common.placeholder.enterEmpId', 'common.fromDate', 'common.toDate',
  'common.deptName', 'common.search', 'common.clearFilter', 'common.select', 'common.stt', 'common.empId',
  'common.empName', 'common.position', 'common.loadFail', 'common.totalRows', 'attSearch.shiftType',
  'attSearch.workDate', 'acr.col.swipeTime', 'acr.col.doorType', 'acr.col.remark', 'mep.msg.loadDeptFailed',
  'ar.viewArCardRecordApprove.title.menu', 'ar.viewArCardRecordApprove.title.pending',
  'ar.viewArCardRecordApprove.title.approved', 'ar.viewArCardRecordApprove.title.status',
  'ar.viewArCardRecordApprove.title.createdBy', 'ar.viewArCardRecordApprove.title.updatedBy',
  'ar.viewArCardRecordApprove.button.approve', 'ar.viewArCardRecordApprove.alert.choose',
  'ar.viewArCardRecordApprove.alert.confirm', 'ar.viewArCardRecordApprove.message.success',
  'ar.viewArCardRecordApprove.message.fail',
];

/**
 * Bản Angular của ar/attendanceMintenance/viewArCardRecordApprove.jsp (dự án Hanwha_HTSV) - quản lý phê duyệt
 * dữ liệu quẹt thẻ nhập tay. Dữ liệu thêm/sửa/import Excel ở màn hình view-ar-card-record được lưu
 * INSERT_BY='P' (Nhập tay - chưa phê duyệt); phê duyệt chuyển 'P' -> 'H' và ghi AR_SHIFT_CHANGE để tính lại công.
 * Phạm vi dữ liệu: phòng ban người đăng nhập quản lý (trưởng bộ phận / AR_SUPERVISOR_INFO) - dùng chung bộ lọc
 * commonFilter với màn hình lịch sử ra vào (ArCardRecordMapper.xml).
 */
@Component({
  selector: 'app-view-ar-card-record-approve',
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
    NzCheckboxModule,
    NzModalModule,
    NzAlertModule,
    NzTagModule,
    TranslatePipe,
  ],
  templateUrl: './view-ar-card-record-approve.component.html',
  styleUrl: './view-ar-card-record-approve.component.css',
})
export class ViewArCardRecordApproveComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<ArCardRecordDto[]>([]);
  readonly loading = signal(false);
  readonly approving = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly recordsTotal = signal(0);
  readonly deptTreeErrorMessage = signal<string | null>(null);
  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly selectedRecordNos = signal<Set<number>>(new Set());
  /** Trạng thái của dữ liệu đang hiển thị (theo lần tra cứu gần nhất) - quyết định hiện nút Phê duyệt. */
  readonly loadedStatus = signal<ArCardRecordApproveStatus>('PENDING');

  keyword = '';
  deptNos: string[] = [];
  fromDate: Date | null = null;
  toDate: Date | null = null;
  approveStatus: ArCardRecordApproveStatus = 'PENDING';

  pageIndex = 1;
  pageSize = 25;

  private deptChildrenMap = new Map<string, string[]>();

  constructor(
    private readonly api: ViewArCardRecordApproveService,
    private readonly cardRecordApi: ViewArCardRecordService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.loadDeptTree();
  }

  // ==================== Tìm kiếm + phân trang server-side ====================

  search(): void {
    this.pageIndex = 1;
    this.loadPage();
  }

  clearSearch(): void {
    this.keyword = '';
    this.deptNos = [];
    this.fromDate = null;
    this.toDate = null;
    this.approveStatus = 'PENDING';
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
    const status = this.approveStatus;
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .getPageList({
        keyword: this.keyword.trim(),
        deptNos: this.expandDeptSelection(this.deptNos).join(','),
        fromDate: this.formatYmd(this.fromDate),
        toDate: this.formatYmd(this.toDate),
        approveStatus: status,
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
            this.rows.set(res.data ?? []);
            this.recordsTotal.set(res.recordsTotal ?? 0);
          }
          this.loadedStatus.set(status);
          this.selectedRecordNos.set(new Set());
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

  // ==================== Chọn dòng - chỉ dòng chờ duyệt ('P') ====================

  isPending(row: ArCardRecordDto): boolean {
    return (row.insertBy || '').toUpperCase() === INSERT_BY_PENDING;
  }

  isRowSelected(recordNo: number): boolean {
    return this.selectedRecordNos().has(recordNo);
  }

  toggleRow(recordNo: number, checked: boolean): void {
    const next = new Set(this.selectedRecordNos());
    if (checked) next.add(recordNo);
    else next.delete(recordNo);
    this.selectedRecordNos.set(next);
  }

  get allPendingChecked(): boolean {
    const pending = this.rows().filter((r) => this.isPending(r));
    return pending.length > 0 && pending.every((r) => this.isRowSelected(r.recordNo));
  }

  toggleAll(checked: boolean): void {
    const next = new Set(this.selectedRecordNos());
    this.rows().filter((r) => this.isPending(r)).forEach((r) => {
      if (checked) next.add(r.recordNo);
      else next.delete(r.recordNo);
    });
    this.selectedRecordNos.set(next);
  }

  // ==================== Phê duyệt ====================

  approveSelected(): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    const recordNos = Array.from(this.selectedRecordNos());
    if (recordNos.length === 0) {
      this.message.warning(t('ar.viewArCardRecordApprove.alert.choose', 'Vui lòng chọn dữ liệu cần phê duyệt!'));
      return;
    }
    this.modal.confirm({
      nzTitle: t('ar.viewArCardRecordApprove.button.approve', 'Phê duyệt'),
      nzContent: t('ar.viewArCardRecordApprove.alert.confirm', 'Bạn có chắc chắn muốn phê duyệt các dữ liệu đã chọn?'),
      nzOnOk: () => this.runApprove(recordNos),
    });
  }

  private runApprove(recordNos: number[]): void {
    const t = (key: string, fallback: string) => this.i18n.t(key, fallback);
    this.approving.set(true);
    this.api.approve(recordNos).subscribe({
      next: (res) => {
        this.approving.set(false);
        if (res.success) {
          this.message.success(t('ar.viewArCardRecordApprove.message.success', 'Phê duyệt thành công!'));
          this.loadPage();
        } else {
          this.message.error(res.message || t('ar.viewArCardRecordApprove.message.fail', 'Phê duyệt thất bại!'));
        }
      },
      error: () => {
        this.approving.set(false);
        this.message.error(t('ar.viewArCardRecordApprove.message.fail', 'Phê duyệt thất bại!'));
      },
    });
  }

  // ==================== Cây phòng ban (giống ViewArCardRecordComponent) ====================

  private loadDeptTree(): void {
    this.cardRecordApi.getAuthorizedDepartments().subscribe({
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

  /** nz-tree-select không tự cascade xuống phòng ban con - tự mở rộng trước khi gửi lên backend. */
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
