import { CommonModule } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTreeNodeOptions } from 'ng-zorro-antd/core/tree';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzRadioModule } from 'ng-zorro-antd/radio';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTreeSelectModule } from 'ng-zorro-antd/tree-select';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { buildDeptTree } from '../shared/dept-tree.util';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { EmpPickerRow } from '../shared/emp-keyword-input/emp-keyword-input.model';
import { EmpKeywordInputService } from '../shared/emp-keyword-input/emp-keyword-input.service';
import { empIdCell } from '../shared/excel-export.util';
import { fromIsoDate, isoToDisplay, toIsoDate } from '../shared/iso-date.util';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { CodeItem, HrSpecialMatterDto, HrSpecialMatterSavePayload, TempEmpSearch } from './view-temp-emp-info-list.model';
import { ViewTempEmpInfoListService } from './view-temp-emp-info-list.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key messages*.properties dùng trong trang - tải trước 1 lần ở ngOnInit. */
const I18N_KEYS = [
  'common.search.empIdOrName', 'ar.addempshift.title.bydept', 'inct.salesman.classify', 'ess.empInfo.start_date',
  'ess.empInfo.end_date', 'ar.viewcycle.title.canNotOtDate', 'hrm.contract.content', 'ess.attendance.ot',
  'hrm.empinfo.UPDATED_BY', 'hrm.empinfo.UPDATE_DATE', 'ess.infoApply.Rank', 'ar.viewcycle.title.xuhao',
  'hr.enpinfo.title.EMP.EMPNUMBER', 'alert.pa.pasalarycanshu.xingming', 'common.selectAll', 'common.create',
  'common.search', 'common.clear', 'common.export', 'common.action', 'common.edit', 'common.delete', 'common.yes',
  'common.no', 'common.confirm', 'common.cancel', 'common.save', 'common.fromDate', 'common.toDate', 'common.noData',
  'common.totalRows', 'common.loadFail', 'common.saveFail', 'common.deleteFail',
  'alert.message.add_success', 'alert.message.update_success', 'alert.message.delete_success',
  'ar.alert.message.viewArAnnualStandard.choosedelete', 'hrm.alert.empinfo.Sure.delete',
  'tempEmp.addTitle', 'tempEmp.editTitle', 'tempEmp.validateEmp',
];

interface SpecialMatterForm {
  personId: string;
  specialNo: string;
  empId: string;
  localName: string;
  deptName: string;
  postGradeName: string;
  inforDisCode: string | null;
  startDate: Date | null;
  endDate: Date | null;
  otFlag: number;
  specialContent: string;
}

const emptyForm = (): SpecialMatterForm => ({
  personId: '', specialNo: '', empId: '', localName: '', deptName: '', postGradeName: '', inforDisCode: null,
  startDate: null, endDate: null, otFlag: 1, specialContent: '',
});

/**
 * Danh sách nhân viên nữ mang thai / thai sản / nuôi con nhỏ (HR_SPECIAL_MATTER) - bản Angular của
 * hrm/empinfo/viewTempEmpInfoList.jsp + addTempEmpInfoList.jsp + updateTempEmpInfo.jsp (dự án HTSV).
 * Giống bản gốc: khoảng ngày lọc theo ngày kết thúc, lọc bộ phận gồm cả bộ phận con, xóa nhiều dòng (xóa mềm).
 * Phần file đính kèm ở form thêm mới của bản gốc không được lưu xuống DB nên không chuyển sang.
 */
