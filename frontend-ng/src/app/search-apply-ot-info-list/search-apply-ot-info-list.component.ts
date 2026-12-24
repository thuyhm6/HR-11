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
import { NzAlertModule } from 'ng-zorro-antd/alert';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { AuthDeptNode, CodeItem, ItemOption, SearchApplyOtRow, ShiftOption } from './search-apply-ot-info-list.model';
import { SearchApplyOtInfoListService } from './search-apply-ot-info-list.service';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key message.properties dùng trong trang này - tải trước 1 lần ở ngOnInit (xem I18nService). */
const I18N_KEYS = [
  'common.search.empIdOrName', 'common.placeholder.enterEmpId', 'common.deptName', 'common.select',
  'common.fromDate', 'common.toDate', 'attSearch.empGroup', 'attSearch.shiftType', 'applyOt.otType',
  'attSearch.all', 'common.search', 'common.clearFilter', 'common.exportExcel', 'common.stt',
  'attSearch.workDate', 'attSearch.dateTypeReal', 'common.empId', 'common.empName', 'attSearch.position',
  'essOt.otStart2', 'essOt.otEnd2', 'attSearch.quantity', 'attSearch.unit', 'common.status',
  'common.totalRows', 'common.loadFail',
  'mep.msg.loadDeptFailed',
];

/**
 * Bản Angular của ar/attendanceMintenance/viewSearchApplyOtInfoList.html (Thymeleaf + DataTables),
 * gọi lại nguyên các API JSON đã có sẵn (xem SearchApplyOtInfoListService) - không đổi backend. Dùng
 * nz-table (phân trang client-side, giống hệt hành vi DataTables gốc: BE trả toàn bộ danh sách theo
 * bộ lọc, không phân trang server) thay cho DataTables; nz-tree-select thay widget cây phòng ban tự
 * viết (DeptTree.js) - kiến trúc bám sát attendance-search.component.ts (cùng dùng chung
 * ArAttendanceSearchDto/endpoint gốc /api/attendanceSearch, chỉ khác /list và /otList). Xuất excel
 * làm client-side (không có endpoint export riêng ở backend - bản gốc cũng xuất client-side qua
 * DataTables Buttons).
 */
@Component({
  selector: 'app-search-apply-ot-info-list',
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
    NzAlertModule,
    TranslatePipe,
  ],
  templateUrl: './search-apply-ot-info-list.component.html',
  styleUrl: './search-apply-ot-info-list.component.css',
})
export class SearchApplyOtInfoListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<SearchApplyOtRow[]>([]);
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly deptTreeErrorMessage = signal<string | null>(null);

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly postFamilyOptions = signal<CodeItem[]>([]);
  readonly shiftOptions = signal<ShiftOption[]>([]);
  readonly itemOptions = signal<ItemOption[]>([]);

  /** id -> danh sách id con trực tiếp - dùng để mở rộng lựa chọn cây phòng ban khi tra cứu (xem search()). */
  private deptChildrenMap = new Map<string, string[]>();

  keyword = '';
  deptNos: string[] = [];
  fromDate: Date | null = null;
  toDate: Date | null = null;
  postFamily: string | null = null;
  shiftNo: string | null = null;
  itemNo: string | null = null;

  constructor(
    private readonly api: SearchApplyOtInfoListService,
    private readonly i18n: I18nService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.loadDeptTree();
    this.loadCodeOptions();
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .getList({
        keyword: this.keyword,
        deptNos: this.expandDeptSelection(this.deptNos).join(','),
        fromDate: this.formatYmd(this.fromDate),
        toDate: this.formatYmd(this.toDate),
        postFamily: this.postFamily ?? '',
        shiftNo: this.shiftNo ?? '',
        itemNo: this.itemNo ?? '',
      })
      .subscribe({
        next: (rows) => {
          this.rows.set(rows ?? []);
          this.loading.set(false);
        },
        error: () => {
          this.errorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
          this.rows.set([]);
          this.loading.set(false);
        },
      });
  }

  clearSearch(): void {
    this.keyword = '';
    this.deptNos = [];
    this.fromDate = null;
    this.toDate = null;
    this.postFamily = null;
    this.shiftNo = null;
    this.itemNo = null;
    this.search();
  }

  /** Xuất excel client-side (giống bản gốc DataTables Buttons, không có endpoint export riêng ở
   *  backend) - dùng thư viện xlsx (SheetJS) để tạo đúng file .xlsx nhị phân. */
  exportExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('attSearch.workDate', 'Ngày công'),
      this.i18n.t('attSearch.dateTypeReal', 'Loại ngày công'),
      this.i18n.t('common.empId', 'Mã nhân viên'),
      this.i18n.t('common.empName', 'Tên nhân viên'),
      this.i18n.t('common.deptName', 'Phòng ban'),
      this.i18n.t('attSearch.position', 'Chức vụ'),
      this.i18n.t('attSearch.empGroup', 'Nhóm nhân viên'),
      this.i18n.t('attSearch.shiftType', 'Ca làm việc'),
      this.i18n.t('applyOt.otType', 'Loại tăng ca'),
      this.i18n.t('essOt.otStart2', 'Bắt đầu'),
      this.i18n.t('essOt.otEnd2', 'Kết thúc'),
      this.i18n.t('attSearch.quantity', 'Số lượng'),
      this.i18n.t('attSearch.unit', 'Đơn vị'),
      this.i18n.t('common.status', 'Trạng thái'),
    ];
    const dataRows = this.rows().map((r, i) => [
      i + 1, r.arDateStr, r.dateTypeRealName, empIdCell(r.empId), r.localName, r.deptName, r.postGradeName,
      r.postFamilyName, r.shiftName, r.itemName, r.fromTime, r.toTime, r.quantity, r.unit,
      r.statusName,
    ]);

    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'TraCuuDangKyTangCa');
    XLSX.writeFile(workbook, 'search_apply_ot_info_list.xlsx');
  }

  private formatYmd(d: Date | null): string {
    return d ? formatDate(d, 'yyyy-MM-dd', 'vi') : '';
  }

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

  /** nz-tree-select chỉ trả về key của node được tick trực tiếp - KHÔNG tự cascade xuống phòng ban
   *  con như widget DeptTree.js gốc. Backend lọc theo deptNos IN (...) đúng từng mã, nên nếu không mở
   *  rộng thủ công ở đây, chọn 1 phòng ban cha sẽ bỏ sót toàn bộ nhân viên ở các phòng ban con. */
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

  private loadCodeOptions(): void {
    this.api.getCodeList('14015812').subscribe((list) => this.postFamilyOptions.set(list ?? []));
    this.api.getShiftOptions().subscribe((list) => this.shiftOptions.set(list ?? []));
    this.api.getItemOptions().subscribe((list) => this.itemOptions.set(list ?? []));
  }
}
