import { CommonModule, formatDate } from '@angular/common';
import { Component, OnInit, computed, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzAutocompleteModule } from 'ng-zorro-antd/auto-complete';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzTableModule } from 'ng-zorro-antd/table';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';
import { fromIsoDate, isoToDisplay, toIsoDate } from '../shared/iso-date.util';
import { RowSelection } from '../shared/row-selection';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmployeeOption, HrComplianceDto } from './compliance-info.model';
import { ComplianceInfoService } from './compliance-info.service';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Dùng lại key của trang Kỷ luật (hrm.empinfo.punish.*) cho các nhãn chung, chỉ thêm key riêng hrm.empinfo.compliance.*. */
const I18N_KEYS = [
  'common.search.empIdOrName', 'empSearch.placeholder.keyword',
  'common.stt', 'common.empId', 'common.empName', 'common.deptName', 'common.year', 'common.addNew',
  'common.delete', 'common.save', 'common.close', 'common.confirm', 'common.cancel', 'evsParam.js.selectRow',
  'common.saveSuccess', 'common.saveFail', 'common.deleteSuccess', 'common.deleteFail',
  'common.loadFail', 'common.noData', 'common.totalRows', 'hrSearch.grade',
  'essDept.search', 'essDept.clearFilter', 'essDept.exportExcel', 'hrm.empinfo.workexp.selectEmp',
  'hrm.empinfo.punish.employee', 'hrm.empinfo.punish.remarks', 'hrm.empinfo.punish.confirmDelete',
  'hrm.empinfo.compliance.addTitle', 'hrm.empinfo.compliance.editTitle', 'hrm.empinfo.compliance.content',
  'hrm.empinfo.compliance.signedDate', 'hrm.empinfo.compliance.required',
];

interface ComplianceForm {
  complianceNo: number | null;
  personId: string;
  signedDate: Date | null;
  complianceContent: string;
  remarks: string;
}

const EMPTY_FORM: ComplianceForm = {
  complianceNo: null, personId: '', signedDate: null, complianceContent: '', remarks: '',
};

/**
 * Trang Cam kết tuân thủ (menu /hrm/empinfo/ComplianceSearch) - bảng HR_COMPLIANCE, tạo bằng
 * sql/create_hr_compliance.sql. Bố cục và thao tác giống các trang tra cứu thông tin nhân sự khác: bấm dòng để sửa,
 * tick dòng rồi bấm Xóa. Tiền tố id/class: "cpi".
 */