@Component({
  selector: 'app-view-temp-emp-info-list',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule, FormsModule, NzAlertModule, NzButtonModule, NzCardModule, NzDatePickerModule, NzInputModule,
    NzModalModule, NzRadioModule, NzSelectModule, NzTableModule, NzTreeSelectModule, TranslatePipe,
    EmpKeywordInputComponent,
  ],
  templateUrl: './view-temp-emp-info-list.component.html',
  styleUrl: './view-temp-emp-info-list.component.css',
})
export class ViewTempEmpInfoListComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;
  readonly displayDate = isoToDisplay;

  readonly deptNodes = signal<NzTreeNodeOptions[]>([]);
  readonly inforDisOptions = signal<CodeItem[]>([]);

  readonly rows = signal<HrSpecialMatterDto[]>([]);
  readonly total = signal(0);
  readonly loading = signal(false);
  readonly exporting = signal(false);
  readonly deleting = signal(false);
  readonly errorMessage = signal<string | null>(null);
  readonly checkedNos = signal<ReadonlySet<string>>(new Set());
  readonly allChecked = computed(() => this.rows().length > 0 && this.rows().every((r) => this.checkedNos().has(r.specialNo)));
  readonly someChecked = computed(() => !this.allChecked() && this.checkedNos().size > 0);

  pageIndex = 1;
  pageSize = 25;

  keyword = '';
  deptNo: string | null = null;
  inforDisCode: string | null = null;
  endDateFrom: Date | null = null;
  endDateTo: Date | null = null;
  /** Điều kiện của lần bấm Tìm kiếm gần nhất - chuyển trang / xuất Excel dùng đúng điều kiện này. */
  private applied: TempEmpSearch = this.currentSearch();

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  form: SpecialMatterForm = emptyForm();

  constructor(
    private readonly api: ViewTempEmpInfoListService,
    private readonly empApi: EmpKeywordInputService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
    private readonly modal: NzModalService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    this.empApi.getDepartments().subscribe((list) => this.deptNodes.set(buildDeptTree(list ?? [])));
    this.api.getInforDisCodes().subscribe({
      next: (list) => this.inforDisOptions.set(list ?? []),
      error: () => this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!')),
    });
  }

  // ==================== Tìm kiếm ====================

  search(): void {
    this.applied = this.currentSearch();
    this.pageIndex = 1;
    this.loadPage();
  }

  clearSearch(): void {
    this.keyword = '';
    this.deptNo = null;
    this.inforDisCode = null;
    this.endDateFrom = null;
    this.endDateTo = null;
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

  private currentSearch(): TempEmpSearch {
    return {
      keyword: this.keyword.trim() || null,
      deptNo: this.deptNo,
      inforDisCode: this.inforDisCode,
      endDateFrom: toIsoDate(this.endDateFrom),
      endDateTo: toIsoDate(this.endDateTo),
    };
  }

  private loadPage(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.checkedNos.set(new Set());
    this.api.getPage(this.applied, (this.pageIndex - 1) * this.pageSize, this.pageSize).subscribe({
      next: (res) => {
        this.loading.set(false);
        this.rows.set(res.data ?? []);
        this.total.set(res.recordsFiltered ?? 0);
        // Xóa hết dòng của trang cuối -> lùi về trang còn dữ liệu
        if (!res.data?.length && this.pageIndex > 1 && res.recordsFiltered > 0) {
          this.pageIndex = Math.ceil(res.recordsFiltered / this.pageSize);
          this.loadPage();
        }
      },
      error: () => {
        this.loading.set(false);
        this.rows.set([]);
        this.total.set(0);
        this.errorMessage.set(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  // ==================== Chọn dòng / Xóa ====================

  trackRow(_: number, row: HrSpecialMatterDto): string {
    return row.specialNo;
  }

  toggleRow(row: HrSpecialMatterDto, checked: boolean): void {
    const next = new Set(this.checkedNos());
    if (checked) next.add(row.specialNo);
    else next.delete(row.specialNo);
    this.checkedNos.set(next);
  }

  toggleAll(checked: boolean): void {
    this.checkedNos.set(new Set(checked ? this.rows().map((r) => r.specialNo) : []));
  }

  deleteChecked(): void {
    const nos = [...this.checkedNos()];
    if (nos.length === 0) {
      this.message.warning(
        this.i18n.t('ar.alert.message.viewArAnnualStandard.choosedelete', 'Xin chọn thông tin trước khi xóa!'));
      return;
    }
    this.modal.confirm({
      nzTitle: this.i18n.t('hrm.alert.empinfo.Sure.delete', 'Đồng ý Xóa không?'),
      nzOkText: this.i18n.t('common.delete', 'Xóa'),
      nzOkDanger: true,
      nzCancelText: this.i18n.t('common.cancel', 'Hủy'),
      nzOnOk: () => this.doDelete(nos),
    });
  }

  private doDelete(nos: string[]): void {
    this.deleting.set(true);
    this.api.delete(nos).subscribe({
      next: () => {
        this.deleting.set(false);
        this.message.success(this.i18n.t('alert.message.delete_success', 'Xóa thành công!'));
        this.loadPage();
      },
      error: () => {
        this.deleting.set(false);
        this.message.error(this.i18n.t('common.deleteFail', 'Xóa thất bại!'));
      },
    });
  }

  // ==================== Thêm mới / Sửa ====================

  openAdd(): void {
    this.isNew.set(true);
    this.form = emptyForm();
    this.modalVisible.set(true);
  }

  openEdit(row: HrSpecialMatterDto): void {
    this.isNew.set(false);
    this.form = {
      personId: row.personId,
      specialNo: row.specialNo,
      empId: row.empId,
      localName: row.localName,
      deptName: row.deptName ?? '',
      postGradeName: row.postGradeName ?? '',
      inforDisCode: row.inforDisCode,
      startDate: fromIsoDate(row.startDate),
      endDate: fromIsoDate(row.endDate),
      otFlag: row.otFlag ?? 1,
      specialContent: row.specialContent ?? '',
    };
    this.modalVisible.set(true);
  }

  /** Gõ lại ô mã NV sau khi đã chọn -> bỏ nhân viên đã chọn, tránh lưu nhầm người. */
  onEmpKeywordChange(value: string): void {
    if (value === this.form.empId) return;
    this.form = { ...this.form, empId: value, personId: '', localName: '', deptName: '', postGradeName: '' };
  }

  onEmpPicked(emp: EmpPickerRow): void {
    this.form = {
      ...this.form,
      personId: emp.personId,
      empId: emp.empId,
      localName: emp.localName,
      deptName: emp.deptName,
      postGradeName: emp.positionName,
    };
  }

  save(): void {
    const f = this.form;
    if (!f.personId) {
      this.message.error(this.i18n.t('tempEmp.validateEmp', 'Vui lòng chọn nhân viên!'));
      return;
    }
    const payload: HrSpecialMatterSavePayload = {
      personId: f.personId,
      inforDisCode: f.inforDisCode,
      startDate: toIsoDate(f.startDate),
      endDate: toIsoDate(f.endDate),
      otFlag: f.otFlag,
      specialContent: f.specialContent.trim() || null,
    };
    const isNew = this.isNew();
    this.saving.set(true);
    const request = isNew ? this.api.insert(payload) : this.api.update({ ...payload, specialNo: f.specialNo });
    request.subscribe({
      next: () => {
        this.saving.set(false);
        this.modalVisible.set(false);
        this.message.success(isNew
          ? this.i18n.t('alert.message.add_success', 'Thêm thành công!')
          : this.i18n.t('alert.message.update_success', 'Sửa thành công!'));
        this.loadPage();
      },
      error: () => {
        this.saving.set(false);
        this.message.error(this.i18n.t('common.saveFail', 'Lưu thất bại!'));
      },
    });
  }

  // ==================== Xuất Excel ====================

  otText(flag: number | null): string {
    return flag === 1 ? this.i18n.t('common.yes', 'Có') : this.i18n.t('common.no', 'Không');
  }

  /** Xuất toàn bộ kết quả của điều kiện đang tìm (không chỉ trang hiện tại). */
  exportExcel(): void {
    if (this.total() === 0) {
      this.message.warning(this.i18n.t('common.noData', 'Không có dữ liệu'));
      return;
    }
    this.exporting.set(true);
    this.api.getPage(this.applied, 0, this.total()).subscribe({
      next: (res) => {
        this.exporting.set(false);
        this.writeXlsx(res.data ?? []);
      },
      error: () => {
        this.exporting.set(false);
        this.message.error(this.i18n.t('common.loadFail', 'Tải dữ liệu thất bại!'));
      },
    });
  }

  private writeXlsx(list: HrSpecialMatterDto[]): void {
    const headers = [
      this.i18n.t('ar.viewcycle.title.xuhao', 'STT'),
      this.i18n.t('hr.enpinfo.title.EMP.EMPNUMBER', 'Mã nhân viên'),
      this.i18n.t('alert.pa.pasalarycanshu.xingming', 'Họ tên'),
      this.i18n.t('ar.addempshift.title.bydept', 'Phòng ban'),
      this.i18n.t('ess.infoApply.Rank', 'Chức vụ'),
      this.i18n.t('inct.salesman.classify', 'Phân loại'),
      this.i18n.t('ess.empInfo.start_date', 'Ngày bắt đầu'),
      this.i18n.t('ess.empInfo.end_date', 'Ngày kết thúc'),
      this.i18n.t('ar.viewcycle.title.canNotOtDate', 'Ngày bắt đầu không tăng ca'),
      this.i18n.t('hrm.contract.content', 'Nội dung'),
      this.i18n.t('ess.attendance.ot', 'Tăng ca'),
      this.i18n.t('hrm.empinfo.UPDATED_BY', 'Người thay đổi'),
      this.i18n.t('hrm.empinfo.UPDATE_DATE', 'Thời gian thay đổi'),
    ];
    const data = list.map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.postGradeName, r.inforDisName, isoToDisplay(r.startDate),
      isoToDisplay(r.endDate), isoToDisplay(r.noOtDate), r.specialContent, this.otText(r.otFlag), r.updatedByName,
      isoToDisplay(r.updateDate),
    ]);
    const sheet = XLSX.utils.aoa_to_sheet([headers, ...data]);
    sheet['!cols'] = [6, 12, 24, 26, 16, 18, 13, 13, 20, 40, 10, 22, 20].map((wch) => ({ wch }));
    const book = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(book, sheet, 'Sheet1');
    XLSX.writeFile(book, 'TempEmpInfoList.xlsx');
  }
}
