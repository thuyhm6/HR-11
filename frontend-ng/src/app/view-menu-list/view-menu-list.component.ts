import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import { NzTreeNodeOptions } from 'ng-zorro-antd/tree';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { Observable, forkJoin, map } from 'rxjs';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { MenuSavePayload, SyMenuDto } from './view-menu-list.model';
import { ViewMenuListService } from './view-menu-list.service';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';

/** Các key message.properties dùng trong trang này - đều đã có sẵn (sys.basic.viewMenuList.* dành
 *  riêng cho trang này, cộng các key chung), tải trước 1 lần ở ngOnInit (xem I18nService). */
const I18N_KEYS = [
  'common.stt', 'common.action', 'common.status', 'common.active', 'common.inactive',
  'common.search', 'common.clearFilter', 'common.addNew', 'common.exportExcel',
  'common.save', 'common.close', 'common.delete', 'common.edit', 'common.confirm', 'common.cancel',
  'common.noData', 'common.totalRows', 'common.loadFail', 'common.saveSuccess', 'common.saveFail',
  'common.deleteSuccess', 'common.deleteFail', 'common.selectAll',
  'sys.basic.viewMenuList.search.keyword', 'sys.basic.viewMenuList.search.keyword.placeholder',
  'sys.basic.viewMenuList.col.menuCode', 'sys.basic.viewMenuList.col.nameVi', 'sys.basic.viewMenuList.col.nameEn',
  'sys.basic.viewMenuList.col.parentMenu', 'sys.basic.viewMenuList.col.url', 'sys.basic.viewMenuList.col.orderNo',
  'sys.basic.viewMenuList.label.menuCode', 'sys.basic.viewMenuList.label.parentMenuCode',
  'sys.basic.viewMenuList.label.parentMenuCode.placeholder', 'sys.basic.viewMenuList.label.nameVi',
  'sys.basic.viewMenuList.label.nameEn', 'sys.basic.viewMenuList.label.nameZh', 'sys.basic.viewMenuList.label.nameKo',
  'sys.basic.viewMenuList.label.url', 'sys.basic.viewMenuList.label.icon', 'sys.basic.viewMenuList.label.depth',
  'sys.basic.viewMenuList.label.orderNo', 'sys.basic.viewMenuList.label.activity',
  'sys.basic.viewMenuList.msg.addTitle', 'sys.basic.viewMenuList.msg.editTitle',
  'sys.basic.viewMenuList.msg.confirmDelete',
];

interface MenuForm {
  menuNo: string | null;
  menuParentNo: string | null;
  menuCode: string;
  menuImg: string;
  menuUrl: string;
  depth: number;
  orderNo: number;
  activity: boolean;
  nameVi: string;
  nameEn: string;
  nameZh: string;
  nameKo: string;
}

const EMPTY_FORM: MenuForm = {
  menuNo: null, menuParentNo: null, menuCode: '', menuImg: '', menuUrl: '', depth: 0, orderNo: 0, activity: true,
  nameVi: '', nameEn: '', nameZh: '', nameKo: '',
};

/**
 * Bản Angular của sys/menu/viewMenuList.html (Thymeleaf + jQuery DataTables) - quản lý
 * menu hệ thống (bảng sy_menu). Gọi lại nguyên API JSON đã có sẵn ở SyMenuController (xem
 * ViewMenuListService) - không đổi backend. Dùng nz-table (phân trang client-side, đúng hành vi
 * DataTables gốc: BE trả toàn bộ danh sách theo bộ lọc, không phân trang server, tham khảo
 * AddressInfoComponent) thay cho jQuery DataTables; nz-modal thay modal Bootstrap. Endpoint export cũ
 * (GET /sys/api/menu/export) thực chất xuất file .csv (đặt sai tên .csv dù Content-Type
 * octet-stream) nên không dùng lại - xuất excel làm client-side bằng thư viện xlsx (SheetJS) để đúng
 * định dạng .xlsx thật (xem CLAUDE.md), giống AddressInfoComponent.
 */