@Component({
  selector: 'app-compliance-info',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    CommonModule,
    FormsModule,
    EmpKeywordInputComponent,
    NzAlertModule,
    NzAutocompleteModule,
    NzButtonModule,
    NzCardModule,
    NzDatePickerModule,
    NzInputModule,
    NzModalModule,
    NzTableModule,
    TranslatePipe,
  ],
  templateUrl: './compliance-info.component.html',
  styleUrl: './compliance-info.component.css',
})
export class ComplianceInfoComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<HrComplianceDto[]>([]);
  readonly loading = signal(false);
  readonly errorMessage = signal<string | null>(null);
  pageIndex = 1;
  pageSize = 25;

  searchKeyword = '';
  searchContent = '';
  searchYear: Date | null = null;

  readonly modalVisible = signal(false);
  readonly saving = signal(false);
  readonly isNew = signal(true);
  readonly modalTitle = computed(() =>
    this.isNew()
      ? this.i18n.t('hrm.empinfo.compliance.addTitle', 'Thêm mới cam kết tuân thủ')
      : this.i18n.t('hrm.empinfo.compliance.editTitle', 'Cập nhật cam kết tuân thủ'),
  );
  form: ComplianceForm = { ...EMPTY_FORM };

  empKeyword = '';
  readonly empOptions = signal<EmployeeOption[]>([]);
  private empSearchTimer?: ReturnType<typeof setTimeout>;

  readonly deleteVisible = signal(false);
  readonly deleting = signal(false);
  /** Các dòng đã tick - dùng cho nút Xóa. */
  readonly selection = new RowSelection<HrComplianceDto>((r) => r.complianceNo);

  constructor(
    private readonly api: ComplianceInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .search({
        keyword: this.searchKeyword.trim(),
        complianceContent: this.searchContent.trim(),
        year: this.searchYear ? String(this.searchYear.getFullYear()) : '',
      })
      .subscribe({
        next: (rows) => {
          this.rows.set(rows ?? []);
          this.selection.clear();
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
    this.pageIndex = 1;
    this.searchKeyword = '';
    this.searchContent = '';
    this.searchYear = null;
    this.search();
  }

  // ==================== Modal Thêm mới / Cập nhật ====================

  openAddModal(): void {
    this.isNew.set(true);
    this.form = { ...EMPTY_FORM, signedDate: new Date() };
    this.empKeyword = '';
    this.empOptions.set([]);
    this.modalVisible.set(true);
  }

  openEditModal(row: HrComplianceDto): void {
    this.isNew.set(false);
    this.form = {
      complianceNo: row.complianceNo,
      personId: row.personId,
      signedDate: fromIsoDate(row.signedDate),
      complianceContent: row.complianceContent,
      remarks: row.remarks ?? '',
    };
    this.empKeyword = `${row.empId} - ${row.localName}`;
    this.empOptions.set([]);
    this.modalVisible.set(true);
  }

  closeModal(): void {
    this.modalVisible.set(false);
  }

  /** nz-autocomplete trả về chính option khi chọn, trả về chuỗi khi gõ. */
  onEmpKeywordChange(value: string | EmployeeOption): void {
    if (typeof value !== 'string') {
      this.form.personId = value.personId;
      this.empKeyword = `${value.empId} - ${value.localName}`;
      this.empOptions.set([]);
      return;
    }
    this.empKeyword = value;
    this.form.personId = '';
    if (this.empSearchTimer) clearTimeout(this.empSearchTimer);
    const keyword = value.trim();
    if (!keyword) {
      this.empOptions.set([]);
      return;
    }
    this.empSearchTimer = setTimeout(() => {
      this.api.searchEmployees(keyword).subscribe({
        next: (list) => this.empOptions.set(list ?? []),
        error: () => this.empOptions.set([]),
      });
    }, 300);
  }

  saveForm(): void {
    const signedDate = toIsoDate(this.form.signedDate);
    const complianceContent = this.form.complianceContent.trim();
    if (!this.form.personId || !complianceContent || !signedDate) {
      this.message.warning(
        this.i18n.t('hrm.empinfo.compliance.required', 'Vui lòng điền đủ: Nhân viên, Ngày xác nhận, Nội dung cam kết'),
      );
      return;
    }
    this.saving.set(true);
    this.api
      .save({
        complianceNo: this.form.complianceNo,
        personId: this.form.personId,
        complianceContent,
        signedDate,
        remarks: this.form.remarks,
      })
      .subscribe({
        next: () => {
          this.saving.set(false);
          this.modalVisible.set(false);
          this.message.success(this.i18n.t('common.saveSuccess', 'Lưu thành công!'));
          this.search();
        },
        error: (err) => {
          this.saving.set(false);
          this.message.error(err?.error?.error || this.i18n.t('common.saveFail', 'Lưu thất bại!'));
        },
      });
  }

  // ==================== Xóa ====================

  openDeleteConfirm(): void {
    if (!this.selection.count()) {
      this.message.warning(this.i18n.t('evsParam.js.selectRow', 'Vui lòng chọn ít nhất một dòng để xóa.'));
      return;
    }
    this.deleteVisible.set(true);
  }

  closeDeleteConfirm(): void {
    this.deleteVisible.set(false);
  }

  confirmDelete(): void {
    const total = this.selection.count();
    this.deleting.set(true);
    this.selection.deleteAll((id) => this.api.delete(id)).subscribe((failed) => {
      this.deleting.set(false);
      this.deleteVisible.set(false);
      if (failed) {
        this.message.error(`${this.i18n.t('common.deleteFail', 'Xóa thất bại!')} (${failed}/${total})`);
      } else {
        this.message.success(this.i18n.t('common.deleteSuccess', 'Xóa thành công!'));
      }
      this.search();
    });
  }

  // ==================== Xuất Excel (.xlsx) ====================

  exportExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('common.empId', 'Mã NV'),
      this.i18n.t('common.empName', 'Họ tên'),
      this.i18n.t('common.deptName', 'Phòng ban'),
      this.i18n.t('hrSearch.grade', 'Chức cấp'),
      this.i18n.t('common.year', 'Năm'),
      this.i18n.t('hrm.empinfo.compliance.content', 'Nội dung cam kết'),
      this.i18n.t('hrm.empinfo.compliance.signedDate', 'Ngày xác nhận'),
      this.i18n.t('hrm.empinfo.punish.remarks', 'Ghi chú'),
    ];
    const dataRows = this.rows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.deptName, r.postGradeName, r.signedDate.slice(0, 4),
      r.complianceContent, isoToDisplay(r.signedDate), r.remarks,
    ]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, XLSX.utils.aoa_to_sheet([headers, ...dataRows]), 'DanhSach');
    XLSX.writeFile(workbook, `compliance_info_list_${formatDate(new Date(), 'yyyyMMdd', 'en-US')}.xlsx`);
  }
}
