import { CommonModule } from '@angular/common';
import { Component, DestroyRef, OnInit, inject, signal } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzMessageService } from 'ng-zorro-antd/message';
import * as XLSX from 'xlsx';
import { I18nService } from '../i18n/i18n.service';
import { EmpHandoffService } from '../shared/emp-handoff.service';
import { TranslatePipe } from '../i18n/translate.pipe';
import { HrWorkExperienceDto } from './work-experience-info.model';
import { WorkExperienceFormModalComponent } from './work-experience-form-modal.component';
import { WorkExperienceInfoService } from './work-experience-info.service';
import { PAGE_SIZE_OPTIONS } from '../shared/table.constants';
import { EmpKeywordInputComponent } from '../shared/emp-keyword-input/emp-keyword-input.component';
import { empIdCell } from '../shared/excel-export.util';
import { RowSelection } from '../shared/row-selection';

import { TableQuickFilterDirective } from '../shared/table-quick-filter/table-quick-filter.directive';
/** Các key message.properties dùng trong trang này - tải trước 1 lần ở ngOnInit (xem I18nService). */
const I18N_KEYS = [
  'common.search.empIdOrName',
  'common.stt', 'common.empId', 'common.empName', 'common.addNew', 'evsParam.js.selectRow',
  'common.delete', 'common.save', 'common.close', 'common.confirm', 'common.cancel',
  'common.saveSuccess', 'common.saveFail', 'common.deleteSuccess', 'common.deleteFail',
  'common.loadFail', 'common.noData', 'common.totalRows', 'common.placeholder.enterEmpId', 'common.placeholder.enterEmpName',
  'essDept.search', 'essDept.clearFilter', 'essDept.exportExcel',
  'hrm.empinfo.workexp.searchCompany', 'hrm.empinfo.workexp.confirmDelete',
  'hrm.empinfo.workexp.colCompany', 'hrm.empinfo.workexp.colDept', 'hrm.empinfo.workexp.colPosition',
  'hrm.empinfo.workexp.colFrom', 'hrm.empinfo.workexp.colTo', 'hrm.empinfo.workexp.colDuty',
  'hrm.empinfo.workexp.colResignReason', 'hrm.empinfo.workexp.colSalary', 'hrm.empinfo.workexp.colRemark',
];

/**
 * Bản Angular của hrm/empinfo/viewWorkInformation.html (Thymeleaf + jQuery DataTables) - quản lý kinh
 * nghiệm làm việc trước đây của nhân viên (bảng hr_work_experience). Gọi lại nguyên API JSON đã có sẵn
 * ở HrEmpinfoController (xem WorkExperienceInfoService) - không đổi backend. Dùng nz-table (phân trang
 * client-side, đúng hành vi DataTables gốc: BE trả toàn bộ danh sách theo bộ lọc, không phân trang
 * server) thay cho jQuery DataTables; nz-modal thay modal Bootstrap; nz-autocomplete thay cho
 * EmployeeSearchModal jQuery toàn cục (giống OtApplyBatchInfoComponent/ViewTempEmpInfoListComponent).
 * Xuất excel làm client-side (không có endpoint export riêng ở backend - bản gốc cũng xuất client-side
 * qua DataTables Buttons).
 */
@Component({
  selector: 'app-work-experience-info',
  standalone: true,
  imports: [TableQuickFilterDirective, 
    EmpKeywordInputComponent,
    WorkExperienceFormModalComponent,
    CommonModule,
    FormsModule,
    NzTableModule,
    NzCardModule,
    NzInputModule,
    NzButtonModule,
    NzModalModule,
    NzAlertModule,
    TranslatePipe,
  ],
  templateUrl: './work-experience-info.component.html',
  styleUrl: './work-experience-info.component.css',
})
export class WorkExperienceInfoComponent implements OnInit {
  readonly pageSizeOptions = PAGE_SIZE_OPTIONS;

  readonly rows = signal<HrWorkExperienceDto[]>([]);
  readonly loading = signal(false);
  pageIndex = 1;
  pageSize = 25;
  readonly errorMessage = signal<string | null>(null);

  searchEmpId = '';
  searchLocalName = '';
  searchCompanyName = '';

  readonly deleteVisible = signal(false);
  readonly deleting = signal(false);
  /** Các dòng đã tick - dùng cho nút Xóa. */
  readonly selection = new RowSelection<HrWorkExperienceDto>((r) => r.workExpNo);

  private readonly destroyRef = inject(DestroyRef);
  private readonly handoff = inject(EmpHandoffService);

  constructor(
    private readonly api: WorkExperienceInfoService,
    private readonly i18n: I18nService,
    private readonly message: NzMessageService,
  ) {}

  ngOnInit(): void {
    this.i18n.loadKeys(I18N_KEYS);
    // Mở từ nút "Cập nhật" / "Thẻ nhân sự" của trang Tổng hợp thông tin nhân viên -> tìm sẵn nhân viên đó
    this.handoff.receive('/work-experience-info').pipe(takeUntilDestroyed(this.destroyRef)).subscribe((emp) => {
      this.searchEmpId = emp.empId;
      this.searchLocalName = '';
      this.searchCompanyName = '';
      this.search();
    });
  }

  search(): void {
    this.loading.set(true);
    this.errorMessage.set(null);
    this.api
      .search({ empId: this.searchEmpId, localName: this.searchLocalName, companyName: this.searchCompanyName })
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
    this.searchEmpId = '';
    this.searchLocalName = '';
    this.searchCompanyName = '';
    this.search();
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

  // ==================== Xuất Excel ====================

  /** Xuất excel client-side (giống bản gốc DataTables Buttons, không có endpoint export riêng ở
   *  backend) - dùng thư viện xlsx (SheetJS) để tạo đúng file .xlsx nhị phân (xem CLAUDE.md). */
  exportExcel(): void {
    const headers = [
      this.i18n.t('common.stt', 'STT'),
      this.i18n.t('common.empId', 'Mã nhân viên'),
      this.i18n.t('common.empName', 'Họ tên'),
      this.i18n.t('hrm.empinfo.workexp.colCompany', 'Công ty'),
      this.i18n.t('hrm.empinfo.workexp.colDept', 'Bộ phận'),
      this.i18n.t('hrm.empinfo.workexp.colPosition', 'Vị trí'),
      this.i18n.t('hrm.empinfo.workexp.colFrom', 'Từ ngày'),
      this.i18n.t('hrm.empinfo.workexp.colTo', 'Đến ngày'),
      this.i18n.t('hrm.empinfo.workexp.colDuty', 'Nhiệm vụ'),
      this.i18n.t('hrm.empinfo.workexp.colResignReason', 'Lý do nghỉ'),
      this.i18n.t('hrm.empinfo.workexp.colSalary', 'Mức lương'),
      this.i18n.t('hrm.empinfo.workexp.colRemark', 'Ghi chú'),
    ];
    const dataRows = this.rows().map((r, i) => [
      i + 1, empIdCell(r.empId), r.localName, r.cpnyName, r.deptName, r.position,
      r.startDate, r.endDate, r.duty, r.resignReason, r.payYear, r.remark,
    ]);

    const worksheet = XLSX.utils.aoa_to_sheet([headers, ...dataRows]);
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, 'DanhSach');
    XLSX.writeFile(workbook, 'work_experience_info_list.xlsx');
  }
}