@Component({
  selector: 'app-view-menu-list',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzInputNumberModule,
    NzCheckboxModule,
    NzButtonModule,
    NzModalModule,
    NzTagModule,
    NzAlertModule,
    NzTreeSelectModule,
    TranslatePipe,
  ],
  templateUrl: './view-menu-list.component.html',
  styleUrl: './view-menu-list.component.css',
})
export class ViewMenuListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<SyMenuDto[]>([]);
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);

  searchKeyword = '';
  /** Điều kiện lọc "Menu cha": hiển thị toàn bộ menu con (mọi cấp) của menu được chọn. */
  searchParentNo: string | null = null;
  /** Cây menu cha cho ô lọc - dựng từ toàn bộ menu, không loại trừ nhánh nào. */
  readonly filterParentNodes = signal<NzTreeNodeOptions[]>([]);

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  readonly modalTitle = computed(() =>
    this.isNew()
      ? this.i18n.t('sys.basic.viewMenuList.msg.addTitle', 'Thêm mới Menu')
      : this.i18n.t('sys.basic.viewMenuList.msg.editTitle', 'Cập nhật Menu'),
  );
  form: MenuForm = { ...EMPTY_FORM };

  /** Toàn bộ menu (không lọc theo keyword) - nguồn dựng cây chọn Parent Menu trong modal. */
  private allMenus: SyMenuDto[] = [];
  readonly parentMenuNodes = signal<NzTreeNodeOptions[]>([]);

  readonly deleteVisible = signal(false);
  readonly deleting = signal(false);
  private deleteTarget: SyMenuDto | null = null;

  constructor(
    private readonly api: ViewMenuListService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.search();
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    // Keyword vẫn lọc ở backend như cũ; cần thêm toàn bộ menu (keyword rỗng) để dựng cây lọc "Menu cha"
    // và tính nhánh con. Keyword rỗng thì 1 lần gọi dùng được cho cả hai.
    const keyword = this.searchKeyword;
    const request$: Observable<[SyMenuDto[], SyMenuDto[]]> = keyword
      ? forkJoin([this.api.list(keyword), this.api.list('')])
      : this.api.list('').pipe(map((all): [SyMenuDto[], SyMenuDto[]] => [all, all]));
    request$.subscribe({
      next: ([rows, all]) => {
        this.allMenus = all ?? [];
        this.filterParentNodes.set(this.buildParentMenuTree(this.allMenus, null));
        this.rows.set(this.filterByParent(rows ?? []));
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
    this.searchKeyword = '';
    this.searchParentNo = null;
    this.search();
  }

  /** Giữ lại các menu thuộc nhánh con (mọi cấp) của menu cha đang chọn; chưa chọn thì trả nguyên danh sách. */
  private filterByParent(rows: SyMenuDto[]): SyMenuDto[] {
    const parentNo = this.searchParentNo;
    if (!parentNo) return rows;
    const childrenOf = new Map<string, string[]>();
    this.allMenus.forEach((m) => {
      if (!m.menuParentNo) return;
      const arr = childrenOf.get(m.menuParentNo) ?? [];
      arr.push(m.menuNo);
      childrenOf.set(m.menuParentNo, arr);
    });
    const descendants = new Set<string>();
    const stack = [...(childrenOf.get(parentNo) ?? [])];
    while (stack.length) {
      const no = stack.pop()!;
      if (descendants.has(no)) continue;
      descendants.add(no);
      stack.push(...(childrenOf.get(no) ?? []));
    }
    return rows.filter((r) => descendants.has(r.menuNo));
  }

  // ==================== Modal Thêm mới / Cập nhật ====================

  openAddModal(): void {
    this.isNew.set(true);
    this.form = { ...EMPTY_FORM };
    this.loadParentMenuTree(null);
    this.modalVisible.set(true);
  }

  openEditModal(row: SyMenuDto): void {
    this.isNew.set(false);
    this.form = {
      menuNo: row.menuNo,
      menuParentNo: row.menuParentNo || null,
      menuCode: row.menuCode || '',
      menuImg: row.menuImg || '',
      menuUrl: row.menuUrl || '',
      depth: row.depth ?? 0,
      orderNo: row.orderNo ?? 0,
      activity: row.activity === 1,
      nameVi: row.nameVi || '',
      nameEn: row.nameEn || '',
      nameZh: row.nameZh || '',
      nameKo: row.nameKo || '',
    };
    this.loadParentMenuTree(row.menuNo);
    this.modalVisible.set(true);
  }

  /** Khi chọn Parent Menu thì tự gợi ý Depth = depth của menu cha + 1 (bỏ chọn = gốc, depth 0). */
  onParentMenuChange(parentNo: string | null): void {
    const parent = parentNo ? this.allMenus.find((m) => m.menuNo === parentNo) : null;
    this.form.depth = parent ? (parent.depth ?? 0) + 1 : 0;
  }

  /** Lấy toàn bộ menu qua API list có sẵn (keyword rỗng - không phụ thuộc bộ lọc đang tìm kiếm trên
   *  bảng) rồi dựng cây menu cha cho nz-tree-select. */
  private loadParentMenuTree(editingMenuNo: string | null): void {
    this.api.list('').subscribe({
      next: (list) => {
        this.allMenus = list ?? [];
        this.parentMenuNodes.set(this.buildParentMenuTree(this.allMenus, editingMenuNo));
      },
      error: () => {
        this.allMenus = [];
        this.parentMenuNodes.set([]);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  /**
   * Dựng cây chỉ gồm các "menu cha": menu đang có menu con hoặc không có URL (menu nhóm). Khi sửa,
   * loại chính menu đang sửa cùng toàn bộ nhánh con của nó để tránh tạo vòng lặp cha-con.
   */
  private buildParentMenuTree(list: SyMenuDto[], editingMenuNo: string | null): NzTreeNodeOptions[] {
    const childrenOf = new Map<string, SyMenuDto[]>();
    list.forEach((m) => {
      if (!m.menuParentNo) return;
      const arr = childrenOf.get(m.menuParentNo) ?? [];
      arr.push(m);
      childrenOf.set(m.menuParentNo, arr);
    });

    const excluded = new Set<string>();
    if (editingMenuNo) {
      const stack = [editingMenuNo];
      while (stack.length) {
        const no = stack.pop()!;
        excluded.add(no);
        (childrenOf.get(no) ?? []).forEach((c) => stack.push(c.menuNo));
      }
    }

    const isParentMenu = (m: SyMenuDto) => childrenOf.has(m.menuNo) || !m.menuUrl;
    const byOrder = (a: SyMenuDto, b: SyMenuDto) => (a.orderNo ?? 0) - (b.orderNo ?? 0);
    const menuNos = new Set(list.map((m) => m.menuNo));

    const toNode = (m: SyMenuDto): NzTreeNodeOptions => {
      const children = (childrenOf.get(m.menuNo) ?? [])
        .filter((c) => !excluded.has(c.menuNo) && isParentMenu(c))
        .sort(byOrder)
        .map(toNode);
      return {
        title: `${m.menuCode} - ${m.nameVi ?? ''}`,
        key: m.menuNo,
        children,
        isLeaf: children.length === 0,
      };
    };

    return list
      .filter((m) => !m.menuParentNo || !menuNos.has(m.menuParentNo))
      .filter((m) => !excluded.has(m.menuNo) && isParentMenu(m))
      .sort(byOrder)
      .map(toNode);
  }

  closeModal(): void {
    this.modalVisible.set(false);
  }

  saveForm(): void {
    if (!this.form.menuCode || !this.form.nameVi) {
      this.message.warning(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      return;
    }
    const payload: MenuSavePayload = {
      menuNo: this.form.menuNo,
      menuParentNo: this.form.menuParentNo || null,
      menuCode: this.form.menuCode,
      menuImg: this.form.menuImg || null,
      menuUrl: this.form.menuUrl || null,
      depth: this.form.depth,
      orderNo: this.form.orderNo,
      activity: this.form.activity ? 1 : 0,
      nameVi: this.form.nameVi,
      nameEn: this.form.nameEn || null,
      nameZh: this.form.nameZh || null,
      nameKo: this.form.nameKo || null,
    };
    this.saving.set(true);
    this.api.save(payload).subscribe({
      next: (res) => {
        this.saving.set(false);
        if (res.success) {
          this.modalVisible.set(false);
          this.message.success(res.message || this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
          this.search();
        } else {
          this.message.error(res.message || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
        }
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  // ==================== Xóa ====================

  openDeleteConfirm(row: SyMenuDto): void {
    this.deleteTarget = row;
    this.deleteVisible.set(true);
  }

  closeDeleteConfirm(): void {
    this.deleteVisible.set(false);
  }

  get deleteTargetName(): string {
    return this.deleteTarget ? `${this.deleteTarget.menuCode} - ${this.deleteTarget.nameVi ?? ''}` : '';
  }

  confirmDelete(): void {
    if (!this.deleteTarget?.menuNo) return;
    this.deleting.set(true);
    this.api.delete(this.deleteTarget.menuNo).subscribe({
      next: (res) => {
        this.deleting.set(false);
        this.deleteVisible.set(false);
        if (res.success) {
          this.message.success(res.message || this.i18n.t('common.deleteSuccess', 'Xóa thành công!'));
          this.search();
        } else {
          this.message.error(res.message || this.i18n.t('common.deleteFail', 'Xóa thất bại!'));
        }
      },
      error: () => {
        this.deleting.set(false);
        this.deleteVisible.set(false);
        this.message.error(this.i18n.t('common.deleteFail', 'Xóa thất bại!'));
      },
    });
  }

  // ==================== Xuất Excel ====================

  /** Xuất excel client-side (endpoint /sys/api/menu/export cũ thực chất trả .csv nên không dùng lại -
   *  xem giải thích ở đầu file) - dùng thư viện xlsx (SheetJS) để tạo đúng file .xlsx nhị phân. */
  exportExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('sys.basic.viewMenuList.col.menuCode', 'Menu Code'),
      this.i18n.t('sys.basic.viewMenuList.col.nameVi', 'Tên TV'),
      this.i18n.t('sys.basic.viewMenuList.col.nameEn', 'Tên TA'),
      this.i18n.t('sys.basic.viewMenuList.col.parentMenu', 'Menu Cha'),
      this.i18n.t('sys.basic.viewMenuList.col.url', 'URL'),
      this.i18n.t('sys.basic.viewMenuList.col.orderNo', 'Thứ tự'),
      this.i18n.t('common.status', 'Trạng thái'),
    ];
    const activeText = this.i18n.t('common.active', 'Hoạt động');
    const inactiveText = this.i18n.t('common.inactive', 'Không hoạt động');
    const dataRows = this.rows().map((r, i) => [
      i + 1, r.menuCode, r.nameVi, r.nameEn, r.parentMenuName, r.menuUrl, r.orderNo,
      r.activity === 1 ? activeText : inactiveText,
    ]);

    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'DanhSach');
    XLSX.writeFile(workbook, 'menu_list.xlsx');
  }
}
